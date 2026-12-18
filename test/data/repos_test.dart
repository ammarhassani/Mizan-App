import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/data/corrupt_data.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/enrollment_repository.dart';
import 'package:mizan/data/repos/event_log.dart';
import 'package:mizan/data/repos/item_repository.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  late MizanDatabase db;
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
  setUp(() => db = MizanDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  const d1 = CivilDate(2026, 12, 10);
  const d2 = CivilDate(2026, 12, 12);

  Item item(String name, {String id = 'h1'}) => Item(
    id: id,
    kind: ItemKind.habit,
    name: name,
    timings: const [AnytimeTiming(AnytimePeriod.day)],
    repeat: const DailyRepeat(),
    startDate: d1,
    habitClass: HabitClass.life,
  );

  LogEvent ev(String id, CivilDate d, {int hour = 12, double? amount}) =>
      clock.stamp(
        id: id,
        at: tz.TZDateTime(rz, d.year, d.month, d.day, hour),
        ref: const ItemRef.item('h1'),
        kind: EventKind.done,
        amount: amount,
        payload: {'a': 1},
      );

  group('ItemRepository', () {
    test('create + update keep two revisions; at() picks by day', () async {
      final r = ItemRepository(db);
      await r.create(item('one'), d1);
      await r.update(item('two'), d2);
      final h = (await r.loadAll())['h1']!;
      expect(h.revisions.length, 2);
      expect(h.at(d1)!.name, 'one');
      expect(h.at(d2)!.name, 'two');
    });

    test('two updates on the same day: latest is the second', () async {
      final r = ItemRepository(db);
      await r.create(item('one'), d1);
      await r.update(item('two'), d2);
      await r.update(item('three'), d2);
      expect((await r.loadAll())['h1']!.latest.name, 'three');
    });

    test('create fails when the id exists', () async {
      final r = ItemRepository(db);
      await r.create(item('one'), d1);
      expect(() => r.create(item('x'), d1), throwsA(anything));
    });

    test('invalid item rejected with its message', () async {
      final r = ItemRepository(db);
      final bad = item('bad').copyWith(timings: const []);
      expect(
        () => r.create(bad, d1),
        throwsA(
          isA<ArgumentError>().having(
            (e) => e.message.toString(),
            'message',
            contains('timings must not be empty'),
          ),
        ),
      );
      await r.create(item('ok'), d1);
      expect(() => r.update(bad, d2), throwsArgumentError);
    });

    test('archive appends an archived revision', () async {
      final r = ItemRepository(db);
      await r.create(item('one'), d1);
      await r.archive('h1', d2);
      final h = (await r.loadAll())['h1']!;
      expect(h.revisions.length, 2);
      expect(h.latest.archived, isTrue);
      expect(h.at(d1)!.archived, isFalse);
    });

    test('update/archive before the latest revision are rejected; '
        'the same day is allowed', () async {
      final r = ItemRepository(db);
      await r.create(item('one'), d1);
      await r.update(item('two'), d2);
      expect(() => r.update(item('back'), d1), throwsArgumentError);
      expect(() => r.archive('h1', d1), throwsArgumentError);
      await r.update(item('three'), d2);
      await r.archive('h1', d2);
      final h = (await r.loadAll())['h1']!;
      expect(h.revisions.length, 4);
      expect(h.latest.archived, isTrue);
    });

    test('watchAll re-emits on change', () async {
      final r = ItemRepository(db);
      final q = <int>[];
      final sub = r.watchAll().listen((m) => q.add(m.length));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await r.create(item('one'), d1);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await sub.cancel();
      expect(q.last, 1);
    });
  });

  group('EventLog', () {
    test('stamped event round-trips with ==', () async {
      final log = EventLog(db);
      final e = ev('e1', d1, amount: 2.5);
      await log.append(e);
      expect((await log.all()).single, e);
    });

    test('range is inclusive by Mizan day, ordered', () async {
      final log = EventLog(db);
      await log.appendAll([
        ev('b', d1, hour: 14),
        ev('a', d1, hour: 10),
        ev('c', d2),
        ev('z', const CivilDate(2026, 12, 20)),
      ]);
      final got = await log.range(d1, d2);
      expect(got.map((e) => e.id), ['a', 'b', 'c']);
      expect((await log.forRef(const ItemRef.item('h1'), from: d2)).length, 2);
    });

    test('appendAll is atomic', () async {
      final log = EventLog(db);
      await log.append(ev('dup', d1));
      await expectLater(
        log.appendAll([ev('n1', d1), ev('dup', d1)]),
        throwsA(anything),
      );
      expect((await log.all()).map((e) => e.id), ['dup']);
    });

    test('undo appends and EffectiveEvents drops the target', () async {
      final log = EventLog(db);
      await log.append(ev('e1', d1));
      await log.undo(
        'e1',
        clock: clock,
        at: tz.TZDateTime(rz, 2026, 12, 10, 13),
      );
      final all = await log.all();
      expect(all.length, 2);
      expect(all.last.kind, EventKind.undo);
      expect(all.last.payload['eventId'], 'e1');
      expect(EffectiveEvents(all).events, isEmpty);
      expect(
        () =>
            log.undo('nope', clock: clock, at: tz.TZDateTime(rz, 2026, 12, 10)),
        throwsArgumentError,
      );
    });

    test('undo at the target\'s own instant still drops it', () async {
      final log = EventLog(db);
      // 'z' sorts after any hex id, so without the +1 µs the undo would
      // sort first at the same instant and cancel nothing.
      final target = ev('z', d1);
      await log.append(target);
      await log.undo(
        'z',
        clock: clock,
        at: tz.TZDateTime.from(target.occurredAtUtc, rz),
      );
      final all = await log.all();
      expect(
        all.last.occurredAtUtc,
        target.occurredAtUtc.add(const Duration(microseconds: 1)),
      );
      expect(EffectiveEvents(all).events, isEmpty);
    });

    test('watchVersion emits on append; deleteAll clears', () async {
      final log = EventLog(db);
      final seen = <int>[];
      final sub = log.watchVersion().listen(seen.add);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final before = seen.length;
      await log.append(ev('e1', d1));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await sub.cancel();
      expect(seen.length, greaterThan(before));
      expect(seen, orderedEquals([...seen]..sort()));
      await log.deleteAll();
      expect(await log.all(), isEmpty);
    });

    test('50,000 events: range over 3 days < 200 ms', () async {
      final base = DateTime.utc(2026, 1, 1);
      await db.transaction(() async {
        await db.batch((b) {
          b.insertAll(db.events, [
            for (var i = 0; i < 50000; i++)
              EventsCompanion.insert(
                id: 'e$i',
                occurredAtUtc: base
                    .add(Duration(minutes: i))
                    .microsecondsSinceEpoch,
                mizanDay: base
                    .add(Duration(minutes: i))
                    .toIso8601String()
                    .substring(0, 10),
                hijri: '1447-07-01',
                tzName: 'UTC',
                refKey: 'item:h1',
                kind: 'done',
                payload: '{}',
              ),
          ]);
        });
      });
      final log = EventLog(db);
      final sw = Stopwatch()..start();
      final got = await log.range(
        const CivilDate(2026, 1, 10),
        const CivilDate(2026, 1, 12),
      );
      sw.stop();
      expect(got.length, 3 * 1440);
      expect(sw.elapsedMilliseconds, lessThan(200));
    });
  });

  group('SettingsRepository', () {
    test('defaults when absent', () async {
      final s = SettingsRepository(db);
      expect(await s.prayerSettings(), isNull);
      expect(await s.prayerSettingsCorrupt(), isFalse); // absent, not corrupt
      expect(await s.location(), isNull);
      expect(await s.languageCode(), isNull);
      expect(await s.arabicDigits(), isFalse);
      expect(await s.onboardingDone(), isFalse);
      expect(await s.notificationsAsked(), isFalse);
      expect(await s.keptPrayers(), PrayerId.values.toSet());
      expect(
        (await s.notificationPrefs()).toJson(),
        NotificationPrefs.defaults().toJson(),
      );
    });

    test(
      'prayer settings saved before travelStayRule still load (D3)',
      () async {
        final ps = PrayerSettings.defaults(
          method: CalcMethod.karachi,
        ).copyWith(asr: AsrMadhab.hanafi, quranInExcused: true);
        final old = ps.toJson()..remove('travelStayRule');
        await db.customStatement(
          'INSERT INTO settings_kv (key, json) VALUES (?, ?)',
          ['prayerSettings', jsonEncode(old)],
        );
        final back = await SettingsRepository(db).prayerSettings();
        expect(back, ps);
        expect(back!.travelStayRule, TravelStayRule.ibnBaz4Days);
      },
    );

    test('firstDay falls back and sticks', () async {
      // Earliest event's day, whatever order they were written in.
      await EventLog(db).appendAll([ev('b', d2), ev('a', d1)]);
      final s = SettingsRepository(db);
      expect(await s.firstDay(d2.addDays(30)), d1);
      expect(await s.firstDay(d2.addDays(60)), d1);
    });

    test(
      'firstDay is today with no events, and the onboarding day wins',
      () async {
        final s = SettingsRepository(db);
        expect(await s.firstDay(d2), d2);
        expect(await s.firstDay(d2.addDays(9)), d2);
        final t = SettingsRepository(
          MizanDatabase.forTesting(NativeDatabase.memory()),
        );
        await t.setOnboardingDone(today: d1);
        await t.setOnboardingDone(today: d2); // never moves
        expect(await t.firstDay(d2.addDays(9)), d1);
      },
    );

    test('round trip', () async {
      final s = SettingsRepository(db);
      final ps = PrayerSettings.defaults(method: CalcMethod.ummAlQura);
      await s.savePrayerSettings(ps);
      await s.savePrayerSettings(ps);
      expect((await s.prayerSettings())!.toJson(), ps.toJson());
      await s.saveLocation(
        const GeoLocation(24.7, 46.6, 'Asia/Riyadh'),
        cityLabel: 'Riyadh',
      );
      expect(await s.location(), const GeoLocation(24.7, 46.6, 'Asia/Riyadh'));
      final np = NotificationPrefs(calmMode: true);
      await s.saveNotificationPrefs(np);
      expect((await s.notificationPrefs()).calmMode, isTrue);
      await s.saveLanguageCode('ar');
      expect(await s.languageCode(), 'ar');
      await s.saveArabicDigits(true);
      expect(await s.arabicDigits(), isTrue);
      await s.setOnboardingDone();
      expect(await s.onboardingDone(), isTrue);
      await s.saveKeptPrayers({PrayerId.isha, PrayerId.fajr});
      expect(await s.keptPrayers(), {PrayerId.fajr, PrayerId.isha});
      await s.setNotificationsAsked();
      expect(await s.notificationsAsked(), isTrue);
      expect(await s.prayerSettingsCorrupt(), isFalse);
    });
  });

  group('corrupt data', () {
    test('unknown event kind throws CorruptDataException', () async {
      await db.customStatement(
        "INSERT INTO events (id, occurred_at_utc, mizan_day, hijri, tz_name, "
        "ref_key, kind, payload) VALUES ('bad1', 1, '2026-12-14', "
        "'1448-06-03', 'UTC', 'item:h1', 'bogus', '{}')",
      );
      await expectLater(
        EventLog(db).all(),
        throwsA(
          isA<CorruptDataException>()
              .having((e) => e.table, 'table', 'events')
              .having((e) => e.rowId, 'rowId', 'bad1'),
        ),
      );
      await expectLater(
        EventLog(db).range(d1, const CivilDate(2026, 12, 20)),
        throwsA(isA<CorruptDataException>()),
      );
    });

    test('corrupt item revision json throws CorruptDataException', () async {
      await db.customStatement(
        "INSERT INTO item_revisions (item_id, revision, effective_from, json, "
        "created_at_utc) VALUES ('h9', 1, '2026-12-10', 'not json', 1)",
      );
      await expectLater(
        ItemRepository(db).loadAll(),
        throwsA(
          isA<CorruptDataException>()
              .having((e) => e.table, 'table', 'item_revisions')
              .having((e) => e.rowId, 'rowId', contains('h9')),
        ),
      );
    });

    test('corrupt settings fall back to defaults', () async {
      Future<void> put(String k, String j) => db.customStatement(
        "INSERT INTO settings_kv (key, json) VALUES ('$k', '$j')",
      );
      await put('prayerSettings', '{"method": 5}');
      await put('location', '{"cityLabel": "x"}');
      await put('notificationPrefs', '[1]');
      await put('languageCode', '7');
      await put('arabicDigits', '"yes"');
      await put('onboardingDone', 'not json');
      await put('keptPrayers', '["fajr", "noon"]');
      final s = SettingsRepository(db);
      expect(await s.prayerSettings(), isNull);
      // Unreadable, not absent: Settings asks for a review (plan 02 carry).
      expect(await s.prayerSettingsCorrupt(), isTrue);
      expect(await s.location(), isNull);
      expect(
        (await s.notificationPrefs()).toJson(),
        NotificationPrefs.defaults().toJson(),
      );
      expect(await s.languageCode(), isNull);
      expect(await s.arabicDigits(), isFalse);
      expect(await s.onboardingDone(), isFalse);
      expect(await s.keptPrayers(), PrayerId.values.toSet());
    });
  });

  test('EnrollmentRepository round trip', () async {
    final r = EnrollmentRepository(db);
    await r.enroll(
      const PathEnrollment(
        itemId: 'h1',
        pathId: 'p',
        contentVersion: 2,
        floor: 1.5,
        startedOn: d1,
      ),
    );
    final e = (await r.all())['h1']!;
    expect(e.pathId, 'p');
    expect(e.contentVersion, 2);
    expect(e.floor, 1.5);
    expect(e.startedOn, d1);
  });
}
