import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../data/db/database.dart';
import '../data/repos/event_log.dart';

/// Why an import failed; plan 04 maps each code to localized text.
enum ImportError {
  /// Not a readable JSON file.
  unreadable,

  /// JSON, but not a Mizan backup.
  wrongFormat,
  unsupportedVersion,
  invalidItem,
  invalidEvent,

  /// Anything else in the file that does not fit (enrollments, settings,
  /// duplicate keys).
  invalidData,

  /// The new database could not be put in place; the old one was kept.
  swapFailed,

  /// The swap failed half-way; the old data is safe and comes back on the
  /// next launch.
  swapFailedRecoverable,
}

class ImportResult {
  final ImportError? error;

  /// Technical detail for logs; never shown to the user.
  final String? detail;
  const ImportResult.ok() : error = null, detail = null;
  const ImportResult.failed(ImportError this.error, this.detail);
  bool get ok => error == null;
}

class _Invalid implements Exception {
  final ImportError code;
  final Object cause;
  _Invalid(this.code, this.cause);
}

/// Manual JSON/CSV export and full-restore import. No data leaves the device
/// except through files the user explicitly shares (wired in plan 04).
class BackupService {
  /// The live database; read on every call because [reopen] replaces it.
  final MizanDatabase Function() db;
  final File dbFile;

  /// Holds exports only: [deleteAll] empties it.
  final Directory outDir;
  final DateTime Function() now;

  /// Called after an import swapped the files (or rolled back): must open a
  /// fresh database on [dbFile] (production: `backupServiceProvider` prepares
  /// the file and invalidates `databaseProvider`).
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

  /// The recovery screen's export: every table's rows exactly as stored,
  /// nothing decoded, so a corrupt row comes out too. One transaction, so
  /// the tables agree.
  Future<File> exportRawRows() async {
    final d = db();
    final tables = await d.transaction(
      () async => {
        for (final t in d.allTables)
          t.actualTableName: [
            for (final r
                in await d
                    .customSelect('SELECT * FROM "${t.actualTableName}"')
                    .get())
              r.data,
          ],
      },
    );
    await outDir.create(recursive: true);
    return File('${outDir.path}/mizan-raw.json')..writeAsStringSync(
      // A blob in a corrupt cell must not stop the export.
      jsonEncode(
        tables,
        toEncodable: (o) => o is List<int> ? base64Encode(o) : '$o',
      ),
    );
  }

  /// When the database will not open, its rows cannot be read: copy the
  /// file itself, with any `-wal`/`-shm` beside it, byte for byte, to
  /// `<outDir>/mizan-raw.sqlite`.
  static Future<File> exportRawFile(File dbFile, Directory outDir) async {
    await outDir.create(recursive: true);
    final out = File('${outDir.path}/mizan-raw.sqlite');
    for (final s in ['-wal', '-shm']) {
      final from = File('${dbFile.path}$s'), to = File('${out.path}$s');
      if (from.existsSync()) {
        await from.copy(to.path);
      } else if (to.existsSync()) {
        to.deleteSync(); // a stale one from an earlier copy must not pair
      }
    }
    return dbFile.copy(out.path);
  }

