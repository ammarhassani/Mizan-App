import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  group('hijriMonthRecap', recaps);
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

  tz.TZDateTime t(int day, int hour, [int month = 12]) =>
      tz.TZDateTime(rz, 2026, month, day, hour);

  LogEvent ev(
    String id,
    ItemRef ref,
    EventKind kind,
    tz.TZDateTime at, {
    double? amount,
  }) => clock.stamp(id: id, at: at, ref: ref, kind: kind, amount: amount);

  Item base(String id, ItemKind kind, {List<Timing>? timings}) => Item(
    id: id,
    kind: kind,
    name: id,
    timings: timings ?? const [AnytimeTiming(AnytimePeriod.day)],
    repeat: const DailyRepeat(),
    startDate: const CivilDate(2026, 12, 1),
  );

  ItemHistory one(Item i) => ItemHistory(i.id, [ItemRevision(i.startDate, i)]);

  test('water over 3 days against a 3 L target', () {
    final water = one(base('water', ItemKind.intake).copyWith(target: 3));
    const ref = ItemRef.item('water');
    final e = EffectiveEvents([
      ev('a', ref, EventKind.amountAdded, t(1, 9), amount: 1),
      ev('b', ref, EventKind.amountAdded, t(1, 15), amount: 2),
      ev('c', ref, EventKind.amountAdded, t(2, 9), amount: 1.5),
      ev('d', ref, EventKind.partial, t(3, 9), amount: 3.5),
    ]);
    expect(
      intakeStats(
        water,
        const CivilDate(2026, 12, 1),
        const CivilDate(2026, 12, 3),
        e,
      ),
      const [
        IntakeDayStat(CivilDate(2026, 12, 1), 3, true),
        IntakeDayStat(CivilDate(2026, 12, 2), 1.5, false),
        IntakeDayStat(CivilDate(2026, 12, 3), 3.5, true),
      ],
    );
  });

  test('an untargeted intake with a bare done counts 1', () {
    final vit = one(base('vit', ItemKind.intake));
    final e = EffectiveEvents([
      ev('a', const ItemRef.item('vit'), EventKind.taken, t(1, 9)),
    ]);
    expect(
      intakeStats(
        vit,
        const CivilDate(2026, 12, 1),
        const CivilDate(2026, 12, 2),
        e,
      ),
      const [
        IntakeDayStat(CivilDate(2026, 12, 1), 1, true),
        IntakeDayStat(CivilDate(2026, 12, 2), 0, false),
      ],
    );
  });

  group('intakeConsistency', () {
    const today = CivilDate(2026, 12, 14); // Monday; weeks start Monday

    test('a weekly intake reads in weeks, over a steady 4: "3 of the last 4 '
        'weeks" on the first and the last day of a week, the current week '
        'only once met', () {
      const ref = ItemRef.item('vit');
      final vit = one(
        base('vit', ItemKind.intake).copyWith(
          repeat: const TimesPerRepeat(1, RepeatPeriod.week),
          startDate: const CivilDate(2026, 11, 2),
        ),
      );
      final taken = [
        // Weeks of 16 and 23 November and of 7 December; none the week of
        // 30 November.
        for (final (m, d) in [(11, 18), (11, 25), (12, 9)])
          ev('$m-$d', ref, EventKind.done, t(d, 9, m)),
      ];
      ({int done, int of, NaturalUnit unit}) c(
        CivilDate day,
        List<LogEvent> e,
      ) => intakeConsistency(
        vit,
        EffectiveEvents(e),
        clock,
        day,
        all: {'vit': vit},
      );
      const week = (done: 3, of: 4, unit: NaturalUnit.week);
      const sunday = CivilDate(2026, 12, 20); // the week's last day
      // This week not yet met: the 4 weeks before it.
      expect(c(today, taken), week);
      expect(c(sunday, taken), week);
      // Met: it counts, and the oldest of the 4 leaves.
      expect(c(today, [...taken, ev('mon', ref, EventKind.done, t(14, 9))]), (
        done: 3,
        of: 4,
        unit: NaturalUnit.week,
      ));
      expect(c(sunday, [...taken, ev('sun', ref, EventKind.done, t(20, 9))]), (
        done: 3,
        of: 4,
        unit: NaturalUnit.week,
      ));
    });

    test('a daily intake reads in days since it began; today only once '
        'met', () {
      const ref = ItemRef.item('water');
      final water = one(base('water', ItemKind.intake).copyWith(target: 3));
      final e = EffectiveEvents([
        ev('a', ref, EventKind.amountAdded, t(13, 9), amount: 3),
        ev('b', ref, EventKind.amountAdded, t(14, 9), amount: 1.5),
      ]);
      expect(intakeConsistency(water, e, clock, today, all: {'water': water}), (
        done: 1,
        of: 13,
        unit: NaturalUnit.day,
      ));
    });
  });

  test('axiom time for a week with one axiomOff day', () {
    final work = one(
      base(
        'work',
        ItemKind.axiom,
        timings: const [WindowTiming(ClockRef(7, 0), ClockRef(16, 0))],
      ).copyWith(repeat: const WeekdaysRepeat({1, 2, 3, 4})),
    );
    final off = EffectiveEvents([
      ev('off', const ItemRef.item('work'), EventKind.axiomOff, t(15, 6)),
    ]);
    Duration time(CivilDate a, CivilDate b, EffectiveEvents e) =>
        axiomTime(work, a, b, clock: clock, events: e);
    const mon = CivilDate(2026, 12, 14), sun = CivilDate(2026, 12, 20);
    final none = EffectiveEvents(const []);
    final days = [for (var i = 0; i < 4; i++) mon.addDays(i)];
    final perDay = [for (final d in days) time(d, d, none)];
    expect(perDay.every((p) => p > const Duration(hours: 6)), isTrue);
    expect(time(mon, sun, none), perDay.reduce((a, b) => a + b));
    expect(time(mon.addDays(1), mon.addDays(1), off), Duration.zero);
    expect(time(mon, sun, off), perDay[0] + perDay[2] + perDay[3]);
  });

  test('a sick day removes that day\'s axiom hours', () {
    final work = one(
      base(
        'work',
        ItemKind.axiom,
        timings: const [WindowTiming(ClockRef(7, 0), ClockRef(16, 0))],
      ).copyWith(repeat: const WeekdaysRepeat({1, 2, 3, 4})),
    );
    const mon = CivilDate(2026, 12, 14), wed = CivilDate(2026, 12, 16);
    const none = ItemRef.none();
    final sick = EffectiveEvents([
      clock.stamp(
        id: 's',
        at: t(16, 6),
        ref: none,
        kind: EventKind.stateStarted,
        payload: {'type': 'sick'},
      ),
      clock.stamp(
        id: 'e',
        at: t(16, 20),
        ref: none,
        kind: EventKind.stateEnded,
        payload: {'type': 'sick'},
      ),
    ]);
    final clean = EffectiveEvents(const []);
    Duration time(CivilDate a, CivilDate b, EffectiveEvents e) =>
        axiomTime(work, a, b, clock: clock, events: e);
    expect(time(wed, wed, sick), Duration.zero);
    expect(
      time(mon, mon.addDays(6), sick),
      time(mon, mon.addDays(6), clean) - time(wed, wed, clean),
    );
  });

  test('task stats: done, appointments kept, rescheduled', () {
    final appt = base(
      'appt',
      ItemKind.task,
      timings: const [FixedTiming(ClockRef(10, 0))],
    ).copyWith(repeat: const OnceRepeat(CivilDate(2026, 12, 14)));
    final plain = base(
      'plain',
      ItemKind.task,
    ).copyWith(repeat: const OnceRepeat(CivilDate(2026, 12, 10)));
    final moved = ItemHistory('moved', [
      ItemRevision(
        const CivilDate(2026, 12, 1),
        base(
          'moved',
          ItemKind.task,
          timings: const [FixedTiming(ClockRef(10, 0))],
        ).copyWith(repeat: const OnceRepeat(CivilDate(2026, 12, 20))),
      ),
      ItemRevision(
        const CivilDate(2026, 12, 12),
        base(
          'moved',
          ItemKind.task,
          timings: const [FixedTiming(ClockRef(11, 0))],
        ).copyWith(repeat: const OnceRepeat(CivilDate(2026, 12, 20))),
      ),
    ]);
    final e = EffectiveEvents([
      ev('a', const ItemRef.item('appt'), EventKind.done, t(14, 10)),
      ev('b', const ItemRef.item('plain'), EventKind.done, t(12, 10)),
    ]);
    expect(
      taskStats(
        [one(appt), one(plain), moved],
        const CivilDate(2026, 12, 1),
        const CivilDate(2026, 12, 31),
        e,
        clock: clock,
        all: {'appt': one(appt), 'plain': one(plain), 'moved': moved},
      ),
      const TaskStats(2, 1, 1),
    );
  });

  test('rescheduled compares with the last timed revision', () {
    Item rev(Timing t) => base(
      'm',
      ItemKind.task,
      timings: [t],
    ).copyWith(repeat: const OnceRepeat(CivilDate(2026, 12, 30)));
    final h = ItemHistory('m', [
      ItemRevision(
        const CivilDate(2026, 12, 1),
        rev(const FixedTiming(ClockRef(10, 0))),
      ),
      ItemRevision(
        const CivilDate(2026, 12, 5),
        rev(const AnytimeTiming(AnytimePeriod.day)),
      ),
      ItemRevision(
        const CivilDate(2026, 12, 9),
        rev(const FixedTiming(ClockRef(11, 0))),
      ),
    ]);
    expect(
      taskStats(
        [h],
        const CivilDate(2026, 12, 1),
        const CivilDate(2026, 12, 31),
        EffectiveEvents(const []),
        clock: clock,
        all: {'m': h},
      ),
      const TaskStats(0, 0, 1),
    );
  });

  test('a task after an axiom end counts as kept on a work day', () {
    final work = one(
      base(
        'work',
        ItemKind.axiom,
        timings: const [WindowTiming(ClockRef(7, 0), ClockRef(16, 0))],
      ).copyWith(repeat: const WeekdaysRepeat({1, 2, 3, 4})),
    );
    final gym = one(
      base(
        'gym',
        ItemKind.task,
        timings: const [AfterEventTiming(AxiomEndAnchor('work'))],
      ).copyWith(repeat: const OnceRepeat(CivilDate(2026, 12, 14))),
    );
    final e = EffectiveEvents([
      ev('g', const ItemRef.item('gym'), EventKind.done, t(14, 18)),
    ]);
    expect(
      taskStats(
        [gym],
        const CivilDate(2026, 12, 1),
        const CivilDate(2026, 12, 31),
        e,
        clock: clock,
        all: {'work': work, 'gym': gym},
      ).appointmentsKept,
      1,
    );
  });

  group('prayerConsistency', () {
    const today = CivilDate(2026, 12, 14);
    late ItemRef dhuhr;
    late List<LogEvent> evs;
    late List<StatePeriod> periods;
    setUp(() {
      dhuhr = ItemRef.prayer(PrayerId.dhuhr);
      evs = <LogEvent>[
        for (var d = 1; d <= 13; d++)
          if (d < 5 || d > 7)
            if (d == 12)
              ev('late$d', dhuhr, EventKind.done, t(d, 20)) // after Asr
            else if (d == 13)
              ev('mu$d', dhuhr, EventKind.madeUp, t(d, 12))
            else
              ev('d$d', dhuhr, EventKind.done, t(d, 12)),
        // Done on an excused day: the day is skipped altogether.
        ev('ex', dhuhr, EventKind.done, t(6, 12)),
      ];
      periods = [
        StatePeriod(
          type: StateType.excused,
          startUtc: t(5, 12).toUtc(),
          endUtc: t(7, 12).toUtc(),
        ),
      ];
    });

    test('skips excused days; late and made-up do not count', () {
      expect(
        prayerConsistency(
          PrayerId.dhuhr,
          today,
          events: EffectiveEvents(evs),
          periods: periods,
          clock: clock,
        ),
        const PrayerConsistency(8, 10), // since the first event, 12-01
      );
    });

    test('today counts only once it has a qualifying done', () {
      final withToday = [...evs, ev('t', dhuhr, EventKind.done, t(14, 12))];
      expect(
        prayerConsistency(
          PrayerId.dhuhr,
          today,
          events: EffectiveEvents(withToday),
          periods: periods,
          clock: clock,
        ),
        const PrayerConsistency(9, 11),
      );
    });
    test('Isha done after midnight counts as made up, not within (D1)', () {
      final isha = ItemRef.prayer(PrayerId.isha);
      PrayerConsistency of(tz.TZDateTime at) => prayerConsistency(
        PrayerId.isha,
        today,
        events: EffectiveEvents([
          ev('first', isha, EventKind.done, t(12, 19)),
          ev('x', isha, EventKind.done, at),
        ]),
        periods: const [],
        clock: clock,
      );
      // Both are Mizan day 13; midnight there is about 23:06.
      expect(of(t(13, 22)), const PrayerConsistency(2, 2));
      expect(
        of(t(14, 0).add(const Duration(minutes: 30))),
        const PrayerConsistency(1, 2),
      );
    });

    test('Asr done after twice the shadow counts as made up (D9)', () {
      final asr = ItemRef.prayer(PrayerId.asr);
      PrayerConsistency of(tz.TZDateTime at, [DayClock? c]) =>
          prayerConsistency(
            PrayerId.asr,
            today,
            events: EffectiveEvents([
              ev('first', asr, EventKind.done, t(12, 16)),
              ev('x', asr, EventKind.done, at),
            ]),
            periods: const [],
            clock: c ?? clock,
          );
      // Riyadh, 13 Dec: Asr 14:46, twice the shadow 15:30, Maghrib 17:05.
      expect(of(t(13, 15)), const PrayerConsistency(1, 2));
      expect(of(t(13, 16)), const PrayerConsistency(0, 2));
      // Hanafi: Asr starts at twice the shadow and runs to Maghrib.
      final hanafi = DayClock(
        clock.loc,
        clock.settings.copyWith(asr: AsrMadhab.hanafi),
      );
      expect(of(t(13, 16), hanafi), const PrayerConsistency(2, 2));
    });

    test('a traveller who combines is within window in either mode; a '
        'resident is not (D2, D3)', () {
      PrayerConsistency of(
        PrayerId p,
        tz.TZDateTime at,
        String mode, {
        int? plannedDays,
      }) => prayerConsistency(
        p,
        today,
        events: EffectiveEvents([
          ev('x', ItemRef.prayer(p), EventKind.done, at),
        ]),
        periods: [
          StatePeriod(
            type: StateType.travelling,
            startUtc: t(13, 6).toUtc(),
            plannedEndUtc: plannedDays == null
                ? null
                : t(13 + plannedDays, 6).toUtc(),
            travelMode: TravelMode.values.byName(mode),
          ),
        ],
        clock: clock,
      );
      // Asr prayed at 13:00, in Dhuhr's time; Isha at 18:00, in Maghrib's.
      for (final (p, at) in [
        (PrayerId.asr, t(13, 13)),
        (PrayerId.isha, t(13, 18)),
      ]) {
        expect(of(p, at, 'road'), const PrayerConsistency(1, 1));
        expect(of(p, at, 'staying'), const PrayerConsistency(1, 1));
        expect(
          of(p, at, 'staying', plannedDays: 10),
          const PrayerConsistency(0, 1),
        );
      }
    });

    test('a new user is judged only since the first event (R77)', () {
      final fajr = ItemRef.prayer(PrayerId.fajr);
      final fiveDays = [
        for (var i = 0; i < 5; i++)
          ev(
            'f$i',
            fajr,
            EventKind.done,
            clock
                .prayerDay(today.addDays(-i))
                .start[PrayerId.fajr]!
                .add(const Duration(minutes: 10)),
          ),
      ];
      expect(
        prayerConsistency(
          PrayerId.fajr,
          today,
          events: EffectiveEvents(fiveDays),
          periods: const [],
          clock: clock,
        ),
        const PrayerConsistency(5, 5),
      );
    });
  });
}

