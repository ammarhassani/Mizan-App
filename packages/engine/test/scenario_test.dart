import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  initEngineTimeZones();
  final rz = tz.getLocation('Asia/Riyadh');
  final clock = DayClock(
    const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
    PrayerSettings.defaults(method: CalcMethod.ummAlQura),
  );

  const d1 = CivilDate(2026, 12, 14); // Monday
  const d2 = CivilDate(2026, 12, 15);
  const d3 = CivilDate(2026, 12, 16);
  tz.TZDateTime t(int day, int hour, [int minute = 0]) =>
      tz.TZDateTime(rz, 2026, 12, day, hour, minute);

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
    startDate: d1,
    habitClass: kind == ItemKind.habit ? HabitClass.life : null,
  );

  final work = item('work', ItemKind.axiom, const [
    WindowTiming(ClockRef(7, 0), ClockRef(16, 0)),
  ], repeat: const WeekdaysRepeat({1, 2, 3, 4}));
  final metformin = item('metformin', ItemKind.intake, const [
    FixedTiming(ClockRef(8, 0)),
  ]).copyWith(critical: true);
  final vitaminD = item('vitamin_d', ItemKind.intake, const [
    WindowTiming(ClockRef(8, 0), ClockRef(11, 0)),
  ]);
  final creatine = item('creatine', ItemKind.intake, const [
    AnytimeTiming(AnytimePeriod.day),
  ]);
  final water = item('water', ItemKind.intake, const [
    AnytimeTiming(AnytimePeriod.day),
  ]).copyWith(amountType: AmountType.measure, unit: 'L', target: 3);
  final gym = item('gym', ItemKind.habit, const [
    AfterEventTiming(AxiomEndAnchor('work')),
  ]);
  final quran = item('quran', ItemKind.habit, const [
    AfterEventTiming(PrayerStartAnchor(PrayerId.asr)),
  ]).copyWith(habitClass: HabitClass.worshipVoluntary, tags: {kTagQuran});
  final qiyam = item('qiyam', ItemKind.habit, const [
    AfterEventTiming(PrayerStartAnchor(PrayerId.isha)),
  ]).copyWith(habitClass: HabitClass.worshipVoluntary, tags: {kTagNight});
  final doctor = item(
    'doctor',
    ItemKind.task,
    const [FixedTiming(ClockRef(16, 0))],
    repeat: const OnceRepeat(d1),
  ).copyWith(reminderLead: const Duration(hours: 1));
  final errand = item('errand', ItemKind.task, const [
    AnytimeTiming(AnytimePeriod.day),
  ], repeat: const OnceRepeat(d1));
  final fixture = [
    work,
    metformin,
    vitaminD,
    creatine,
    water,
    gym,
    quran,
    qiyam,
    doctor,
    errand,
  ];
  final histories = {
    for (final i in fixture) i.id: ItemHistory(i.id, [ItemRevision(d1, i)]),
  };

  var n = 0;
  LogEvent ev(
    tz.TZDateTime at,
    String id,
    EventKind kind, {
    double? amount,
    Map<String, Object?> payload = const {},
  }) => clock.stamp(
    id: 'e${n++}',
    at: at,
    ref: ItemRef.item(id),
    kind: kind,
    amount: amount,
    payload: payload,
  );

  DayContext ctx(CivilDate day, List<LogEvent> events) => DayContext(
    clock: clock,
    mizanDay: day,
    items: histories,
    events: EffectiveEvents(events),
    seasons: const SeasonPack([]),
  );

  Consistency gymOn(CivilDate today, List<LogEvent> events) => consistencyFor(
    histories['gym']!,
    today,
    events: EffectiveEvents(events),
    periods: statePeriodsFrom(EffectiveEvents(events)),
    clock: clock,
    all: histories,
    weekStart: clock.settings.weekStart,
    quranInExcused: clock.settings.quranInExcused,
  );

  // Day 1 gym done; day 2 gym missed; Qiyam of night 1 made up on day 2.
  final gymDone = ev(t(14, 17), 'gym', EventKind.done);
  final qiyamMadeUp = ev(
    t(15, 7),
    'qiyam',
    EventKind.madeUp,
    payload: {'targetMizanDay': d1.toIso()},
  );
  final waterAdds = [
    for (final h in [9, 12, 15])
      ev(t(15, h), 'water', EventKind.amountAdded, amount: 1),
  ];
  final sick = clock.stamp(
    id: 'sick',
    at: t(16, 6),
    ref: const ItemRef.none(),
    kind: EventKind.stateStarted,
    payload: {'type': 'sick'},
  );
  final events = [gymDone, qiyamMadeUp, ...waterAdds, sick];

  test('gym done after work on day 1 is credited', () {
    expect(
      creditedOn(histories['gym']!, d1, EffectiveEvents(events), clock),
      isTrue,
    );
    expect(gymOn(d2, events).totalCompletions, 1);
  });

  test('gym missed on day 2 uses a reserve; run continues, day 2 not done', () {
    final onD2 = gymOn(d2, events);
    final onD3 = gymOn(d3, events);
    expect(onD3.reservesLeft, onD2.reservesLeft - 1);
    expect(onD3.currentRun, onD2.currentRun);
    expect(onD3.totalCompletions, onD2.totalCompletions);
    expect(
      creditedOn(histories['gym']!, d2, EffectiveEvents(events), clock),
      isFalse,
    );
  });

  test('a sick day removes Work and its banner', () {
    final e = EffectiveEvents(events);
    final periods = statePeriodsFrom(e);
    final sickIds = sickAxiomIds(d3, histories.values, periods, clock);
    expect(sickIds, {'work'});
    final day = axiomDayFor(
      d3,
      axioms: [histories['work']!],
      clock: clock,
      events: e,
      coveredBySick: sickIds,
      weekStart: clock.settings.weekStart,
    );
    expect(day.segments, isEmpty);
    expect(buildNowQueue(t(16, 12), ctx(d3, events)).banner, isNull);
    // A healthy Wednesday would have Work.
    final healthy = buildNowQueue(t(16, 12), ctx(d3, [gymDone]));
    expect(healthy.banner?.axiomId, 'work');
  });

  test('a made-up Qiyam credits the previous night', () {
    expect(
      creditedOn(histories['qiyam']!, d1, EffectiveEvents(events), clock),
      isTrue,
    );
    expect(
      creditedOn(histories['qiyam']!, d2, EffectiveEvents(events), clock),
      isFalse,
    );
  });

  test('water reaches 3 L on Today\'s list', () {
    final w = buildNowQueue(t(15, 18), ctx(d2, events)).todaysList.intake
        .singleWhere((e) => e.ref == const ItemRef.item('water'));
    expect(w.done, isTrue);
    expect(w.logged, 3);
    expect(w.target, 3);
  });

  test('notification plan fits the budget with metformin first', () {
    final plan = planNotifications(
      from: t(14, 7),
      contextFor: (day) => ctx(day, const []),
      prefs: NotificationPrefs.defaults(),
    );
    expect(plan.length, lessThanOrEqualTo(64));
    expect(plan.first.channel, NotificationChannel.critical);
    expect(plan.first.ref, const ItemRef.item('metformin'));
    expect(plan.first.at, t(14, 8));
  });
}
