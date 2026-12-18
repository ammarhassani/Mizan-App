import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/day_context_loader.dart';
import 'package:mizan/app/now_controller.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/app/ui_providers.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/item_repository.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../fakes.dart';

/// Records every SELECT, so a test can show what a recompute reads.
class _Spy extends QueryInterceptor {
  final selects = <String>[];
  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    selects.add(statement);
    return super.runSelect(executor, statement, args);
  }
}

void main() {
  late tz.Location rz;
  setUpAll(() {
    initEngineTimeZones();
    rz = tz.getLocation('Asia/Riyadh');
  });

  const d = CivilDate(2026, 12, 14); // Monday
  const from = CivilDate(2026, 12, 1);
  const riyadh = GeoLocation(24.7136, 46.6753, 'Asia/Riyadh');
  const london = GeoLocation(51.5074, -0.1278, 'Europe/London');
  final umm = PrayerSettings.defaults(method: CalcMethod.ummAlQura);
  tz.TZDateTime t(int hour, [int minute = 0]) =>
      tz.TZDateTime(rz, 2026, 12, 14, hour, minute);

  // Plan 01 fixture (packages/engine/test/now/now_queue_test.dart).
  Item item(
    String id,
    ItemKind kind,
    List<Timing> timings, {
    RepeatRule repeat = const DailyRepeat(),
  }) => Item(
    id: id,
    kind: kind,
    name: id,
    timings: timings,
    repeat: repeat,
    startDate: from,
    habitClass: kind == ItemKind.habit ? HabitClass.life : null,
  );
  final fixture = [
    item('work', ItemKind.axiom, const [
      WindowTiming(ClockRef(7, 0), ClockRef(16, 0)),
    ], repeat: const WeekdaysRepeat({1, 2, 3, 4})),
    item('metformin', ItemKind.intake, const [
      FixedTiming(ClockRef(8, 0)),
    ]).copyWith(critical: true),
    item('vitamin_d', ItemKind.intake, const [
      WindowTiming(ClockRef(8, 0), ClockRef(11, 0)),
    ]),
    item('creatine', ItemKind.intake, const [AnytimeTiming(AnytimePeriod.day)]),
    item('water', ItemKind.intake, const [
      AnytimeTiming(AnytimePeriod.day),
    ]).copyWith(amountType: AmountType.measure, unit: 'L', target: 3),
    item('gym', ItemKind.habit, const [
      AfterEventTiming(AxiomEndAnchor('work')),
    ]),
    item('quran', ItemKind.habit, const [
      AfterEventTiming(PrayerStartAnchor(PrayerId.asr)),
    ]).copyWith(habitClass: HabitClass.worshipVoluntary, tags: {kTagQuran}),
    item(
      'doctor',
      ItemKind.task,
      const [FixedTiming(ClockRef(16, 0))],
      repeat: const OnceRepeat(d),
    ).copyWith(reminderLead: const Duration(hours: 1)),
    item('errand', ItemKind.task, const [
      AnytimeTiming(AnytimePeriod.day),
    ], repeat: const OnceRepeat(from)),
  ];
  const metformin = ItemRef.item('metformin');
  List<String> refs(NowQueue q) => [for (final c in q.cards) c.ref.key];

  late MizanDatabase db;
  late _Spy spy;
  late FakeClock clock;
  setUp(() {
    spy = _Spy();
    db = MizanDatabase.forTesting(NativeDatabase.memory().interceptWith(spy));
    addTearDown(db.close);
    clock = FakeClock(t(8, 5));
  });

  Future<void> seed() async {
    final items = ItemRepository(db);
    for (final i in fixture) {
      await items.create(i, from);
    }
    final s = SettingsRepository(db);
    await s.saveLocation(riyadh);
    await s.savePrayerSettings(umm);
    // The first day is stored once; a first write mid-test would rebuild.
    await s.setOnboardingDone(today: from);
  }

  ProviderContainer container() {
    final c = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(clock),
        contentProvider.overrideWithValue(
          const AsyncData(ContentBundle(seasons: SeasonPack([]), paths: {})),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  /// Every value the Now queue settles on, in order (one live listener).
  List<NowQueue> settled(ProviderContainer c) {
    final out = <NowQueue>[];
    c.listen<AsyncValue<NowView>>(nowViewProvider, (_, v) {
      if (v case AsyncData(:final value) when !v.isLoading) {
        out.add(value.queue);
      }
    }, fireImmediately: true);
    return out;
  }

  Future<NowQueue> emission(List<NowQueue> seen, int n) =>
      eventually(() => seen.length > n ? seen[n] : null);

  test('08:05: the first emission shows metformin', () async {
    await seed();
    final q = await emission(settled(container()), 0);
    expect(refs(q), ['item:metformin']);
  });

  test('log(taken): the next emission has no metformin card', () async {
    await seed();
    final c = container();
    final seen = settled(c);
    await emission(seen, 0);
    final actions = await c.read(logActionsProvider.future);
    await actions.log(
      EventKind.taken,
      ref: metformin,
      occurrenceKey: occurrenceKey(metformin, d, 0),
    );
    final q = await emission(seen, 1);
    expect(refs(q), isNot(contains('item:metformin')));
    expect(q.cards, isEmpty);
  });

  test(
    'log returns the event it wrote; its id is then in eventsProvider',
    () async {
      await seed();
      final c = container();
      c.listen(eventsProvider, (_, _) {});
      final e = await (await c.read(logActionsProvider.future)).log(
        EventKind.taken,
        ref: metformin,
        occurrenceKey: occurrenceKey(metformin, d, 0),
      );
      expect(e.kind, EventKind.taken);
      expect(e.ref, metformin);
      expect(e.occurredAtUtc, plainUtc(t(8, 5)));
      await eventually(
        () =>
            c.read(eventsProvider).value?.events.any((x) => x.id == e.id) ==
                true
            ? true
            : null,
      );
    },
  );

  test('undo brings the metformin card back', () async {
    await seed();
    final c = container();
    final seen = settled(c);
    await emission(seen, 0);
    final actions = await c.read(logActionsProvider.future);
    await actions.log(
      EventKind.taken,
      ref: metformin,
      occurrenceKey: occurrenceKey(metformin, d, 0),
    );
    await emission(seen, 1);
    final taken = (await c.read(eventsProvider.future)).events.single;
    expect(taken.kind, EventKind.taken);
    expect(taken.occurredAtUtc, plainUtc(t(8, 5)));
    await actions.undo(taken.id); // same frozen instant as the dose
    expect(refs(await emission(seen, 2)), ['item:metformin']);
  });

  test(
    'clock to 12:00: Dhuhr card with no data change and no events read',
    () async {
      await seed();
      final seen = settled(container());
      await emission(seen, 0);
      spy.selects.clear();
      clock.set(t(12));
      final q = await emission(seen, 1);
      expect(q.cards.first.ref, ItemRef.prayer(PrayerId.dhuhr));
      expect(spy.selects.where((s) => s.contains('"events"')), isEmpty);
    },
  );

  test('switching the location to Europe/London rebuilds with London '
      'prayer times', () async {
    await seed();
    final seen = settled(container());
    final before = await emission(seen, 0);
    expect(before.nextPrayerAt.location.name, 'Asia/Riyadh');
    await SettingsRepository(db).saveLocation(london);
    final q = await emission(seen, 1);
    final lc = DayClock(london, umm);
    final pd = lc.prayerDay(lc.mizanDayOf(clock.now()));
    final next = PrayerId.values
        .where((p) => pd.start[p]!.isAfter(clock.now()))
        .firstOrNull;
    expect(q.nextPrayerAt.location.name, 'Europe/London');
    expect(q.nextPrayerAt, next == null ? pd.nextFajr : pd.start[next]);
  });

  test('no saved location: SetupRequired until one is saved; '
      'prayer settings default to MWL', () async {
    final c = container();
    c.listen(nowViewProvider, (_, _) {});
    await expectLater(
      c.read(nowViewProvider.future),
      throwsA(isA<SetupRequired>()),
    );
    await SettingsRepository(db).saveLocation(riyadh);
    final dc = await eventually(() => c.read(dayClockProvider).asData?.value);
    expect(dc.loc, riyadh);
    expect(dc.settings.method, CalcMethod.muslimWorldLeague);
    await c.read(nowViewProvider.future);
  });
}
