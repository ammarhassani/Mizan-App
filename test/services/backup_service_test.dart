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
  late Directory dir;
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
    db = open();
    svc = BackupService(
      db: () => db,
      dbFile: live,
      outDir: dir,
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

  Future<int> counts() async =>
      (await db.select(db.itemRevisions).get()).length +
      (await db.select(db.events).get()).length +
      (await db.select(db.pathEnrollments).get()).length +
      (await db.select(db.settingsKv).get()).length;

  test('export then import reproduces history and effective events', () async {
    await seed();
    final f = await svc.exportJson();
    final h = (await ItemRepository(db).loadAll())['h1']!;
    final eff = EffectiveEvents(await EventLog(db).all()).events;
    final rev = (await db.select(db.itemRevisions).get())
        .map((r) => (r.revision, r.createdAtUtc))
        .toList();

    await svc.deleteAll();
    final r = await svc.importJson(f);
    expect(r.error, isNull);
    final h2 = (await ItemRepository(db).loadAll())['h1']!;
    expect(h2.revisions.length, h.revisions.length);
    for (var i = 0; i < h.revisions.length; i++) {
      expect(h2.revisions[i].item, h.revisions[i].item);
      expect(h2.revisions[i].effectiveFrom, h.revisions[i].effectiveFrom);
    }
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

  test('wrong version is rejected; live DB unchanged', () async {
    await seed();
    final before = await counts();
    final r = await svc.importJson(await tweaked((j) => j['version'] = 99));
    expect(r.error, isNotNull);
    expect(await counts(), before);
    expect(File('${live.path}.pre-import').existsSync(), isFalse);
  });

  test('corrupt event in the middle aborts; no tmp left', () async {
    await seed();
    final before = await counts();
    final r = await svc.importJson(
      await tweaked((j) => (j['events'] as List)[1] = {'id': 'x'}),
    );
    expect(r.error, isNotNull);
    expect(await counts(), before);
    expect(File('${live.path}.import-tmp').existsSync(), isFalse);
    expect(File('${live.path}.pre-import').existsSync(), isFalse);
  });

  test('invalid item and non-JSON are errors, not throws', () async {
    await seed();
    final bad = await tweaked(
      (j) => ((j['itemRevisions'] as List)[0] as Map)['item'] = {'id': 'q'},
    );
    expect((await svc.importJson(bad)).error, isNotNull);
    final junk = File('${dir.path}/junk.json')..writeAsStringSync('nope');
    expect((await svc.importJson(junk)).error, isNotNull);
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
    expect(await counts(), 0);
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
}
