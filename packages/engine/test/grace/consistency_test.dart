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

  // 2026-12-10 = 1 Rajab 1448 (30 days); 2027-01-09 = 1 Sha'ban;
  // 2027-02-08 = 1 Ramadan; 2026-11-11 = 1 Jumada II.
  const rajab1 = CivilDate(2026, 12, 10);
  const rajab30 = CivilDate(2027, 1, 8);

  Item item(
    String id, {
    RepeatRule repeat = const DailyRepeat(),
    CivilDate start = rajab1,
    ItemKind kind = ItemKind.habit,
    Set<String> tags = const {},
    List<Timing> timings = const [AnytimeTiming(AnytimePeriod.day)],
  }) => Item(
    id: id,
    kind: kind,
    name: id,
    timings: timings,
    repeat: repeat,
    startDate: start,
    habitClass: kind == ItemKind.habit ? HabitClass.life : null,
    tags: tags,
  );

  ItemHistory one(Item i) => ItemHistory(i.id, [ItemRevision(i.startDate, i)]);

  LogEvent done(String id, CivilDate d) => clock.stamp(
    id: '$id-${d.toIso()}',
    at: tz.TZDateTime(rz, d.year, d.month, d.day, 12),
    ref: ItemRef.item(id),
    kind: EventKind.done,
  );

  List<LogEvent> doneEvery(
    String id,
    CivilDate from,
    CivilDate to, {
    Set<CivilDate> except = const {},
  }) => [
    for (var d = from; d.compareTo(to) <= 0; d = d.addDays(1))
      if (!except.contains(d)) done(id, d),
  ];

  LogEvent madeUp(String id, CivilDate missed, int hour) => clock.stamp(
    id: '$id-mu-${missed.toIso()}-$hour',
    at: tz.TZDateTime(rz, missed.year, missed.month, missed.day + 1, hour),
    ref: ItemRef.item(id),
    kind: EventKind.madeUp,
    payload: {'targetMizanDay': missed.toIso()},
  );

  Consistency c(
    ItemHistory h,
    CivilDate today,
    List<LogEvent> evs, {
    List<StatePeriod> periods = const [],
    List<ItemHistory> others = const [],
  }) => consistencyFor(
    h,
    today,
    events: EffectiveEvents(evs),
    periods: periods,
    clock: clock,
    all: {h.id: h, for (final o in others) o.id: o},
    weekStart: DateTime.saturday,
    quranInExcused: false,
  );

  Consistency k(int done, int of, int run, int longest, int res, int total) =>
      Consistency(
        done: done,
        of: of,
        currentRun: run,
        longestRun: longest,
        reservesLeft: res,
        totalCompletions: total,
      );

  final gym = one(item('gym'));

  test('30 straight days: 28 of 28, run 30', () {
    expect(
      c(gym, rajab30, doneEvery('gym', rajab1, rajab30)),
      k(28, 28, 30, 30, 2, 30),
    );
  });

  test('one miss uses a reserve: run continues but is not done', () {
    final evs = doneEvery(
      'gym',
      rajab1,
      rajab30,
      except: {const CivilDate(2026, 12, 20)},
    );
    expect(c(gym, rajab30, evs), k(27, 28, 29, 29, 1, 29));
  });

  test('third miss in one Hijri month breaks the run', () {
    final evs = doneEvery(
      'gym',
      rajab1,
      rajab30,
      except: {
        const CivilDate(2026, 12, 11),
        const CivilDate(2026, 12, 12),
        const CivilDate(2027, 1, 1),
      },
    );
    expect(c(gym, rajab30, evs), k(26, 28, 7, 20, 0, 27));
  });

  test('reserves refill on the next Hijri month (1 Ramadan)', () {
    final h = one(item('gym', start: const CivilDate(2027, 1, 20)));
    final evs = doneEvery(
      'gym',
      const CivilDate(2027, 1, 20),
      const CivilDate(2027, 2, 10),
      except: {
        const CivilDate(2027, 2, 1), // Sha'ban
        const CivilDate(2027, 2, 2), // Sha'ban: both reserves gone
        const CivilDate(2027, 2, 8), // 1 Ramadan: refilled
      },
    );
    expect(c(h, const CivilDate(2027, 2, 10), evs), k(19, 22, 19, 19, 1, 19));
  });

  test('reserves show the refill on 1 Ramadan before any completion', () {
    final h = one(item('gym', start: const CivilDate(2027, 1, 20)));
    final evs = doneEvery(
      'gym',
      const CivilDate(2027, 1, 20),
      const CivilDate(2027, 2, 7), // 30 Sha'ban
      except: {const CivilDate(2027, 2, 5), const CivilDate(2027, 2, 6)},
    );
    expect(c(h, const CivilDate(2027, 2, 7), evs), k(17, 19, 17, 17, 0, 17));
    // 1 Ramadan, nothing logged yet: today's unit is skipped, reserves refilled.
    expect(c(h, const CivilDate(2027, 2, 8), evs), k(17, 19, 17, 17, 2, 17));
  });

  test('excused week hides a prayer habit; window reaches back to 28', () {
    const start = CivilDate(2026, 11, 1);
    const today = CivilDate(2026, 12, 14);
    final qiyam = one(item('qiyam', start: start, tags: {kTagPrayer}));
    // Mizan days 2026-12-01..07 (06:00 local to 23:00 local).
    final excused = StatePeriod(
      type: StateType.excused,
      startUtc: DateTime.utc(2026, 12, 1, 3),
      endUtc: DateTime.utc(2026, 12, 7, 20),
    );
    final evs = doneEvery(
      'qiyam',
      start,
      today,
      except: {
        const CivilDate(2026, 11, 12), // inside the reached-back window
        for (var d = 1; d <= 7; d++) CivilDate(2026, 12, d),
      },
    );
    expect(c(qiyam, today, evs, periods: [excused]), k(27, 28, 36, 36, 2, 36));
  });

  test('sick: optional day done counts, not done is skipped', () {
    const today = CivilDate(2026, 12, 20);
    final sick = StatePeriod(
      type: StateType.sick,
      startUtc: DateTime.utc(2026, 12, 14, 3),
      endUtc: DateTime.utc(2026, 12, 15, 20),
    );
    final evs = doneEvery(
      'gym',
      rajab1,
      today,
      except: {const CivilDate(2026, 12, 15)},
    );
    expect(c(gym, today, evs, periods: [sick]), k(10, 10, 10, 10, 2, 10));
  });

  test('weekly TimesPer(3): a week is one unit; current week only if met', () {
    expect(
      naturalUnitOf(const TimesPerRepeat(3, RepeatPeriod.week)),
      NaturalUnit.week,
    );
    expect(
      naturalUnitOf(const MonthlyHijriRepeat({13})),
      NaturalUnit.hijriMonth,
    );
    expect(naturalUnitOf(const DailyRepeat()), NaturalUnit.day);
    // Saturday weeks; 2026-11-14 is a Saturday, 2026-12-14 a Monday.
    const today = CivilDate(2026, 12, 14);
    final h = one(
      item(
        'run',
        repeat: const TimesPerRepeat(3, RepeatPeriod.week),
        start: const CivilDate(2026, 11, 14),
      ),
    );
    final evs = [
      for (final d in [14, 15, 16, 21, 22, 28, 29])
        done('run', CivilDate(2026, 11, d)),
      for (final d in [1, 5, 6, 7, 8, 12]) done('run', CivilDate(2026, 12, d)),
    ];
    // Weeks: met, 2 of 3 (reserve), met, met; current week has 1 so far.
    // Today is in Rajab, past weeks in Jumada II: reserves already refilled.
    expect(c(h, today, evs), k(3, 4, 3, 3, 2, 3));
    // As of the last Jumada II week, one reserve was left.
    expect(c(h, const CivilDate(2026, 12, 9), evs), k(3, 4, 3, 3, 1, 3));
    // 1 Rajab mid-week: this week began in Jumada II, so no refill yet.
    final fewer = evs.where(
      (e) => e.mizanDay.compareTo(const CivilDate(2026, 12, 6)) < 0,
    );
    expect(c(h, rajab1, fewer.toList()), k(2, 3, 2, 2, 1, 2));
    final met = [
      ...evs,
      done('run', const CivilDate(2026, 12, 13)),
      done('run', today),
    ];
    // Current week (1 Rajab month) is met: counts, reserves refilled.
    expect(c(h, today, met), k(4, 5, 4, 4, 2, 4));
  });

  test('a week that ends paused is not a miss', () {
    final run = item(
      'run',
      repeat: const TimesPerRepeat(3, RepeatPeriod.week),
      start: const CivilDate(2026, 11, 14),
    );
    final h = ItemHistory('run', [
      ItemRevision(run.startDate, run),
      ItemRevision(
        const CivilDate(2026, 11, 25), // Wednesday of week 2
        run.copyWith(mode: ItemMode.paused),
      ),
      ItemRevision(const CivilDate(2026, 11, 28), run),
    ]);
    final evs = [
      for (final d in [14, 15, 16, 21, 22, 28, 29])
        done('run', CivilDate(2026, 11, d)),
      for (final d in [1, 5, 6, 7]) done('run', CivilDate(2026, 12, d)),
    ];
    expect(c(h, const CivilDate(2026, 12, 11), evs), k(3, 3, 3, 3, 2, 3));
  });

  const weekly3 = TimesPerRepeat(3, RepeatPeriod.week);

  test('TimesPer weeks then edited to Daily: past weeks stay weeks', () {
    final run = item(
      'run',
      repeat: weekly3,
      start: const CivilDate(2026, 11, 14),
    );
    final h = ItemHistory('run', [
      ItemRevision(run.startDate, run),
      ItemRevision(
        const CivilDate(2026, 12, 12),
        run.copyWith(repeat: const DailyRepeat()),
      ),
    ]);
    // Sat, Mon, Wed each week: the skipped days must not become misses.
    final evs = [
      for (final d in [14, 16, 18, 21, 23, 25, 28, 30])
        done('run', CivilDate(2026, 11, d)),
      for (final d in [2, 5, 7, 9, 12, 13, 14])
        done('run', CivilDate(2026, 12, d)),
    ];
    // 4 met weeks, then 3 daily units.
    expect(c(h, const CivilDate(2026, 12, 14), evs), k(7, 7, 7, 7, 2, 7));
  });

  test('Daily then edited to TimesPer: past days stay days', () {
    final daily = item('d', start: const CivilDate(2026, 12, 1));
    final h = ItemHistory('d', [
      ItemRevision(daily.startDate, daily),
      ItemRevision(
        const CivilDate(2026, 12, 5), // Saturday
        daily.copyWith(repeat: weekly3),
      ),
    ]);
    final evs = doneEvery(
      'd',
      const CivilDate(2026, 12, 1),
      const CivilDate(2026, 12, 14),
      except: {
        for (final d in [8, 9, 10, 11]) CivilDate(2026, 12, d),
      },
    );
    // Dec 1..4 daily, then week Dec 5 (3 done) and current week Dec 12 (3).
    expect(c(h, const CivilDate(2026, 12, 14), evs), k(6, 6, 6, 6, 2, 6));
  });

  test('a week clipped by a Thursday start is not a miss', () {
    final h = one(item('run', repeat: weekly3, start: rajab1)); // Thursday
    final evs = [
      for (final d in [10, 11, 12, 13, 14, 19, 20, 21])
        done('run', CivilDate(2026, 12, d)),
    ];
    // Week Dec 5 (only Thu+Fri possible, both done) is not counted.
    expect(c(h, const CivilDate(2026, 12, 25), evs), k(2, 2, 2, 2, 2, 2));
  });

  test('a week paused for its first 4 days is not a miss', () {
    final run = item(
      'run',
      repeat: weekly3,
      start: const CivilDate(2026, 11, 14),
    );
    final h = ItemHistory('run', [
      ItemRevision(run.startDate, run),
      ItemRevision(
        const CivilDate(2026, 11, 21), // Saturday
        run.copyWith(mode: ItemMode.paused),
      ),
      ItemRevision(const CivilDate(2026, 11, 25), run),
    ]);
    final evs = [
      for (final d in [14, 15, 16, 25, 26, 28, 29, 30])
        done('run', CivilDate(2026, 11, d)),
    ];
    // Week Nov 21: 2 done on its 3 live days -> skipped, no reserve used.
    expect(c(h, const CivilDate(2026, 12, 4), evs), k(2, 2, 2, 2, 2, 2));
  });

  test('edited daily -> Mon/Thu: each unit judged by its own revision', () {
    const today = CivilDate(2026, 12, 14); // Monday
    final daily = item('e', start: const CivilDate(2026, 12, 1));
    final h = ItemHistory('e', [
      ItemRevision(const CivilDate(2026, 12, 1), daily),
      ItemRevision(
        rajab1, // Thursday
        daily.copyWith(
          repeat: const WeekdaysRepeat({DateTime.monday, DateTime.thursday}),
        ),
      ),
    ]);
    final evs = [
      ...doneEvery(
        'e',
        const CivilDate(2026, 12, 1),
        rajab1,
        except: {const CivilDate(2026, 12, 5)}, // a daily-era miss
      ),
      done('e', const CivilDate(2026, 12, 12)), // Saturday: not due, no unit
      done('e', today),
    ];
    // Units: Dec 1..9 daily, Dec 10 (Thu), Dec 14 (Mon).
    expect(c(h, today, evs), k(10, 11, 10, 10, 2, 10));
  });

  test('make-up between Fajr and Dhuhr next morning credits a night item', () {
    const missed = CivilDate(2026, 12, 14);
    final qiyam = one(item('qiyam', tags: {kTagNight}));
    final afterIsha = one(
      item(
        'witr',
        timings: const [
          WindowTiming(
            AnchorOffsetRef(PrayerStartAnchor(PrayerId.isha), Duration.zero),
            ClockRef(23, 0),
          ),
        ],
      ),
    );
    bool credited(ItemHistory h, LogEvent e, [CivilDate d = missed]) =>
        creditedOn(h, d, EffectiveEvents([e]), clock);

    expect(credited(qiyam, madeUp('qiyam', missed, 7)), isTrue);
    expect(
      credited(qiyam, madeUp('qiyam', missed, 7), missed.addDays(1)),
      isFalse,
    );
    expect(
      credited(qiyam, madeUp('qiyam', missed, 13)),
      isFalse,
    ); // after Dhuhr
    // Only the `night` tag makes a night wird; an Isha timing alone does not.
    expect(credited(afterIsha, madeUp('witr', missed, 7)), isFalse);
    expect(
      credited(
        ItemHistory('witr', [
          ItemRevision(
            afterIsha.revisions.single.effectiveFrom,
            afterIsha.latest.copyWith(tags: {kTagNight}),
          ),
        ]),
        madeUp('witr', missed, 7),
      ),
      isTrue,
    );
    expect(
      credited(gym, madeUp('gym', missed, 7)),
      isFalse,
    ); // not a night item
    expect(credited(gym, madeUp('qiyam', missed, 7)), isFalse); // other item

    // In consistency the made-up night counts as done, no reserve used.
    final evs = [...doneEvery('qiyam', rajab1, const CivilDate(2026, 12, 15))]
      ..removeWhere((e) => e.mizanDay == missed);
    evs.add(madeUp('qiyam', missed, 7));
    expect(c(qiyam, const CivilDate(2026, 12, 16), evs), k(6, 6, 6, 6, 2, 6));
  });

  test('non-habit throws; an intake promoted to a habit keeps its units', () {
    final water = one(item('water', kind: ItemKind.intake));
    expect(() => c(water, rajab30, const []), throwsArgumentError);

    final intake = item('p', kind: ItemKind.intake);
    final promoted = ItemHistory('p', [
      ItemRevision(rajab1, intake),
      ItemRevision(
        const CivilDate(2026, 12, 15),
        item('p'), // now a habit
      ),
    ]);
    const today = CivilDate(2026, 12, 16);
    expect(
      c(promoted, today, doneEvery('p', rajab1, today)),
      k(7, 7, 7, 7, 2, 7),
    );
  });
  test('gym after work: days without work are not misses (R75)', () {
    const start = CivilDate(2026, 11, 2); // Monday
    const today = CivilDate(2026, 12, 14); // Monday, not done yet
    const vacation = CivilDate(2026, 12, 8); // Tuesday, work off
    final work = one(
      item(
        'work',
        kind: ItemKind.axiom,
        start: start,
        repeat: const WeekdaysRepeat({1, 2, 3, 4}),
        timings: const [WindowTiming(ClockRef(7, 0), ClockRef(16, 0))],
      ),
    );
    final gym = one(
      item(
        'gym',
        start: start,
        timings: const [AfterEventTiming(AxiomEndAnchor('work'))],
      ),
    );
    final evs = [
      for (var d = start; d.compareTo(today) < 0; d = d.addDays(1))
        if (d.weekday <= DateTime.thursday) done('gym', d),
    ];
    // Six Mon-Thu weeks: 24 work days, every one done; weekends don't count.
    expect(c(gym, today, evs, others: [work]), k(24, 24, 24, 24, 2, 24));
    final off = clock.stamp(
      id: 'off',
      at: tz.TZDateTime(rz, 2026, 12, 8, 6, 30),
      ref: const ItemRef.item('work'),
      kind: EventKind.axiomOff,
    );
    expect(
      c(
        gym,
        today,
        [...evs.where((e) => e.mizanDay != vacation), off],
        others: [work],
      ),
      k(23, 23, 23, 23, 2, 23),
    );
  });
  test('a done month with excused days counts (R76)', () {
    const start = CivilDate(2026, 6, 1);
    const today = CivilDate(2026, 12, 14);
    final beed = one(
      item(
        'beed',
        start: start,
        repeat: const MonthlyHijriRepeat({13}),
        tags: {kTagFast},
      ),
    );
    final evs = <LogEvent>[], excused = <StatePeriod>[];
    for (var d = start; d.compareTo(today) < 0; d = d.addDays(1)) {
      final h = clock.hijriDaytime(d);
      if (h.day == 13) evs.add(done('beed', d));
      // Excused Hijri 20..26 every month.
      if (h.day == 20) {
        excused.add(
          StatePeriod(
            type: StateType.excused,
            startUtc: DateTime.utc(d.year, d.month, d.day, 9),
            endUtc: DateTime.utc(d.year, d.month, d.day + 6, 9),
          ),
        );
      }
    }
    // Muharram..Jumada II 1448: six done months, each with 6 excused days.
    expect(c(beed, today, evs, periods: excused), k(6, 6, 6, 6, 2, 6));
  });

  test('a week with one excused day: done counts, not done is skipped', () {
    final h = one(
      item(
        'w',
        repeat: const TimesPerRepeat(2, RepeatPeriod.week),
        start: const CivilDate(2026, 11, 14), // Saturday
        tags: {kTagPrayer},
      ),
    );
    StatePeriod excusedOn(int day) => StatePeriod(
      type: StateType.excused,
      startUtc: DateTime.utc(2026, 11, day, 3),
      endUtc: DateTime.utc(2026, 11, day, 20),
    );
    final evs = [
      for (final d in [14, 15, 21, 28, 29]) done('w', CivilDate(2026, 11, d)),
    ];
    // Week Nov 14: excused Mon, done twice. Week Nov 21: excused Mon, once.
    expect(
      c(
        h,
        const CivilDate(2026, 12, 5),
        evs,
        periods: [excusedOn(16), excusedOn(23)],
      ),
      k(2, 2, 2, 2, 2, 2),
    );
  });
  test('MonthlyHijri units are Hijri months (R87)', () {
    // 1 Ramadan 1447 .. 20 Rabi I 1448: seven 13ths, two of them (13
    // Shawwal, 13 Dhul Qadah) in April 2026.
    final start = civilOf(const HijriDate(1447, 9, 1));
    final today = civilOf(const HijriDate(1448, 3, 20));
    final h = one(
      item('h13', start: start, repeat: const MonthlyHijriRepeat({13})),
    );
    final evs = [
      for (var d = start; d.compareTo(today) <= 0; d = d.addDays(1))
        if (clock.hijriDaytime(d).day == 13) done('h13', d),
    ];
    expect(evs, hasLength(7));
    expect(c(h, today, evs), k(7, 7, 7, 7, 2, 7));
  });
}