void recaps() {
  late DayClock clock;
  setUpAll(() {
    initEngineTimeZones();
    clock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
  });
  const today = CivilDate(2026, 12, 14);
  const ref = ItemRef.item('taraweeh');
  final taraweeh = Item(
    id: 'taraweeh',
    kind: ItemKind.habit,
    name: 'Taraweeh',
    timings: const [AnytimeTiming(AnytimePeriod.day)],
    repeat: const DailyRepeat(),
    startDate: const CivilDate(2025, 1, 1),
    habitClass: HabitClass.worshipVoluntary,
    tags: const {kTagPrayer},
  );
  final h = ItemHistory('taraweeh', [
    ItemRevision(taraweeh.startDate, taraweeh),
  ]);
  tz.TZDateTime at(CivilDate d, int hour) =>
      tz.TZDateTime(clock.loc.zone, d.year, d.month, d.day, hour);
  CivilDate first(int year) => civilOf(HijriDate(year, 9, 1));
  int days(int year) => first(year).daysUntil(civilOf(HijriDate(year, 10, 1)));

  test('this Ramadan vs last Ramadan: an Excused day is in neither count', () {
    final now = first(1447), last = first(1446);
    final excused = [for (var i = 10; i < 15; i++) now.addDays(i)];
    final events = EffectiveEvents([
      for (var i = 0; i < days(1446); i++)
        if (i != 4 && i != 20)
          clock.stamp(
            id: 'l$i',
            at: at(last.addDays(i), 21),
            ref: ref,
            kind: EventKind.done,
          ),
      for (var i = 0; i < days(1447); i++)
        // Not done on day 3; nothing on the Excused days but day 11, whose
        // log does not count either.
        if (i != 3 && (!excused.contains(now.addDays(i)) || i == 11))
          clock.stamp(
            id: 'n$i',
            at: at(now.addDays(i), 21),
            ref: ref,
            kind: EventKind.done,
          ),
    ]);
    final periods = [
      StatePeriod(
        type: StateType.excused,
        startUtc: at(excused.first, 12).toUtc(),
        endUtc: at(excused.last, 12).toUtc(),
      ),
    ];
    final units = consistencyUnits(
      h,
      today,
      events: events,
      periods: periods,
      clock: clock,
      all: {'taraweeh': h},
      weekStart: DateTime.monday,
      quranInExcused: false,
    );
    expect(hijriMonthRecap(units, 1447, 9, clock: clock), (
      done: days(1447) - 6,
      of: days(1447) - 5,
    ));
    expect(hijriMonthRecap(units, 1446, 9, clock: clock), (
      done: days(1446) - 2,
      of: days(1446),
    ));
    // Before the habit began: nothing to recap.
    expect(hijriMonthRecap(units, 1445, 9, clock: clock), (done: 0, of: 0));
  });
}
