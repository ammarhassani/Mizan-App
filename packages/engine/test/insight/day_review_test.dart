import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

// Muhasabah's "blessings to thank for" and "to return to".
void main() {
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

  const d = CivilDate(2026, 12, 14); // Monday
  tz.TZDateTime t(int hour, [int minute = 0]) =>
      tz.TZDateTime(rz, 2026, 12, 14, hour, minute);

  Item item(String id, ItemKind kind, Timing timing) => Item(
    id: id,
    kind: kind,
    name: id,
    timings: [timing],
    repeat: const DailyRepeat(),
    startDate: const CivilDate(2026, 12, 1),
    habitClass: kind == ItemKind.habit ? HabitClass.life : null,
  );
  final items = [
    item(
      'walk',
      ItemKind.habit,
      const WindowTiming(ClockRef(16, 30), ClockRef(17, 30)),
    ),
    item(
      'reading',
      ItemKind.habit,
      const AfterEventTiming(PrayerStartAnchor(PrayerId.isha)),
    ),
    item(
      'stretch',
      ItemKind.habit,
      const WindowTiming(ClockRef(9, 0), ClockRef(10, 0)),
    ),
    item('vit', ItemKind.intake, const AnytimeTiming(AnytimePeriod.day)),
    item(
      'wird',
      ItemKind.habit,
      const AnytimeTiming(AnytimePeriod.day),
    ).copyWith(amountType: AmountType.count, unit: 'pages', target: 10),
  ];
  const pack = SeasonPack([
    SeasonCardDef(
      id: 'monday',
      layer: SeasonLayer.weekly,
      trigger: WeekdayTrigger(DateTime.monday),
    ),
  ]);

  var n = 0;
  LogEvent ev(
    tz.TZDateTime at,
    ItemRef ref,
    EventKind kind, {
    double? amount,
    Map<String, Object?> payload = const {},
  }) => clock.stamp(
    id: 'e${n++}',
    at: at,
    ref: ref,
    kind: kind,
    occurrenceKey: ref.type == RefType.none ? null : occurrenceKey(ref, d, 0),
    amount: amount,
    payload: payload,
  );

  DayReview review(List<LogEvent> events) => dayReview(
    DayContext(
      clock: clock,
      mizanDay: d,
      items: {
        for (final i in items)
          i.id: ItemHistory(i.id, [ItemRevision(i.startDate, i)]),
      },
      events: EffectiveEvents(events),
      seasons: pack,
    ),
    t(22),
  );

  late final day = [
    ev(t(5, 30), ItemRef.prayer(PrayerId.fajr), EventKind.done),
    ev(t(9), const ItemRef.item('vit'), EventKind.done),
    ev(t(9, 30), const ItemRef.item('stretch'), EventKind.skipped),
    ev(t(12, 10), ItemRef.prayer(PrayerId.dhuhr), EventKind.done),
    ev(t(13), const ItemRef.season('monday'), EventKind.done),
    ev(t(14), const ItemRef.item('wird'), EventKind.amountAdded, amount: 10),
  ];

  test('done: completed prayers, items and seasons, in order', () {
    expect(review(day).done, [
      ItemRef.prayer(PrayerId.fajr),
      const ItemRef.item('vit'),
      ItemRef.prayer(PrayerId.dhuhr),
      const ItemRef.season('monday'),
      const ItemRef.item('wird'),
    ]);
  });

  test('open: unanswered, its window ended; skipped is not open', () {
    final pd = clock.prayerDay(d);
    final open = review(day).open;
    expect(
      [for (final c in open) c.ref.key],
      ['prayer:asr', 'prayer:maghrib', 'item:walk'],
    );
    expect(
      open.last,
      NowCard(
        level: Ladder.timedHabit,
        ref: const ItemRef.item('walk'),
        occurrenceKey: occurrenceKey(const ItemRef.item('walk'), d, 0),
        start: t(16, 30),
        deadline: t(17, 30),
      ),
    );
    expect(open.first.deadline, pd.window(PrayerId.asr).end);
  });

  test('excused-hidden prayers are in neither list', () {
    final excused = ev(
      t(4),
      const ItemRef.none(),
      EventKind.stateStarted,
      payload: {'type': 'excused'},
    );
    final r = review([excused]);
    bool prayer(ItemRef ref) => ref.type == RefType.prayer;
    expect(r.done.where(prayer), isEmpty);
    expect(r.open.where((c) => prayer(c.ref)), isEmpty);
    expect([for (final c in r.open) c.ref.key], ['item:stretch', 'item:walk']);
  });

  test('a habit with two timings: open only until both are done, then '
      'done only', () {
    final twice =
        item(
          'dhikr',
          ItemKind.habit,
          const WindowTiming(ClockRef(7, 0), ClockRef(8, 0)),
        ).copyWith(
          timings: const [
            WindowTiming(ClockRef(7, 0), ClockRef(8, 0)),
            WindowTiming(ClockRef(16, 0), ClockRef(17, 0)),
          ],
        );
    const ref = ItemRef.item('dhikr');
    LogEvent did(int i, tz.TZDateTime at) => clock.stamp(
      id: 'e${n++}',
      at: at,
      ref: ref,
      kind: EventKind.done,
      occurrenceKey: occurrenceKey(ref, d, i),
    );
    DayReview of(List<LogEvent> events) => dayReview(
      DayContext(
        clock: clock,
        mizanDay: d,
        items: {
          'dhikr': ItemHistory('dhikr', [ItemRevision(twice.startDate, twice)]),
        },
        events: EffectiveEvents(events),
        seasons: pack,
      ),
      t(22),
    );
    List<String> habit(DayReview r) => [
      for (final c in r.open)
        if (c.ref == ref) c.occurrenceKey,
    ];
    final first = did(0, t(7, 30));
    var r = of([first]);
    expect(r.done, isEmpty);
    expect(habit(r), [occurrenceKey(ref, d, 1)]);
    r = of([first, did(1, t(16, 30))]);
    expect(r.done, [ref]);
    expect(habit(r), isEmpty);
  });

  test('by the one counted-day rule: amounts reaching the target are done, '
      'never open', () {
    final water = item(
      'water',
      ItemKind.intake,
      const WindowTiming(ClockRef(8, 0), ClockRef(11, 0)),
    ).copyWith(amountType: AmountType.measure, unit: 'L', target: 1);
    final pages = item(
      'pages',
      ItemKind.habit,
      const WindowTiming(ClockRef(9, 0), ClockRef(10, 0)),
    ).copyWith(amountType: AmountType.count, unit: 'pages', target: 4);
    final r = dayReview(
      DayContext(
        clock: clock,
        mizanDay: d,
        items: {
          for (final i in [water, pages])
            i.id: ItemHistory(i.id, [ItemRevision(i.startDate, i)]),
        },
        events: EffectiveEvents([
          for (final (at, id, amount) in [
            (t(8, 30), 'water', .5),
            (t(9, 10), 'pages', 2.0),
            (t(9, 40), 'pages', 2.0),
            (t(10, 30), 'water', .5),
          ])
            ev(at, ItemRef.item(id), EventKind.partial, amount: amount),
        ]),
        seasons: pack,
      ),
      t(22),
    );
    expect(
      r.done,
      unorderedEquals(const [ItemRef.item('water'), ItemRef.item('pages')]),
    );
    expect(r.open.where((c) => c.ref.type == RefType.item), isEmpty);
  });

  test('a prayer logged before Excused began that day is in neither', () {
    final r = review([
      ev(t(5, 30), ItemRef.prayer(PrayerId.fajr), EventKind.done),
      ev(
        t(10),
        const ItemRef.none(),
        EventKind.stateStarted,
        payload: {'type': 'excused'},
      ),
    ]);
    expect(r.done, isNot(contains(ItemRef.prayer(PrayerId.fajr))));
    expect(r.open.where((c) => c.ref.type == RefType.prayer), isEmpty);
  });
}