  /// Full restore: replaces the database, never merges.
  ///
  /// Crash recovery: the live file is only renamed away after the temp DB is
  /// complete. If the app dies between the two renames, `mizan.sqlite` is
  /// missing but `mizan.sqlite.pre-import` holds the old data;
  /// [prepareDatabaseFile] (run at boot) puts it back.
  Future<ImportResult> importJson(File f) async {
    try {
      if (_tmp.existsSync()) _tmp.deleteSync();
      await _writeTemp(f);
    } catch (e) {
      if (_tmp.existsSync()) _tmp.deleteSync();
      return e is _Invalid
          ? ImportResult.failed(e.code, '${e.cause}')
          : ImportResult.failed(ImportError.invalidData, '$e');
    }
    String? error;
    try {
      // ponytail: a headless connection (a widget tap, the background
      // replan) already open when the import starts is not stopped. Its
      // autocommit INSERT mid-journal at the rename, then a crash, could
      // leave a hot journal that SQLite applies to the imported file. The
      // window is milliseconds. Upgrade path: hold BEGIN EXCLUSIVE on a raw
      // connection across the swap.
      await db().close();
      if (_pre.existsSync()) _pre.deleteSync();
      _rename(dbFile, _pre.path);
      try {
        _rename(_tmp, dbFile.path);
      } catch (e) {
        error = '$e';
        _rename(_pre, dbFile.path); // roll back
      }
    } catch (e) {
      error ??= '$e';
      // Both renames may have failed: do not create a fresh empty DB over
      // the missing file. The next launch's restorePreImportIfMissing
      // recovers .pre-import.
      if (!dbFile.existsSync()) {
        return ImportResult.failed(ImportError.swapFailedRecoverable, error);
      }
    }
    await reopen();
    return error == null
        ? const ImportResult.ok()
        : ImportResult.failed(ImportError.swapFailed, error);
  }

  /// Runs [f], reporting any failure as [code].
  static T _or<T>(ImportError code, T Function() f) {
    try {
      return f();
    } catch (e) {
      throw _Invalid(code, e);
    }
  }

  Future<void> _writeTemp(File f) async {
    final Object? raw;
    try {
      raw = jsonDecode(await f.readAsString());
    } catch (e) {
      throw _Invalid(ImportError.unreadable, e);
    }
    if (raw is! Map || raw['format'] != 'mizan-backup') {
      throw _Invalid(
        ImportError.wrongFormat,
        'format: ${raw is Map ? raw['format'] : raw.runtimeType}',
      );
    }
    final j = raw.cast<String, Object?>();
    if (j['version'] != 1) {
      throw _Invalid(
        ImportError.unsupportedVersion,
        'version: ${j['version']}',
      );
    }
    final revs = _or(ImportError.invalidItem, () {
      final out = <ItemRevisionsCompanion>[];
      for (final r in (j['itemRevisions'] as List).cast<Map>()) {
        final item = Item.fromJson((r['item'] as Map).cast<String, Object?>());
        final errors = item.validate();
        if (errors.isNotEmpty) throw 'item ${item.id}: ${errors.join('; ')}';
        out.add(
          ItemRevisionsCompanion.insert(
            itemId: r['itemId'] as String,
            revision: r['revision'] as int,
            effectiveFrom: CivilDate.parse(
              r['effectiveFrom'] as String,
            ).toIso(),
            json: jsonEncode(item.toJson()),
            createdAtUtc: r['createdAtUtc'] as int,
          ),
        );
      }
      return out;
    });
    final events = _or(
      ImportError.invalidEvent,
      () => [
        for (final e in (j['events'] as List).cast<Map>())
          LogEvent.fromJson(e.cast<String, Object?>()),
      ],
    );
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

  /// Deletes every row and every copy this app made: import/migration
  /// sidecars of [dbFile] and the exports in [outDir] (which holds nothing
  /// else).
  Future<void> deleteAll() async {
    await db().transaction(() async {
      final d = db();
      await d.delete(d.itemRevisions).go();
      await EventLog(d).deleteAll();
      await d.delete(d.pathEnrollments).go();
      await d.delete(d.settingsKv).go();
    });
    await db().customStatement('VACUUM'); // freed pages still hold the rows
    final name = dbFile.uri.pathSegments.last;
    for (final f in [
      ...dbFile.parent.listSync().where((f) {
        final n = f.uri.pathSegments.last;
        return [
          '.pre-import',
          '.bak-v',
          '.import-tmp',
        ].any((s) => n.startsWith('$name$s'));
      }),
      if (outDir.existsSync()) ...outDir.listSync(),
    ]) {
      if (f is File) f.deleteSync();
    }
  }
}
