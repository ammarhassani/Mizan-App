import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/habit_stats.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  const day = CivilDate(2026, 12, 14);
  late DayClock clock;
  late Map<String, ItemHistory> items;
  late ItemHistory h;
  setUpAll(() {
    initEngineTimeZones();
    clock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
    final item = Item(
      id: 'h',
      kind: ItemKind.habit,
      name: 'h',
      timings: const [AnytimeTiming(AnytimePeriod.day)],
      repeat: const DailyRepeat(),
      startDate: const CivilDate(2026, 12, 1),
      habitClass: HabitClass.life,
    );
    h = ItemHistory('h', [ItemRevision(item.startDate, item)]);
    items = {'h': h};
  });

  LogEvent done(int d) => clock.stamp(
    id: 'e$d',
    at: tz.TZDateTime(clock.loc.zone, 2026, 12, d, 10),
    ref: const ItemRef.item('h'),
    kind: EventKind.done,
    occurrenceKey: occurrenceKey(
      const ItemRef.item('h'),
      CivilDate(2026, 12, d),
      0,
    ),
  );

  DayContext ctx(EffectiveEvents e, {DayClock? c, CivilDate d = day}) =>
      DayContext(
        clock: c ?? clock,
        mizanDay: d,
        items: items,
        events: e,
        seasons: const SeasonPack([]),
      );

  test('same snapshots and day reuse; a log, a settings write or a new '
      'day recompute', () {
    final events = EffectiveEvents([done(2)]);
    final before = habitStatsRuns;
    habitStats(ctx(events), h);
    habitStats(ctx(events), h); // a minute tick: a new context, same data
    expect(habitStatsRuns, before + 1);

    // A log: new events snapshot.
    final c = habitStats(ctx(EffectiveEvents([done(2), done(3)])), h);
    expect(habitStatsRuns, before + 2);
    expect(c.consistency.done, 2);

    // A settings write: a new clock over the same data.
    habitStats(ctx(events, c: DayClock(clock.loc, clock.settings)), h);
    expect(habitStatsRuns, before + 3);

    // The Mizan day rolls over.
    habitStats(ctx(events, d: day.addDays(1)), h);
    expect(habitStatsRuns, before + 4);
  });
}
