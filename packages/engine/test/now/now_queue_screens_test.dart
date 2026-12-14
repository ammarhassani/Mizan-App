import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

// What plan 04's screens read from the queue: occurrence index, dose time,
// missed-dose retirement, axiom-held windows, make-ups, counted days.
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
  const from = CivilDate(2026, 12, 1);
  tz.TZDateTime t(int day, int hour, [int minute = 0]) =>
      tz.TZDateTime(rz, 2026, 12, day, hour, minute);

  Item item(String id, ItemKind kind, List<Timing> timings) => Item(
    id: id,
    kind: kind,
    name: id,
    timings: timings,
    repeat: const DailyRepeat(),
    startDate: from,
    habitClass: kind == ItemKind.habit ? HabitClass.life : null,
  );

  final work = item('work', ItemKind.axiom, const [
    WindowTiming(ClockRef(7, 0), ClockRef(16, 0)),
  ]).copyWith(repeat: const WeekdaysRepeat({1, 2, 3, 4}));
  final vitaminD = item('vitamin_d', ItemKind.intake, const [
    WindowTiming(ClockRef(8, 0), ClockRef(11, 0)),
  ]);
  final dose = item('dose', ItemKind.intake, const [
    FixedTiming(ClockRef(8, 0)),
    FixedTiming(ClockRef(20, 0)),
  ]).copyWith(critical: true);

  var n = 0;
  LogEvent ev(
    tz.TZDateTime at,
    ItemRef ref,
    EventKind kind, {
    String? key,
    double? amount,
    Map<String, Object?> payload = const {},
  }) => clock.stamp(
    id: 'e${n++}',
    at: at,
    ref: ref,
    kind: kind,
    occurrenceKey: key,
    amount: amount,
    payload: payload,
  );
  String key(String id, [int index = 0, CivilDate day = d]) =>
      occurrenceKey(ItemRef.item(id), day, index);

  NowQueue queue(
    tz.TZDateTime at,
    List<Item> items, {
    List<LogEvent> events = const [],
  }) => buildNowQueue(
    at,
    DayContext(
      clock: clock,
      mizanDay: clock.mizanDayOf(at),
      items: {
        for (final i in items)
          i.id: ItemHistory(i.id, [ItemRevision(i.startDate, i)]),
      },
      events: EffectiveEvents(events),
      seasons: const SeasonPack([]),
    ),
  );
  List<NowCard> itemCards(NowQueue q) => [
    for (final c in q.cards)
      if (c.ref.type == RefType.item) c,
  ];

  test('dueAt is a fixed dose\'s own time; start carries the lead', () {
    final lead = dose.copyWith(
      timings: const [FixedTiming(ClockRef(8, 0))],
      reminderLead: const Duration(minutes: 10),
    );
    final c = itemCards(queue(t(14, 7, 55), [lead])).single;
    expect(c.start, t(14, 7, 50));
    expect(c.dueAt, t(14, 8));
    // A window has no single time of its own.
    expect(itemCards(queue(t(14, 8, 30), [vitaminD])).single.dueAt, isNull);
  });

  test('index is the timing\'s position', () {
    final cards = itemCards(queue(t(14, 21), [dose]));
    expect([for (final c in cards) c.index], [0, 1]);
    expect([for (final c in cards) c.dueAt], [t(14, 8), t(14, 20)]);
  });

  test('a missed dose retires once a later dose is answered', () {
    final took = ev(
      t(14, 20, 5),
      const ItemRef.item('dose'),
      EventKind.taken,
      key: key('dose', 1),
    );
    expect(itemCards(queue(t(14, 21), [dose], events: [took])), isEmpty);
    // Without that answer the 08:00 card stays until Fajr.
    expect(
      [
        for (final c in itemCards(queue(t(14, 21), [dose]))) c.occurrenceKey,
      ],
      [key('dose', 0), key('dose', 1)],
    );
  });

  group('a window wholly inside an axiom goes to Today\'s list', () {
    TodayEntry vit({double logged = 0, bool done = false}) => TodayEntry(
      ref: const ItemRef.item('vitamin_d'),
      occurrenceKey: key('vitamin_d'),
      logged: logged,
      done: done,
    );

    test('from the axiom\'s start, as an entry, never as a card', () {
      expect(queue(t(14, 6, 50), [work, vitaminD]).todaysList.intake, isEmpty);
      for (final at in [t(14, 7), t(14, 9), t(14, 16, 5)]) {
        final q = queue(at, [work, vitaminD]);
        expect(q.todaysList.intake, [vit()], reason: '$at');
        expect(itemCards(q), isEmpty, reason: '$at');
      }
    });

    test('logging done with its occurrence key marks it done', () {
      final done = ev(
        t(14, 9),
        const ItemRef.item('vitamin_d'),
        EventKind.done,
        key: key('vitamin_d'),
      );
      expect(
        queue(t(14, 10), [work, vitaminD], events: [done]).todaysList.intake,
        [vit(logged: 1, done: true)],
      );
    });

    test('a window reaching past the axiom\'s end still waits for it', () {
      final walk = item('walk', ItemKind.habit, const [
        WindowTiming(ClockRef(15, 0), ClockRef(17, 0)),
      ]);
      final during = queue(t(14, 15, 45), [work, walk]);
      expect(itemCards(during), isEmpty);
      expect(during.todaysList.habits, isEmpty);
      expect(
        [
          for (final c in itemCards(queue(t(14, 16, 5), [work, walk]))) c.ref,
        ],
        [const ItemRef.item('walk')],
      );
    });

    test('allowed during the axiom: a card, not an entry', () {
      final q = queue(t(14, 9), [
        work,
        vitaminD.copyWith(allowedDuring: {'work'}),
      ]);
      expect(itemCards(q).single.ref, const ItemRef.item('vitamin_d'));
      expect(q.todaysList.intake, isEmpty);
    });
  });

  group('make-ups', () {
    final qiyam = item('qiyam', ItemKind.habit, const [
      AfterEventTiming(PrayerStartAnchor(PrayerId.isha)),
    ]).copyWith(habitClass: HabitClass.worshipVoluntary, tags: {kTagNight});
    const missed = MakeUp(ItemRef.item('qiyam'), CivilDate(2026, 12, 13));

    test('last night\'s night wird, between Fajr and Dhuhr only', () {
      final pd = clock.prayerDay(d);
      expect(queue(pd.start[PrayerId.fajr]!, [qiyam]).makeUps, [missed]);
      expect(queue(t(14, 9), [qiyam]).makeUps, [missed]);
      expect(queue(pd.start[PrayerId.dhuhr]!, [qiyam]).makeUps, isEmpty);
      // Not tagged night: no make-up.
      final bedtime = qiyam.copyWith(tags: const {});
      expect(queue(t(14, 9), [bedtime]).makeUps, isEmpty);
    });

    test('a made-up or credited night has none', () {
      final madeUp = ev(
        t(14, 7),
        const ItemRef.item('qiyam'),
        EventKind.madeUp,
        payload: {'targetMizanDay': '2026-12-13'},
      );
      expect(queue(t(14, 7, 5), [qiyam], events: [madeUp]).makeUps, isEmpty);
      final prayed = ev(t(13, 23), const ItemRef.item('qiyam'), EventKind.done);
      expect(queue(t(14, 9), [qiyam], events: [prayed]).makeUps, isEmpty);
    });

    test('a covered night has none', () {
      final sick = ev(
        t(13, 10),
        const ItemRef.none(),
        EventKind.stateStarted,
        payload: {
          'type': 'sick',
          'plannedEndUtc': t(13, 20).toUtc().toIso8601String(),
        },
      );
      expect(queue(t(14, 9), [qiyam], events: [sick]).makeUps, isEmpty);
    });
  });

  test('a counted day stops prompting', () {
    final tasbih = item('tasbih', ItemKind.habit, const [
      AfterEventTiming(PrayerStartAnchor(PrayerId.fajr)),
      AfterEventTiming(PrayerStartAnchor(PrayerId.dhuhr)),
    ]);
    List<String> keys(List<LogEvent> events) => [
      for (final c in itemCards(queue(t(14, 12, 30), [tasbih], events: events)))
        c.occurrenceKey,
    ];
    expect(keys(const []), [key('tasbih', 1)]);
    final afterFajr = ev(
      t(14, 5, 40),
      const ItemRef.item('tasbih'),
      EventKind.done,
      key: key('tasbih', 0),
    );
    expect(keys([afterFajr]), isEmpty);
  });
}
