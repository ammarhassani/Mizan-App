import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../data/db/database.dart';
import '../data/repos/event_log.dart';

class ImportResult {
  final String? error;
  const ImportResult.ok() : error = null;
  const ImportResult.failed(this.error);
  bool get ok => error == null;
}

/// Manual JSON/CSV export and full-restore import. No data leaves the device
/// except through files the user explicitly shares (wired in plan 04).
class BackupService {
  /// The live database; read on every call because [reopen] replaces it.
  final MizanDatabase Function() db;
  final File dbFile;
  final Directory outDir;
  final DateTime Function() now;

  /// Called after an import swapped the files (or failed mid-swap): must
  /// open a fresh database on [dbFile] (production: invalidate
  /// `databaseProvider`).
  final Future<void> Function() reopen;

  BackupService({
    required this.db,
    required this.dbFile,
    required this.outDir,
    required this.reopen,
    DateTime Function()? now,
    void Function(File from, String to)? rename,
  }) : now = now ?? DateTime.now,
       _rename = rename ?? ((f, to) => f.renameSync(to));

  /// Seam for tests to simulate a failing rename.
  final void Function(File from, String to) _rename;

  File get _tmp => File('${dbFile.path}.import-tmp');
  File get _pre => File('${dbFile.path}.pre-import');

  Future<File> exportJson() async {
    final d = db();
    final revs =
        await (d.select(d.itemRevisions)..orderBy([
              (t) => OrderingTerm.asc(t.itemId),
              (t) => OrderingTerm.asc(t.revision),
            ]))
            .get();
    final json = {
      'format': 'mizan-backup',
      'version': 1,
      'exportedAtUtc': now().toUtc().toIso8601String(),
      'itemRevisions': [
        for (final r in revs)
          {
            'itemId': r.itemId,
            'revision': r.revision,
            'effectiveFrom': r.effectiveFrom,
            'createdAtUtc': r.createdAtUtc,
            'item': jsonDecode(r.json),
          },
      ],
      'events': [for (final e in await EventLog(d).all()) e.toJson()],
      'enrollments': [
        for (final e in await d.select(d.pathEnrollments).get())
          {
            'itemId': e.itemId,
            'pathId': e.pathId,
            'contentVersion': e.contentVersion,
            'floor': e.floor,
            'startedOn': e.startedOn,
          },
      ],
      'settings': {
        for (final s in await d.select(d.settingsKv).get())
          s.key: jsonDecode(s.json),
      },
    };
    return File('${outDir.path}/mizan-backup.json')
      ..writeAsStringSync(jsonEncode(json));
  }

  static const _csvHeader =
      'id,occurred_at_utc,mizan_day,hijri,tz,ref,occurrence,kind,amount,'
      'payload_json';

  static String _csv(Object? v) {
    final s = v == null ? '' : '$v';
    return s.contains(RegExp('[",\r\n]')) ? '"${s.replaceAll('"', '""')}"' : s;
  }

  Future<File> exportEventsCsv() async {
    final rows = [
      _csvHeader,
      for (final e in await EventLog(db()).all())
        [
          e.id,
          e.occurredAtUtc.toIso8601String(),
          e.mizanDay.toIso(),
          e.hijri.toIso(),
          e.tzName,
          e.ref.key,
          e.occurrenceKey,
          e.kind.name,
          e.amount,
          jsonEncode(e.payload),
        ].map(_csv).join(','),
    ];
    return File('${outDir.path}/mizan-events.csv')
      ..writeAsStringSync('${rows.join('\r\n')}\r\n');
  }

  /// Full restore: replaces the database, never merges.
  ///
  /// Crash recovery: the live file is only renamed away after the temp DB is
  /// complete. If the app dies between the two renames, `mizan.sqlite` is
  /// missing but `mizan.sqlite.pre-import` holds the old data;
  /// [restorePreImportIfMissing] (run by `openMizanDatabase`) puts it back.
  Future<ImportResult> importJson(File f) async {
    try {
      if (_tmp.existsSync()) _tmp.deleteSync();
      await _writeTemp(f);
    } catch (e) {
      if (_tmp.existsSync()) _tmp.deleteSync();
      return ImportResult.failed('Not a valid Mizan backup: $e');
    }
    String? error;
    try {
      await db().close();
      if (_pre.existsSync()) _pre.deleteSync();
      _rename(dbFile, _pre.path);
      try {
        _rename(_tmp, dbFile.path);
      } catch (e) {
        error = 'Could not replace the database: $e';
        _rename(_pre, dbFile.path); // roll back
      }
    } catch (e) {
      error ??= 'Could not replace the database: $e';
      // Both renames may have failed: do not create a fresh empty DB over
      // the missing file. The next launch's restorePreImportIfMissing
      // recovers .pre-import.
      if (!dbFile.existsSync()) {
        return ImportResult.failed(
          '$error. Your data is safe in ${_pre.path} and will be restored '
          'when the app restarts.',
        );
      }
    }
    await reopen();
    return error == null ? const ImportResult.ok() : ImportResult.failed(error);
  }

  Future<void> _writeTemp(File f) async {
    final j = jsonDecode(await f.readAsString()) as Map<String, Object?>;
    if (j['format'] != 'mizan-backup') throw 'format is not mizan-backup';
    if (j['version'] != 1) throw 'unsupported version ${j['version']}';
    final revs = <ItemRevisionsCompanion>[];
    for (final r in (j['itemRevisions'] as List).cast<Map>()) {
      final item = Item.fromJson((r['item'] as Map).cast<String, Object?>());
      final errors = item.validate();
      if (errors.isNotEmpty) throw 'item ${item.id}: ${errors.join('; ')}';
      revs.add(
        ItemRevisionsCompanion.insert(
          itemId: r['itemId'] as String,
          revision: r['revision'] as int,
          effectiveFrom: CivilDate.parse(r['effectiveFrom'] as String).toIso(),
          json: jsonEncode(item.toJson()),
          createdAtUtc: r['createdAtUtc'] as int,
        ),
      );
    }
    final events = [
      for (final e in (j['events'] as List).cast<Map>())
        LogEvent.fromJson(e.cast<String, Object?>()),
    ];
    final enrollments = [
      for (final e in (j['enrollments'] as List).cast<Map>())
        PathEnrollmentsCompanion.insert(
          itemId: e['itemId'] as String,
          pathId: e['pathId'] as String,
          contentVersion: e['contentVersion'] as int,
          floor: (e['floor'] as num).toDouble(),
          startedOn: CivilDate.parse(e['startedOn'] as String).toIso(),
        ),
    ];
    final settings = (j['settings'] as Map).cast<String, Object?>();

    // The temp file is intentionally a second, distinct database.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final t = MizanDatabase.at(NativeDatabase(_tmp));
    try {
      await t.transaction(() async {
        await t.batch((b) {
          b.insertAll(t.itemRevisions, revs);
          b.insertAll(t.pathEnrollments, enrollments);
          b.insertAll(t.settingsKv, [
            for (final s in settings.entries)
              SettingsKvCompanion.insert(key: s.key, json: jsonEncode(s.value)),
          ]);
        });
        await EventLog(t).appendAll(events);
      });
    } finally {
      await t.close();
    }
  }

  Future<void> deleteAll() => db().transaction(() async {
    final d = db();
    await d.delete(d.itemRevisions).go();
    await EventLog(d).deleteAll();
    await d.delete(d.pathEnrollments).go();
    await d.delete(d.settingsKv).go();
  });
}
