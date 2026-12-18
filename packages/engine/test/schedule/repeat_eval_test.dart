import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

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
  const first = CivilDate(2026, 12, 1);

  ItemHistory h(
    String id,
    RepeatRule repeat, {
    ItemKind kind = ItemKind.habit,
    CivilDate startDate = first,
    CivilDate? endDate,
    ItemMode mode = ItemMode.normal,
    bool archived = false,
    double? target,
    Set<String> tags = const {},
    List<Timing> timings = const [AnytimeTiming(AnytimePeriod.day)],
    HabitClass habitClass = HabitClass.life,
  }) => ItemHistory(id, [
    ItemRevision(
      first,
      Item(
        id: id,
        kind: kind,
        name: id,
        timings: timings,
        repeat: repeat,
        startDate: startDate,
        endDate: endDate,
        habitClass: kind == ItemKind.habit ? habitClass : null,
        mode: mode,
        archived: archived,
        target: target,
        tags: tags,
      ),
    ),
  ]);

  LogEvent ev(
    String id,
    String itemId,
    CivilDate day,
    EventKind kind, {
    double? amount,
  }) => clock.stamp(
    id: id,
    at: tz.TZDateTime(rz, day.year, day.month, day.day, 12),
    ref: ItemRef.item(itemId),
    kind: kind,
    amount: amount,
  );

  bool due(
    ItemHistory x,
    CivilDate day, {
    List<LogEvent> events = const [],
    List<ItemHistory> others = const [],
    int weekStart = DateTime.saturday,
  }) => isDueOn(
    x,
    day,
    clock: clock,
    events: EffectiveEvents(events),
    all: {x.id: x, for (final o in others) o.id: o},
    weekStart: weekStart,
  );

  test(
    'gates: daily due, but not before start, after end, archived, paused',
    () {
      expect(due(h('a', const DailyRepeat()), d), isTrue);
      expect(
        due(h('a', const DailyRepeat(), startDate: d.addDays(1)), d),
        isFalse,
      );
      expect(
        due(h('a', const DailyRepeat(), endDate: d.addDays(-1)), d),
        isFalse,
      );
      expect(due(h('a', const DailyRepeat(), archived: true), d), isFalse);
      expect(
        due(h('a', const DailyRepeat(), mode: ItemMode.paused), d),
        isFalse,
      );
    },
  );

  test('Once (non-task) is due only on its date', () {
    final x = h('a', const OnceRepeat(CivilDate(2026, 12, 10)));
    expect(due(x, const CivilDate(2026, 12, 10)), isTrue);
    expect(due(x, const CivilDate(2026, 12, 11)), isFalse);
  });

  test('open Once task rolls forward until done', () {
    final x = h(
      't',
      const OnceRepeat(CivilDate(2026, 12, 10)),
      kind: ItemKind.task,
    );
    expect(due(x, const CivilDate(2026, 12, 9)), isFalse);
    expect(due(x, d), isTrue);
    final done = [ev('e1', 't', const CivilDate(2026, 12, 12), EventKind.done)];
    expect(due(x, const CivilDate(2026, 12, 12), events: done), isTrue);
    expect(due(x, const CivilDate(2026, 12, 13), events: done), isFalse);
  });

  test('a timed Once task (appointment) is due only on its date', () {
    final x = h(
      'doc',
      const OnceRepeat(CivilDate(2026, 12, 13)),
      kind: ItemKind.task,
      timings: const [FixedTiming(ClockRef(16, 0))],
    );
    expect(due(x, const CivilDate(2026, 12, 13)), isTrue);
    expect(due(x, d), isFalse);
  });

  test('Weekdays matches the day of week', () {
    final x = h(
      'w',
      const WeekdaysRepeat({DateTime.monday, DateTime.thursday}),
    );
    expect(due(x, d), isTrue);
    expect(due(x, const CivilDate(2026, 12, 15)), isFalse);
    expect(due(x, const CivilDate(2026, 12, 17)), isTrue);
  });

  test('TimesPer week counts only credited days earlier in the week', () {
    // Saturday week start: the week of 2026-12-14 begins 2026-12-12.
    final x = h('g', const TimesPerRepeat(2, RepeatPeriod.week), target: 20);
    final evs = [
      ev('e0', 'g', const CivilDate(2026, 12, 11), EventKind.done), // last week
      ev('e1', 'g', const CivilDate(2026, 12, 12), EventKind.done),
      ev(
        'e2',
        'g',
        const CivilDate(2026, 12, 13),
        EventKind.partial,
        amount: 5,
      ),
      ev('e3', 'g', d, EventKind.partial, amount: 10),
      ev('e4', 'g', d, EventKind.amountAdded, amount: 10),
    ];
    // Sat counts; Sun's partial is under target; Mon itself is not "before".
    expect(due(x, d, events: evs), isTrue);
    // Sat + Mon (10 + 10 meets target) = 2.
    expect(due(x, const CivilDate(2026, 12, 15), events: evs), isFalse);
    // Monday week start: only Mon counts.
    expect(
      due(
        x,
        const CivilDate(2026, 12, 15),
        events: evs,
        weekStart: DateTime.monday,
      ),
      isTrue,
    );
    expect(due(x, const CivilDate(2026, 12, 19), events: evs), isTrue);
  });

  test('TimesPer month counts a night make-up for the day it made up', () {
    final x = h(
      'm',
      const TimesPerRepeat(1, RepeatPeriod.month),
      tags: {kTagNight},
    );
    // Made up 07:00 on Dec 2 (between Fajr and Dhuhr) for the night of Dec 1.
    final evs = [
      clock.stamp(
        id: 'e1',
        at: tz.TZDateTime(rz, 2026, 12, 2, 7),
        ref: const ItemRef.item('m'),
        kind: EventKind.madeUp,
        payload: {'targetMizanDay': first.toIso()},
      ),
    ];
    expect(due(x, first, events: evs), isTrue);
    // Credited on Dec 1 (the night made up), not Dec 2 (when logged).
    expect(due(x, const CivilDate(2026, 12, 2), events: evs), isFalse);
    expect(due(x, d, events: evs), isFalse);
    expect(due(x, const CivilDate(2027, 1, 1), events: evs), isTrue);
    // A non-night item gets no credit from a make-up.
    final plain = h('m', const TimesPerRepeat(1, RepeatPeriod.month));
    expect(due(plain, d, events: evs), isTrue);
  });

  test('EveryNDays counts from startDate', () {
    final x = h(
      'n',
      const EveryNDaysRepeat(3),
      startDate: const CivilDate(2026, 12, 10),
    );
    expect(due(x, const CivilDate(2026, 12, 10)), isTrue);
    expect(due(x, const CivilDate(2026, 12, 13)), isTrue);
    expect(due(x, d), isFalse);
    expect(due(x, const CivilDate(2026, 12, 16)), isTrue);
  });

  test('MonthlyGregorian day 31 falls on the last day of short months', () {
    final x = h('g31', const MonthlyGregorianRepeat(31));
    expect(due(x, const CivilDate(2027, 2, 28)), isTrue);
    expect(due(x, const CivilDate(2027, 2, 27)), isFalse);
    expect(due(x, const CivilDate(2026, 12, 31)), isTrue);
    expect(due(x, const CivilDate(2026, 12, 30)), isFalse);
    final y = h('g14', const MonthlyGregorianRepeat(14));
    expect(due(y, d), isTrue);
    expect(due(y, const CivilDate(2026, 12, 15)), isFalse);
  });

  test('MonthlyHijri matches the daytime Hijri day', () {
    // 2026-12-14 is 1448-07-05 by day.
    final x = h('h', const MonthlyHijriRepeat({5}));
    expect(due(x, d), isTrue);
    expect(due(x, const CivilDate(2026, 12, 15)), isFalse);
  });

  test('MonthlyHijri can name several days (R15)', () {
    // 1448-07-13..15 are 2026-12-22..24.
    final x = h('beed', const MonthlyHijriRepeat({13, 14, 15}));
    for (final (day, want) in [
      (21, false),
      (22, true),
      (23, true),
      (24, true),
      (25, false),
    ]) {
      expect(due(x, CivilDate(2026, 12, day)), want, reason: '$day');
    }
  });

  test('MonthlyHijri day 30 falls on the last day of a 29-day month', () {
    // Jumada II 1448 has 29 days (ends 2026-12-09); Rajab has 30.
    final x = h('h30', const MonthlyHijriRepeat({30}));
    expect(due(x, const CivilDate(2026, 12, 9)), isTrue);
    expect(due(x, const CivilDate(2026, 12, 8)), isFalse);
    expect(due(x, const CivilDate(2027, 1, 7)), isFalse);
    expect(due(x, const CivilDate(2027, 1, 8)), isTrue);
  });

  test('Linked follows its target; cycle or missing target is false', () {
    final mon = h('mon', const WeekdaysRepeat({DateTime.monday}));
    final l = h('l', const LinkedRepeat('mon'));
    expect(due(l, d, others: [mon]), isTrue);
    expect(due(l, d.addDays(1), others: [mon]), isFalse);
    final x = h('x', const LinkedRepeat('y'));
    final y = h('y', const LinkedRepeat('x'));
    expect(due(x, d, others: [y]), isFalse);
    expect(due(h('z', const LinkedRepeat('nope')), d), isFalse);
  });

  test('anchored on an axiom: not due on a day without that axiom (R75)', () {
    final work = h(
      'work',
      const WeekdaysRepeat({1, 2, 3, 4}),
      kind: ItemKind.axiom,
      timings: const [WindowTiming(ClockRef(7, 0), ClockRef(16, 0))],
    );
    final gym = h(
      'gym',
      const DailyRepeat(),
      timings: const [AfterEventTiming(AxiomEndAnchor('work'))],
    );
    final sat = d.addDays(-2);
    expect(due(gym, d, others: [work]), isTrue);
    expect(due(gym, sat, others: [work]), isFalse);
    expect(due(gym, d), isFalse, reason: 'unknown axiom');
    final off = ev('off', 'work', d, EventKind.axiomOff);
    expect(due(gym, d, others: [work], events: [off]), isFalse);
    final back = clock.stamp(
      id: 'hours',
      at: tz.TZDateTime(rz, d.year, d.month, d.day, 13),
      ref: const ItemRef.item('work'),
      kind: EventKind.axiomHoursChanged,
      payload: {'start': '07:00', 'end': '12:00'},
    );
    expect(due(gym, d, others: [work], events: [off, back]), isTrue);
    // Inside an AnchorOffsetRef too; one present timing keeps it due.
    final window = h(
      'w',
      const DailyRepeat(),
      timings: const [
        WindowTiming(
          AnchorOffsetRef(AxiomStartAnchor('work'), Duration(minutes: 30)),
          ClockRef(22, 0),
        ),
      ],
    );
    expect(due(window, sat, others: [work]), isFalse);
    final mixed = h(
      'm',
      const DailyRepeat(),
      timings: const [
        FixedTiming(ClockRef(8, 0)),
        AfterEventTiming(AxiomEndAnchor('work')),
      ],
    );
    expect(due(mixed, sat, others: [work]), isTrue);
  });

  test('after another item: due only on a day it has an effective done', () {
    final gym = h('gym', const DailyRepeat());
    final shake = h(
      'shake',
      const DailyRepeat(),
      timings: const [AfterEventTiming(ItemDoneAnchor('gym'))],
    );
    final done = ev('g', 'gym', d, EventKind.done);
    final undo = clock.stamp(
      id: 'u',
      at: tz.TZDateTime(rz, d.year, d.month, d.day, 13),
      ref: const ItemRef.item('gym'),
      kind: EventKind.undo,
      payload: {'eventId': 'g'},
    );
    expect(due(shake, d, others: [gym]), isFalse);
    expect(due(shake, d, others: [gym], events: [done]), isTrue);
    expect(due(shake, d, others: [gym], events: [done, undo]), isFalse);
    expect(due(shake, d.addDays(1), others: [gym], events: [done]), isFalse);
  });

  test('after an intake: its dose taken counts as done (R9)', () {
    final dose = h('dose', const DailyRepeat(), kind: ItemKind.intake);
    final walk = h(
      'walk',
      const DailyRepeat(),
      timings: const [AfterEventTiming(ItemDoneAnchor('dose'))],
    );
    expect(due(walk, d, others: [dose]), isFalse);
    final taken = ev('t', 'dose', d, EventKind.taken);
    expect(due(walk, d, others: [dose], events: [taken]), isTrue);
  });

  test('item edited mid-history keeps past days on the old rule', () {
    final daily = h('e', const DailyRepeat()).latest;
    final x = ItemHistory('e', [
      ItemRevision(first, daily),
      ItemRevision(
        const CivilDate(2026, 12, 10),
        daily.copyWith(
          repeat: const WeekdaysRepeat({DateTime.monday, DateTime.thursday}),
        ),
      ),
    ]);
    expect(due(x, const CivilDate(2026, 12, 8)), isTrue);
    expect(due(x, const CivilDate(2026, 12, 12)), isFalse);
    expect(due(x, d), isTrue);
  });

  group('fast-tagged items (Bukhari 1990, Muslim 1141; D5)', () {
    CivilDate on(int month, int day) => civilOf(HijriDate(1448, month, day));
    const fajr = PrayerStartAnchor(PrayerId.fajr);
    const suhoorAt = [
      WindowTiming(
        AnchorOffsetRef(fajr, Duration(minutes: -30)),
        AnchorOffsetRef(fajr, Duration.zero),
      ),
    ];
    const iftarAt = [AfterEventTiming(PrayerStartAnchor(PrayerId.maghrib))];

    test('not due on the two Eids or the days of Tashriq', () {
      for (final day in [on(10, 1), on(12, 10), on(12, 13)]) {
        ItemHistory weekly(Set<String> tags) =>
            h('f', WeekdaysRepeat({day.weekday}), tags: tags);
        expect(due(weekly({kTagFast}), day), isFalse, reason: '$day');
        expect(due(weekly({}), day), isTrue, reason: '$day');
      }
      final arafah = on(12, 9);
      expect(
        due(h('f', WeekdaysRepeat({arafah.weekday}), tags: {kTagFast}), arafah),
        isTrue,
      );
    });

    test('suhoor serves the next day: held the night before Eid', () {
      final eid = on(10, 1);
      final suhoor = h(
        's',
        const DailyRepeat(),
        tags: {kTagFast},
        timings: suhoorAt,
      );
      final iftar = h(
        'i',
        const DailyRepeat(),
        tags: {kTagFast},
        timings: iftarAt,
      );
      expect(due(suhoor, eid.addDays(-1)), isFalse);
      expect(due(suhoor, eid), isTrue, reason: 'it serves 2 Shawwal');
      expect(due(iftar, eid.addDays(-1)), isTrue);
      expect(due(iftar, eid), isFalse);
    });

    group('no lone-Friday voluntary fast (Bukhari 1985, Muslim 1144)', () {
      const fri = CivilDate(2026, 12, 18); // 9 Rajab 1448
      ItemHistory fast(String id, RepeatRule r, {List<Timing>? timings}) => h(
        id,
        r,
        tags: {kTagFast},
        habitClass: HabitClass.worshipVoluntary,
        timings: timings ?? const [AnytimeTiming(AnytimePeriod.day)],
      );
      final friday = fast('fri', const WeekdaysRepeat({DateTime.friday}));

      test('not due on a Friday with no fast on Thursday or Saturday', () {
        expect(fri.weekday, DateTime.friday);
        expect(due(friday, fri), isFalse);
        expect(due(friday, fri.addDays(7)), isFalse);
        // A life habit tagged fast, or any habit untagged, is not held.
        expect(
          due(h('f', const WeekdaysRepeat({5}), tags: {kTagFast}), fri),
          isTrue,
        );
        expect(
          due(
            h(
              'f',
              const WeekdaysRepeat({5}),
              habitClass: HabitClass.worshipVoluntary,
            ),
            fri,
          ),
          isTrue,
        );
      });

      test('due when the user keeps Thursday or Saturday too', () {
        expect(due(fast('f', const WeekdaysRepeat({5, 6})), fri), isTrue);
        final thursday = fast('thu', const WeekdaysRepeat({DateTime.thursday}));
        expect(due(friday, fri, others: [thursday]), isTrue);
        // A flexible "n a week" counts Thursday only once it is fasted.
        final twice = fast('twice', const TimesPerRepeat(2, RepeatPeriod.week));
        expect(due(twice, fri), isFalse);
        expect(
          due(
            twice,
            fri,
            events: [ev('t', 'twice', fri.addDays(-1), EventKind.done)],
          ),
          isTrue,
        );
      });

      test('due on a Friday that is a White Day, Arafah or Ashura', () {
        for (final (day, hijri) in [
          (const CivilDate(2027, 11, 12), '1449-06-13'),
          (const CivilDate(2030, 4, 12), '1451-12-09'),
          (const CivilDate(2031, 5, 2), '1453-01-10'),
        ]) {
          expect(clock.hijriDaytime(day).toIso(), hijri);
          final f = fast('f', WeekdaysRepeat({day.weekday}));
          expect(due(f, day), isTrue, reason: hijri);
        }
      });

      test('a suhoor for Friday on Thursday night does not loop', () {
        final s = fast('s', const DailyRepeat(), timings: suhoorAt);
        expect(due(s, fri.addDays(-1)), isTrue);
      });

      test('Dawud\'s fast may fall on a Friday alone (R4, tape 178)', () {
        final dawud = h(
          'dawud',
          const EveryNDaysRepeat(2),
          startDate: const CivilDate(2026, 12, 16),
          tags: {kTagFast},
          habitClass: HabitClass.worshipVoluntary,
        );
        expect(due(dawud, fri), isTrue);
        expect(due(dawud, fri.addDays(-1)), isFalse);
        // Every third day is not Dawud's fast: a lone Friday is held.
        final third = h(
          'third',
          const EveryNDaysRepeat(3),
          startDate: const CivilDate(2026, 12, 15),
          tags: {kTagFast},
          habitClass: HabitClass.worshipVoluntary,
        );
        expect(due(third, fri), isFalse);
      });
    });

    test('ramadan-tagged fasts are due only for a Ramadan fast', () {
      const tags = {kTagFast, kTagRamadan};
      final ramadan = on(9, 1);
      final suhoor = h('s', const DailyRepeat(), tags: tags, timings: suhoorAt);
      final iftar = h('i', const DailyRepeat(), tags: tags, timings: iftarAt);
      expect(due(suhoor, ramadan.addDays(-1)), isTrue, reason: 'for 1 Ramadan');
      expect(due(iftar, ramadan.addDays(-1)), isFalse);
      expect(due(iftar, ramadan), isTrue);
      expect(due(suhoor, on(8, 10)), isFalse);
      expect(due(iftar, on(8, 10)), isFalse);
    });

    test('the guard holds a timing, not the item: the last iftar stays', () {
      final meals = h(
        'r',
        const DailyRepeat(),
        tags: {kTagFast, kTagRamadan},
        timings: [...suhoorAt, ...iftarAt],
        habitClass: HabitClass.worshipVoluntary,
      );
      final last = on(10, 1).addDays(-1);
      expect(due(meals, last), isTrue, reason: 'its iftar');
      final o = expandOccurrences(
        last,
        items: [meals],
        clock: clock,
        events: EffectiveEvents(const []),
        weekStart: DateTime.saturday,
      );
      expect([for (final x in o) x.index], [1], reason: 'no suhoor for Eid');
    });

    test('a start past midnight serves the next day, wrapped or not', () {
      // Isha + 5 h is after midnight in Riyadh and before the next Fajr; it
      // resolves on the same prayer day, so it does not wrap.
      final late = h(
        'l',
        const DailyRepeat(),
        tags: {kTagFast},
        timings: const [
          FixedTiming(
            AnchorOffsetRef(
              PrayerStartAnchor(PrayerId.isha),
              Duration(hours: 5),
            ),
          ),
        ],
      );
      final eid = on(10, 1);
      expect(due(late, eid.addDays(-1)), isFalse, reason: 'it serves Eid');
      expect(due(late, eid), isTrue, reason: 'it serves 2 Shawwal');
    });

    test('from 16 Sha\'ban only for one who already keeps the fast', () {
      final mid = on(8, 16);
      var monday = mid;
      while (monday.weekday != DateTime.monday) {
        monday = monday.addDays(1);
      }
      final fast = h(
        'm',
        const WeekdaysRepeat({DateTime.monday}),
        tags: {kTagFast},
        habitClass: HabitClass.worshipVoluntary,
      );
      final kept = [
        ev('a', 'm', monday.addDays(-7), EventKind.done),
        ev('b', 'm', monday.addDays(-14), EventKind.done),
      ];
      expect(due(fast, monday), isFalse);
      expect(due(fast, monday, events: kept.take(1).toList()), isFalse);
      expect(due(fast, monday, events: kept), isTrue);
      expect(due(fast, monday.addDays(-7)), isTrue, reason: 'before the 16th');
      expect(
        due(h('m', const WeekdaysRepeat({DateTime.monday})), monday),
        isTrue,
      );
      // D5 is about voluntary fasts: an owed (qada) fast is never held.
      for (final owed in [
        h('q', const WeekdaysRepeat({DateTime.monday}), tags: {kTagFast}),
        h(
          'q',
          OnceRepeat(monday),
          kind: ItemKind.task,
          startDate: monday,
          tags: {kTagFast},
        ),
      ]) {
        expect(due(owed, monday), isTrue, reason: owed.latest.kind.name);
      }
    });

    // R17: far north in May, Fajr comes soon after midnight, so suhoor at
    // Fajr - 30 starts before midnight. It still serves the next day.
    test('suhoor serves the next day where Fajr follows midnight closely', () {
      final north = DayClock(
        const GeoLocation(64.5401, 40.5433, 'Europe/Moscow'),
        PrayerSettings.defaults(
          method: CalcMethod.muslimWorldLeague,
        ).copyWith(highLat: HighLatRule.middleOfTheNight),
      );
      final eid = civilOf(const HijriDate(1448, 12, 10));
      final fajr = north.prayerDay(eid).start[PrayerId.fajr]!;
      expect(fajr.hour, 0, reason: 'Fajr just after midnight: $fajr');
      expect(fajr.minute, lessThan(30));
      final suhoor = h(
        's',
        const DailyRepeat(),
        tags: {kTagFast},
        timings: suhoorAt,
      );
      bool dueNorth(CivilDate day) => isDueOn(
        suhoor,
        day,
        clock: north,
        events: EffectiveEvents(const []),
        all: {suhoor.id: suhoor},
        weekStart: DateTime.saturday,
      );
      expect(
        dueNorth(eid.addDays(-1)),
        isFalse,
        reason: 'the night before Eid',
      );
      expect(
        dueNorth(eid.addDays(3)),
        isTrue,
        reason: 'it serves 14 Dhul Hijjah',
      );
    });
  });

  group('a habit with several timings (R5)', () {
    const fajr = PrayerStartAnchor(PrayerId.fajr);
    const dhuhr = PrayerStartAnchor(PrayerId.dhuhr);
    ItemHistory two({double? target}) => h(
      'tasbih',
      const DailyRepeat(),
      target: target,
      timings: const [AfterEventTiming(fajr), AfterEventTiming(dhuhr)],
    );
    LogEvent at(int hour, EventKind kind, {int? index, double? amount}) =>
        clock.stamp(
          id: 'c$hour$index$kind',
          at: tz.TZDateTime(rz, d.year, d.month, d.day, hour),
          ref: const ItemRef.item('tasbih'),
          kind: kind,
          occurrenceKey: index == null
              ? null
              : occurrenceKey(const ItemRef.item('tasbih'), d, index),
          amount: amount,
        );
    bool credited(ItemHistory x, List<LogEvent> events) =>
        creditedOn(x, d, EffectiveEvents(events), clock);

    test('is credited once every due occurrence is done', () {
      final first = at(6, EventKind.done, index: 0);
      final second = at(13, EventKind.done, index: 1);
      expect(credited(two(), [first]), isFalse);
      expect(credited(two(), [first, second]), isTrue);
      // The same occurrence twice is still one of two.
      expect(
        credited(two(), [first, at(7, EventKind.done, index: 0)]),
        isFalse,
      );
      // A bare done names no occurrence.
      expect(credited(two(), [at(6, EventKind.done)]), isFalse);
    });

    test('or, with a target, once the amounts reach it', () {
      final some = at(6, EventKind.amountAdded, amount: 1);
      expect(credited(two(target: 2), [some]), isFalse);
      expect(
        credited(two(target: 2), [some, at(13, EventKind.partial, amount: 1)]),
        isTrue,
      );
      // Without a target, amounts alone do not count a day of several.
      expect(credited(two(), [some]), isFalse);
    });

    test('one timing: any done counts, as before', () {
      final one = h(
        'tasbih',
        const DailyRepeat(),
        timings: const [AfterEventTiming(fajr)],
      );
      expect(credited(one, [at(6, EventKind.done)]), isTrue);
    });
  });
}
