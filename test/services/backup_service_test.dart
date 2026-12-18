import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/enrollment_repository.dart';
import 'package:mizan/data/repos/event_log.dart';
import 'package:mizan/data/repos/item_repository.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/services/backup_service.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  late Directory dir, exports;
  late File live;
  late MizanDatabase db;
  late BackupService svc;
  late tz.Location rz;
  late DayClock clock;

  setUpAll(() {
    initEngineTimeZones();
    rz = tz.getLocation('Asia/Riyadh');
    clock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
  });

  MizanDatabase open() => MizanDatabase.forTesting(NativeDatabase(live));

  setUp(() {
    dir = Directory.systemTemp.createTempSync('mizan_backup');
    live = File('${dir.path}/mizan.sqlite');
    exports = Directory('${dir.path}/exports')..createSync();
    db = open();
    svc = BackupService(
      db: () => db,
      dbFile: live,
      outDir: exports,
      now: () => DateTime.utc(2026, 12, 14, 8),
      reopen: () async => db = open(),
    );
  });
  tearDown(() async {
    await db.close();
    dir.deleteSync(recursive: true);
  });

  const d1 = CivilDate(2026, 12, 10);
  Item item(String name) => Item(
    id: 'h1',
    kind: ItemKind.habit,
    name: name,
    timings: const [AnytimeTiming(AnytimePeriod.day)],
    repeat: const DailyRepeat(),
    startDate: d1,
    habitClass: HabitClass.life,
  );
  LogEvent ev(String id, int hour, {Map<String, Object?>? payload}) =>
      clock.stamp(
        id: id,
        at: tz.TZDateTime(rz, 2026, 12, 10, hour),
        ref: const ItemRef.item('h1'),
        kind: EventKind.done,
        payload: payload ?? {'a': 1},
      );

  Future<void> seed({Map<String, Object?>? payload}) async {
    final items = ItemRepository(db);
    await items.create(item('one'), d1);
    await items.update(item('two'), d1);
    final log = EventLog(db);
    await log.append(ev('e1', 9));
    await log.append(ev('e2', 10, payload: payload));
    await log.append(ev('e3', 11));
    await log.undo('e1', clock: clock, at: tz.TZDateTime(rz, 2026, 12, 10, 12));
    await EnrollmentRepository(db).enroll(
      const PathEnrollment(
        itemId: 'h1',
        pathId: 'p',
        contentVersion: 1,
        floor: 2,
        startedOn: d1,
      ),
    );
    await SettingsRepository(db).saveArabicDigits(true);
  }

  Future<String> counts() async => jsonEncode([
    for (final r in await db.select(db.itemRevisions).get()) r.toJson(),
    for (final e in await EventLog(db).all()) e.toJson(),
    for (final e in await db.select(db.pathEnrollments).get()) e.toJson(),
    for (final r in await db.select(db.settingsKv).get()) r.toJson(),
  ]);

  test('export then import reproduces history and effective events', () async {
    await seed();
    // Shared out of the app: deleteAll empties the export directory.
    final f = (await svc.exportJson()).copySync('${dir.path}/shared.json');
    final h = (await ItemRepository(db).loadAll())['h1']!;
    final all = await EventLog(db).all();
    final eff = EffectiveEvents(all).events;
    final rev = (await db.select(db.itemRevisions).get())
        .map((r) => (r.revision, r.createdAtUtc))
        .toList();

    await svc.deleteAll();
    final r = await svc.importJson(f);
    expect(r.ok, isTrue);
    expect(r.error, isNull);
    final h2 = (await ItemRepository(db).loadAll())['h1']!;
    expect(h2.revisions.length, h.revisions.length);
    for (var i = 0; i < h.revisions.length; i++) {
      expect(h2.revisions[i].item, h.revisions[i].item);
      expect(h2.revisions[i].effectiveFrom, h.revisions[i].effectiveFrom);
    }
    expect(await EventLog(db).all(), all); // ids, order, undo included
    expect(EffectiveEvents(await EventLog(db).all()).events, eff);
    expect(
      (await db.select(db.itemRevisions).get())
          .map((r) => (r.revision, r.createdAtUtc))
          .toList(),
      rev,
    );
    expect((await EnrollmentRepository(db).all())['h1']!.floor, 2);
    expect(await SettingsRepository(db).arabicDigits(), isTrue);
    expect(File('${live.path}.pre-import').existsSync(), isTrue);
    expect(File('${live.path}.import-tmp').existsSync(), isFalse);
  });

  Future<File> tweaked(void Function(Map<String, Object?>) f) async {
    final src = await svc.exportJson();
    final j = jsonDecode(src.readAsStringSync()) as Map<String, Object?>;
    f(j);
    final out = File('${dir.path}/tweaked.json')
      ..writeAsStringSync(jsonEncode(j));
    return out;
  }

  test('travel mode and stay rule survive a backup; old data still loads '
      '(D2, D3)', () async {
    LogEvent travel(String id, int day, Map<String, Object?> extra) =>
        clock.stamp(
          id: id,
          at: tz.TZDateTime(rz, 2026, 12, day, 6),
          ref: const ItemRef.none(),
          kind: EventKind.stateStarted,
          payload: {'type': 'travelling', ...extra},
        );
    LogEvent end(String id, int day) => clock.stamp(
      id: id,
      at: tz.TZDateTime(rz, 2026, 12, day, 5),
      ref: const ItemRef.none(),
      kind: EventKind.stateEnded,
      payload: {'type': 'travelling'},
    );
    final planned = DateTime.utc(2026, 12, 20).toIso8601String();
    await EventLog(db).appendAll([
      travel('old', 1, {}), // written before travel modes existed
      end('oldEnd', 3),
      travel('stay', 10, {'travelMode': 'staying', 'plannedEndUtc': planned}),
    ]);
    await SettingsRepository(db).savePrayerSettings(
      PrayerSettings.defaults(
        method: CalcMethod.ummAlQura,
      ).copyWith(travelStayRule: TravelStayRule.noLimit),
    );
    final f = (await svc.exportJson()).copySync('${dir.path}/shared.json');

    await svc.deleteAll();
    expect((await svc.importJson(f)).ok, isTrue);
    final ps = statePeriodsFrom(EffectiveEvents(await EventLog(db).all()));
    expect(
      [for (final p in ps) p.travelMode],
      [TravelMode.road, TravelMode.staying],
    );
    expect(ps.last.plannedEndUtc, DateTime.parse(planned));
    // The import reopened the database: read through the new one.
    expect(
      (await SettingsRepository(db).prayerSettings())!.travelStayRule,
      TravelStayRule.noLimit,
    );

    // A backup made before D3 has no stay rule: Ibn Baz's is the default.
    final old = await tweaked(
      (j) => ((j['settings'] as Map)['prayerSettings'] as Map).remove(
        'travelStayRule',
      ),
    );
    expect((await svc.importJson(old)).ok, isTrue);
    expect(
      (await SettingsRepository(db).prayerSettings())!.travelStayRule,
      TravelStayRule.ibnBaz4Days,
    );
  });

  test('wrong version is rejected; live DB unchanged', () async {
    await seed();
    final before = await counts();
    final r = await svc.importJson(await tweaked((j) => j['version'] = 99));
    expect(r.error, ImportError.unsupportedVersion);
    expect(r.detail, contains('99'));
    expect(await counts(), before);
    expect(File('${live.path}.pre-import').existsSync(), isFalse);
  });

  test('corrupt event in the middle aborts; no tmp left', () async {
    await seed();
    final before = await counts();
    final r = await svc.importJson(
      await tweaked((j) => (j['events'] as List)[1] = {'id': 'x'}),
    );
    expect(r.error, ImportError.invalidEvent);
    expect(await counts(), before);
    expect(File('${live.path}.import-tmp').existsSync(), isFalse);
    expect(File('${live.path}.pre-import').existsSync(), isFalse);
  });

  test('each failure is a code, not text: invalid item, non-JSON, '
      'missing file, wrong format, bad enrollment', () async {
    await seed();
    Future<ImportError?> code(File f) async => (await svc.importJson(f)).error;
    final bad = await tweaked(
      (j) => ((j['itemRevisions'] as List)[0] as Map)['item'] = {'id': 'q'},
    );
    expect(await code(bad), ImportError.invalidItem);
    final junk = File('${dir.path}/junk.json')..writeAsStringSync('nope');
    expect(await code(junk), ImportError.unreadable);
    expect(await code(File('${dir.path}/none.json')), ImportError.unreadable);
    expect(
      await code(await tweaked((j) => j['format'] = 'other')),
      ImportError.wrongFormat,
    );
    final list = File('${dir.path}/list.json')..writeAsStringSync('[]');
    expect(await code(list), ImportError.wrongFormat);
    expect(
      await code(await tweaked((j) => (j['enrollments'] as List)[0] = 1)),
      ImportError.invalidData,
    );
  });

  test('csv: header, one row per event, RFC 4180 quoting', () async {
    await seed(payload: {'note': 'a,"b"'});
    final lines = const LineSplitter().convert(
      (await svc.exportEventsCsv()).readAsStringSync(),
    );
    expect(
      lines.first,
      'id,occurred_at_utc,mizan_day,hijri,tz,ref,occurrence,kind,amount,'
      'payload_json',
    );
    expect(lines.length, 1 + 4);
    final e2 = lines.firstWhere((l) => l.startsWith('e2,'));
    expect(e2, endsWith(r'"{""note"":""a,\""b\""""}"'));
  });

  test('deleteAll empties all four tables', () async {
    await seed();
    await svc.deleteAll();
    expect(await counts(), '[]');
  });

  test('deleteAll leaves no copy: sidecars, exports and free pages', () async {
    await seed(payload: {'note': 'SECRET-DOSE-NOTE'});
    await svc.exportJson();
    await svc.exportEventsCsv();
    for (final s in [
      '.pre-import',
      '.bak-v1',
      '.import-tmp',
      '.import-tmp-journal',
      '.import-tmp-wal',
    ]) {
      File('${live.path}$s').writeAsStringSync('old data');
    }
    final other = File('${dir.path}/unrelated.txt')..writeAsStringSync('x');
    await svc.deleteAll();
    await db.close();
    expect(
      dir.listSync().map((e) => e.uri.pathSegments.lastWhere((s) => s != '')),
      unorderedEquals(['mizan.sqlite', 'exports', 'unrelated.txt']),
    );
    expect(exports.listSync(), isEmpty);
    expect(other.existsSync(), isTrue);
    expect(
      latin1.decode(live.readAsBytesSync()),
      isNot(contains('SECRET-DOSE-NOTE')),
      reason: 'VACUUM drops freed pages',
    );
    db = open(); // for tearDown
  });

  test(
    'restorePreImportIfMissing restores only when live is missing',
    () async {
      final pre = File('${live.path}.pre-import')..writeAsStringSync('x');
      await db.close();
      live.writeAsStringSync('db');
      await restorePreImportIfMissing(live); // live exists: no-op
      expect(pre.existsSync(), isTrue);
      live.deleteSync();
      await restorePreImportIfMissing(live);
      expect(live.existsSync(), isTrue);
      expect(pre.existsSync(), isFalse);
      db = open(); // for tearDown
    },
  );

  test('import replaces rather than merges', () async {
    await seed();
    final f = await svc.exportJson();
    await EventLog(db).append(ev('extra', 15));
    await ItemRepository(db).create(item('x').copyWith(id: 'h2'), d1);
    expect((await svc.importJson(f)).error, isNull);
    expect((await EventLog(db).all()).any((e) => e.id == 'extra'), isFalse);
    expect((await ItemRepository(db).loadAll()).keys, ['h1']);
  });

  test(
    'double rename failure: no empty DB created, recovery possible',
    () async {
      await seed();
      final f = await svc.exportJson();
      var calls = 0, reopened = 0;
      final s = BackupService(
        db: () => db,
        dbFile: live,
        outDir: dir,
        reopen: () async => reopened++,
        rename: (from, to) {
          if (++calls > 1) throw const FileSystemException('locked');
          from.renameSync(to);
        },
      );
      final r = await s.importJson(f);
      expect(r.error, ImportError.swapFailedRecoverable);
      expect(reopened, 0);
      expect(live.existsSync(), isFalse);
      expect(File('${live.path}.pre-import').existsSync(), isTrue);
      await restorePreImportIfMissing(live);
      db = open();
      expect((await EventLog(db).all()).length, 4);
    },
  );

  group('the app dies during an import; the next boot', () {
    late File backup;
    setUp(() async {
      await seed();
      backup = (await svc.exportJson()).copySync('${dir.path}/shared.json');
      await EventLog(db).append(ev('old-only', 15)); // not in the backup
    });

    /// Imports the backup, the process dying just before rename [n] of the
    /// swap (3: after both). Returns the database file as the next launch
    /// finds it: a copy of the folder at that moment.
    Future<File> crashAt(int n) async {
      final out = Directory('${dir.path}/after-crash')..createSync();
      void freeze() {
        for (final f in dir.listSync().whereType<File>()) {
          f.copySync('${out.path}/${f.uri.pathSegments.last}');
        }
      }

      var renames = 0;
      await BackupService(
        db: () => db,
        dbFile: live,
        outDir: exports,
        reopen: () async => db = open(),
        rename: (from, to) {
          if (++renames == n) {
            freeze();
            throw const FileSystemException('the process died');
          }
          from.renameSync(to);
        },
      ).importJson(backup);
      if (renames < n) freeze();
      return File('${out.path}/mizan.sqlite');
    }

    /// The next launch: prepares the file, opens it, reads every event id.
    Future<Set<String>> boot(File f) async {
      await prepareDatabaseFile(f);
      final d = MizanDatabase.forTesting(NativeDatabase(f));
      try {
        return {for (final e in await EventLog(d).all()) e.id};
      } finally {
        await d.close();
      }
    }

    bool leftOver(File f, String suffix) => f.parent.listSync().any(
      (e) => e.uri.pathSegments.last.startsWith('mizan.sqlite$suffix'),
    );

    test('crash before the swap: the old data opens, the half-written '
        'import is removed', () async {
      final f = await crashAt(1);
      // As if it died while writing: half the temp file, and its journal.
      final tmp = File('${f.path}.import-tmp');
      final bytes = tmp.readAsBytesSync();
      tmp.writeAsBytesSync(bytes.sublist(0, bytes.length ~/ 2));
      File('${tmp.path}-journal').writeAsBytesSync(bytes.sublist(0, 512));
      expect(await boot(f), contains('old-only'));
      expect(leftOver(f, '.import-tmp'), isFalse);
    });

    test('crash between the renames: the pre-import copy is put back and '
        'the old data opens', () async {
      final f = await crashAt(2);
      expect(f.existsSync(), isFalse);
      expect(File('${f.path}.pre-import').existsSync(), isTrue);
      expect(await boot(f), contains('old-only'));
      expect(leftOver(f, '.pre-import'), isFalse);
      expect(leftOver(f, '.import-tmp'), isFalse);
    });

    test('crash after the swap: the new data opens; the boot never removes '
        'the pre-import copy', () async {
      final f = await crashAt(3);
      final ids = await boot(f);
      expect(ids, containsAll(['e1', 'e2', 'e3']));
      expect(ids, isNot(contains('old-only')));
      // Kept until delete all (ruling P33, the privacy line), so it is
      // never gone before the new file has opened.
      expect(File('${f.path}.pre-import').existsSync(), isTrue);
    });
  });

  test('tmp to live failure rolls back and reopens', () async {
    await seed();
    final f = await svc.exportJson();
    final before = await counts();
    var calls = 0;
    final s = BackupService(
      db: () => db,
      dbFile: live,
      outDir: dir,
      reopen: () async => db = open(),
      rename: (from, to) {
        if (++calls == 2) throw const FileSystemException('locked');
        from.renameSync(to);
      },
    );
    expect((await s.importJson(f)).error, ImportError.swapFailed);
    expect(await counts(), before);
  });
}
