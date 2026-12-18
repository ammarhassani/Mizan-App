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
  const from = CivilDate(2026, 12, 1);
  tz.TZDateTime t(int day, int hour, [int minute = 0]) =>
      tz.TZDateTime(rz, 2026, 12, day, hour, minute);
  PrayerDay pd() => clock.prayerDay(d);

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

  // The owner's day: Work Mon-Thu 07:00-16:00 and what fits around it.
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
  final doctor = item(
    'doctor',
    ItemKind.task,
    const [FixedTiming(ClockRef(16, 0))],
    repeat: const OnceRepeat(d),
  ).copyWith(reminderLead: const Duration(hours: 1));
  final errand = item('errand', ItemKind.task, const [
    AnytimeTiming(AnytimePeriod.day),
  ], repeat: const OnceRepeat(from));
  final fixture = [
    work,
    metformin,
    vitaminD,
    creatine,
    water,
    gym,
    quran,
    doctor,
    errand,
  ];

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

  String key(String id) => occurrenceKey(ItemRef.item(id), d, 0);
  LogEvent pick(String id, [int minute = 0]) =>
      ev(t(14, 6, minute), ItemRef.item(id), EventKind.taskPicked);
  LogEvent took(String id, tz.TZDateTime at) =>
      ev(at, ItemRef.item(id), EventKind.taken, key: key(id));
  LogEvent prayed(PrayerId p, tz.TZDateTime at) => ev(
    at,
    ItemRef.prayer(p),
    EventKind.done,
    key: occurrenceKey(ItemRef.prayer(p), clock.mizanDayOf(at), 0),
  );

  NowQueue queue(
    tz.TZDateTime at, {
    List<Item>? items,
    List<LogEvent> events = const [],
    SeasonPack seasons = const SeasonPack([]),
    PrayerSettings? settings,
    CivilDate? day,
  }) => buildNowQueue(
    at,
    DayContext(
      clock: settings == null ? clock : DayClock(clock.loc, settings),
      mizanDay: day ?? clock.mizanDayOf(at),
      items: {
        for (final i in items ?? fixture)
          i.id: ItemHistory(i.id, [ItemRevision(i.startDate, i)]),
      },
      events: EffectiveEvents(events),
      seasons: seasons,
    ),
  );
  List<String> refs(NowQueue q) => [for (final c in q.cards) c.ref.key];

  NowCard prayerCard(
    PrayerId p,
    PrayerId next, {
    CivilDate day = d,
    bool isJumuah = false,
  }) => NowCard(
    level: Ladder.prayer,
    ref: ItemRef.prayer(p),
    occurrenceKey: occurrenceKey(ItemRef.prayer(p), day, 0),
    start: clock.prayerDay(day).start[p],
    deadline: clock.prayerDay(day).start[next],
    isJumuah: isJumuah,
  );
  NowCard doctorCard() => NowCard(
    level: Ladder.timedTask,
    ref: const ItemRef.item('doctor'),
    occurrenceKey: key('doctor'),
    start: t(14, 15),
    deadline: t(14, 16).add(kFixedGrace),
    dueAt: t(14, 16),
  );
  TodayEntry entry(
    String id, {
    double logged = 0,
    double? target,
    bool done = false,
  }) => TodayEntry(
    ref: ItemRef.item(id),
    occurrenceKey: key(id),
    logged: logged,
    target: target,
    done: done,
  );

  test('12:00 in the Dhuhr break: Dhuhr only, banner paused for Dhuhr', () {
    final q = queue(
      t(14, 12),
      events: [pick('errand'), took('metformin', t(14, 8, 10))],
    );
    expect(q.cards, [prayerCard(PrayerId.dhuhr, PrayerId.asr)]);
    expect(
      q.banner,
      AxiomBanner(
        'work',
        until: t(14, 16),
        pausedFor: PrayerId.dhuhr,
        // The break's own end: what "On a break until" reads while excused.
        breakUntil: pd().start[PrayerId.dhuhr]!.add(kPrayerBreak),
      ),
    );
    expect('${q.banner}', contains('break until'));
  });

  test('08:05: metformin only; vitamin D ends inside work, listed', () {
    final events = [
      pick('errand'),
      ev(
        t(13, 9),
        const ItemRef.item('water'),
        EventKind.amountAdded,
        amount: 2,
      ),
      ev(t(14, 7, 30), const ItemRef.item('creatine'), EventKind.done),
      ev(
        t(14, 7, 40),
        const ItemRef.item('water'),
        EventKind.amountAdded,
        amount: 1,
      ),
      ev(
        t(14, 7, 50),
        const ItemRef.item('water'),
        EventKind.partial,
        amount: .25,
      ),
    ];
    final q = queue(t(14, 8, 5), events: events);
    expect(q.cards, [
      NowCard(
        level: Ladder.criticalIntake,
        ref: const ItemRef.item('metformin'),
        occurrenceKey: key('metformin'),
        start: t(14, 8),
        deadline: pd().nextFajr,
        dueAt: t(14, 8),
      ),
    ]);
    expect(q.banner, AxiomBanner('work', until: t(14, 16)));
    expect(
      q.todaysList,
      TodaysList(
        intake: [
          entry('creatine', logged: 1, done: true),
          // Its window lies wholly inside work: Today's list (REVIEW 19).
          entry('vitamin_d'),
          entry('water', logged: 1.25, target: 3),
        ],
        tasks: [entry('errand')],
      ),
    );
    expect(q.todaysList.openCount, 3);

    final allowed = [
      for (final i in fixture)
        i.id == 'vitamin_d' ? i.copyWith(allowedDuring: {'work'}) : i,
    ];
    expect(refs(queue(t(14, 8, 5), items: allowed, events: events)), [
      'item:metformin',
      'item:vitamin_d',
    ]);
  });

  test('a counted day stops prompting: a timed intake whose amounts reach '
      'its target leaves the queue; a critical one waits for its answer '
      '(R18)', () {
    final shake = item('shake', ItemKind.intake, const [
      FixedTiming(ClockRef(18, 0)),
    ]).copyWith(amountType: AmountType.measure, unit: 'ml', target: 500);
    final dose = shake.copyWith(id: 'dose', name: 'dose', critical: true);
    LogEvent part(String id, int minute) => ev(
      t(14, 18, minute),
      ItemRef.item(id),
      EventKind.partial,
      key: key(id),
      amount: 250,
    );
    // Maghrib is open at 18:05 too: the items only.
    List<String> at(List<LogEvent> events) => [
      for (final r in refs(
        queue(t(14, 18, 5), items: [shake, dose], events: events),
      ))
        if (r.startsWith('item:')) r,
    ];

    expect(at(const []), ['item:dose', 'item:shake']);
    expect(at([part('shake', 1), part('dose', 1)]), [
      'item:dose',
      'item:shake',
    ]);
    // 250 + 250 of 500 ml: the shake is counted; the dose still asks.
    expect(
      at([
        part('shake', 1),
        part('shake', 2),
        part('dose', 1),
        part('dose', 2),
      ]),
      ['item:dose'],
    );
  });

  test('an anytime critical dose answered Skipped or Not sure is settled, '
      'not done: it is no longer open (R12)', () {
    final iron = item('iron', ItemKind.intake, const [
      AnytimeTiming(AnytimePeriod.day),
    ]).copyWith(critical: true);
    TodaysList list(List<LogEvent> events) =>
        queue(t(14, 8, 5), items: [iron, creatine], events: events).todaysList;

    expect(list(const []).openCount, 2);
    expect(list(const []).intake.first.answer, isNull);
    for (final kind in [EventKind.doseSkipped, EventKind.notSure]) {
      final l = list([
        ev(t(14, 7), const ItemRef.item('iron'), kind, key: key('iron')),
      ]);
      final e = l.intake.firstWhere((e) => e.ref.id == 'iron');
      expect((e.done, e.answer), (false, kind), reason: '$kind');
      expect(l.openCount, 1, reason: '$kind');
    }
    // Taken is done, as before (R64).
    final taken = list([took('iron', t(14, 7))]);
    expect(taken.intake.firstWhere((e) => e.ref.id == 'iron').done, isTrue);
    expect(taken.openCount, 1);
  });

  test('15:30, Asr logged: the doctor shows during work, Quran waits', () {
    final q = queue(
      t(14, 15, 30),
      events: [
        pick('errand'),
        took('metformin', t(14, 8, 10)),
        prayed(PrayerId.asr, t(14, 14, 50)),
      ],
    );
    expect(q.cards, [doctorCard()]);
    expect(q.banner, AxiomBanner('work', until: t(14, 16)));
  });

  test('16:05: doctor, then Quran (Maghrib), then gym (end of day)', () {
    final asr = prayed(PrayerId.asr, t(14, 14, 50));
    final q = queue(
      t(14, 16, 5),
      events: [pick('errand'), took('metformin', t(14, 8, 10)), asr],
    );
    expect(q.cards, [
      doctorCard(),
      NowCard(
        level: Ladder.timedHabit,
        ref: const ItemRef.item('quran'),
        occurrenceKey: key('quran'),
        start: pd().start[PrayerId.asr],
        deadline: pd().start[PrayerId.maghrib],
      ),
      NowCard(
        level: Ladder.timedHabit,
        ref: const ItemRef.item('gym'),
        occurrenceKey: key('gym'),
        start: t(14, 16),
        deadline: pd().nextFajr,
      ),
    ]);
    expect(q.banner, isNull);
    // Unanswered critical intake stays all day, even past its window.
    final iron = item('iron', ItemKind.intake, const [
      WindowTiming(ClockRef(8, 0), ClockRef(9, 0)),
    ]).copyWith(critical: true);
    expect(
      refs(queue(t(14, 16, 5), items: [...fixture, iron], events: [asr])),
      ['item:iron', 'item:metformin', 'item:doctor', 'item:quran', 'item:gym'],
    );
  });

  test('no items: Dhuhr until logged, then the end card', () {
    final open = queue(t(14, 13), items: []);
    expect(open.cards, [prayerCard(PrayerId.dhuhr, PrayerId.asr)]);
    expect(open.showEndCard, isFalse);

    final q = queue(
      t(14, 13),
      items: [],
      events: [prayed(PrayerId.dhuhr, t(14, 12))],
    );
    expect(q.cards, isEmpty);
    expect(q.showEndCard, isTrue);
    expect(q.todaysList, const TodaysList());
    expect(q.banner, isNull);
    expect(q.nextPrayer, PrayerId.asr);
    expect(q.nextPrayerAt, pd().start[PrayerId.asr]);

    final night = queue(
      t(14, 23),
      items: [],
      events: [prayed(PrayerId.isha, t(14, 19))],
    );
    expect(night.cards, isEmpty);
    expect(night.nextPrayer, PrayerId.fajr);
    expect(night.nextPrayerAt, pd().nextFajr);
  });

  test('Isha past midnight stays, neutral, until Fajr (D1)', () {
    final isha = NowCard(
      level: Ladder.prayer,
      ref: ItemRef.prayer(PrayerId.isha),
      occurrenceKey: occurrenceKey(ItemRef.prayer(PrayerId.isha), d, 0),
      start: pd().start[PrayerId.isha],
      deadline: pd().midnight,
    );
    expect(queue(t(14, 22), items: []).cards, [isha]);
    // After midnight it is still owed: same card, its deadline passed.
    expect(queue(t(15, 0, 30), items: []).cards, [isha]);
    expect(queue(t(15, 4, 30), items: []).cards, [isha]);
    // Logged after midnight, it is gone like any logged prayer.
    final late = ev(
      t(15, 0, 30),
      ItemRef.prayer(PrayerId.isha),
      EventKind.madeUp,
      key: isha.occurrenceKey,
    );
    expect(queue(t(15, 0, 40), items: [], events: [late]).cards, isEmpty);
    // Regression guard (passed before D1 too): Fajr ends at sunrise.
    expect(
      queue(pd().sunrise.add(const Duration(minutes: 1)), items: []).cards,
      isEmpty,
    );
  });

  test('Asr past twice the shadow stays, neutral, until Maghrib (D9)', () {
    final asr = NowCard(
      level: Ladder.prayer,
      ref: ItemRef.prayer(PrayerId.asr),
      occurrenceKey: occurrenceKey(ItemRef.prayer(PrayerId.asr), d, 0),
      start: pd().start[PrayerId.asr],
      deadline: pd().asrChosenEnd,
    );
    expect(queue(t(14, 15), items: []).cards, [asr]);
    expect(queue(t(14, 16, 30), items: []).cards, [asr]);
    expect(queue(t(14, 17, 10), items: []).cards.single.ref.id, 'maghrib');
  });

  test('excused at 16:05: no Asr; Quran hidden only by quranInExcused', () {
    final walk = item('walk', ItemKind.habit, const [
      AfterEventTiming(PrayerStartAnchor(PrayerId.asr)),
    ]);
    final events = [
      ev(
        t(14, 6),
        const ItemRef.none(),
        EventKind.stateStarted,
        payload: {'type': 'excused'},
      ),
      took('metformin', t(14, 8, 10)),
    ];
    List<String> at(bool quranInExcused) => refs(
      queue(
        t(14, 16, 5),
        items: [...fixture, walk],
        events: events,
        settings: clock.settings.copyWith(quranInExcused: quranInExcused),
      ),
    );
    expect(at(false), ['item:doctor', 'item:quran', 'item:walk', 'item:gym']);
    expect(at(true), ['item:doctor', 'item:walk', 'item:gym']);
  });

  test('excused: the next prayer is never named, its time still given '
      '(red line 10)', () {
    final excused = ev(
      t(14, 6),
      const ItemRef.none(),
      EventKind.stateStarted,
      payload: {'type': 'excused'},
    );
    final day = queue(t(14, 13), items: [], events: [excused]);
    expect(day.nextPrayer, isNull);
    expect(day.nextPrayerAt, pd().start[PrayerId.asr]);
    final night = queue(t(14, 23), items: [], events: [excused]);
    expect(night.nextPrayer, isNull);
    expect(night.nextPrayerAt, pd().nextFajr);
  });

  test('a fourth pick is capped; a task due today joins on top', () {
    Item task(String id, {CivilDate? deadline}) => item(
      id,
      ItemKind.task,
      const [AnytimeTiming(AnytimePeriod.day)],
      repeat: const OnceRepeat(from),
    ).copyWith(deadline: deadline);
    final items = [
      ...fixture,
      task('bank'),
      task('tailor'),
      task('keys'),
      task('passport', deadline: d),
      task('visa', deadline: d.addDays(1)),
      task('lease', deadline: d.addDays(-2)),
    ];
    final picks = [
      pick('errand', 0),
      pick('bank', 1),
      pick('tailor', 2),
      pick('keys', 3),
    ];
    final leaseDone = ev(t(13, 9), const ItemRef.item('lease'), EventKind.done);
    List<String> tasks(List<LogEvent> events) => [
      for (final e in queue(
        t(14, 8, 5),
        items: items,
        events: events,
      ).todaysList.tasks)
        e.ref.id,
    ];
    expect(tasks([...picks, leaseDone]), [
      'errand',
      'bank',
      'tailor',
      'passport',
    ]);
    final unpick = ev(
      t(14, 7),
      const ItemRef.item('bank'),
      EventKind.taskUnpicked,
    );
    expect(tasks([...picks, leaseDone, unpick]), [
      'errand',
      'tailor',
      'keys',
      'passport',
    ]);
    // Overdue and still open: it stays, never "overdue".
    expect(tasks(picks), ['errand', 'bank', 'tailor', 'lease', 'passport']);
    // Picked and due today: listed once.
    expect(tasks([pick('passport'), leaseDone]), ['passport']);
  });

  test('a recurring untimed task with a deadline: a Done closes only that '
      'occurrence; it joins again on its next due day', () {
    final rent = item(
      'rent',
      ItemKind.task,
      const [AnytimeTiming(AnytimePeriod.day)],
      repeat: const WeekdaysRepeat({DateTime.monday}),
    ).copyWith(deadline: from);
    List<String> tasks(tz.TZDateTime at, List<LogEvent> events) => [
      for (final e in queue(at, items: [rent], events: events).todaysList.tasks)
        e.ref.id,
    ];
    LogEvent done(int day) =>
        ev(t(day, 9), const ItemRef.item('rent'), EventKind.done);
    // Done last Monday: open again this Monday.
    expect(tasks(t(14, 10), [done(7)]), ['rent']);
    // Closed until then.
    expect(tasks(t(9, 10), [done(7)]), isEmpty);
    // Missed this Monday: still listed on the days after it.
    expect(tasks(t(16, 10), [done(7)]), ['rent']);
    // Done this Monday: closed on Tuesday.
    expect(tasks(t(15, 10), [done(7), done(14)]), isEmpty);
  });

  test('a break is named only with its end: "On a break until" always has '
      'a time while Excused (R15)', () {
    final excused = ev(
      t(14, 6),
      const ItemRef.none(),
      EventKind.stateStarted,
      payload: {'type': 'excused'},
    );
    var breaks = 0;
    for (var m = 7 * 60; m < 16 * 60; m += 5) {
      final b = queue(t(14, m ~/ 60, m % 60), events: [excused]).banner;
      expect(b, isNotNull, reason: '$m');
      expect(b!.breakUntil == null, b.pausedFor == null, reason: '$m: $b');
      if (b.pausedFor != null) breaks++;
    }
    expect(breaks, greaterThan(0));
  });

  test('snoozed metformin hides for 15 minutes, then returns', () {
    final snooze = ev(
      t(14, 8, 5),
      const ItemRef.item('metformin'),
      EventKind.snoozed,
      key: key('metformin'),
    );
    expect(refs(queue(t(14, 8, 19), events: [snooze])), isEmpty);
    expect(refs(queue(t(14, 8, 20), events: [snooze])), ['item:metformin']);
  });

  test('a full day: the season card replaces the latest-deadline habit', () {
    const pack = SeasonPack([
      SeasonCardDef(
        id: 'monday',
        layer: SeasonLayer.weekly,
        trigger: WeekdayTrigger(DateTime.monday),
      ),
    ]);
    List<Item> habits(int count) => [
      for (var i = 1; i <= count; i++)
        item('h$i', ItemKind.habit, [
          WindowTiming(const ClockRef(12, 0), ClockRef(13 + i, 0)),
        ]),
    ];
    final dhuhr = prayed(PrayerId.dhuhr, t(14, 12));
    final seasonKey = occurrenceKey(const ItemRef.season('monday'), d, 0);

    final q = queue(
      t(14, 13),
      items: habits(5),
      events: [dhuhr],
      seasons: pack,
    );
    expect(refs(q), [
      'item:h1',
      'item:h2',
      'item:h3',
      'item:h4',
      'season:monday',
    ]);
    expect(
      q.cards.last,
      NowCard(
        level: Ladder.season,
        ref: const ItemRef.season('monday'),
        occurrenceKey: seasonKey,
        start: pd().start[PrayerId.fajr],
        deadline: pd().nextFajr,
      ),
    );
    expect(q.todaysList.habits, [entry('h5')]);

    final four = queue(
      t(14, 13),
      items: habits(4),
      events: [dhuhr],
      seasons: pack,
    );
    expect(refs(four), [
      'item:h1',
      'item:h2',
      'item:h3',
      'item:h4',
      'season:monday',
    ]);
    expect(four.todaysList.habits, isEmpty);

    final done = queue(
      t(14, 13),
      items: habits(5),
      events: [
        dhuhr,
        ev(
          t(14, 12, 30),
          const ItemRef.season('monday'),
          EventKind.done,
          key: seasonKey,
        ),
      ],
      seasons: pack,
    );
    expect(refs(done), ['item:h1', 'item:h2', 'item:h3', 'item:h4', 'item:h5']);
  });

  test('season cards tie on deadline, then go by key', () {
    const pack = SeasonPack([
      SeasonCardDef(
        id: 'z_day',
        layer: SeasonLayer.weekly,
        trigger: WeekdayTrigger(DateTime.monday),
      ),
      SeasonCardDef(
        id: 'a_night',
        layer: SeasonLayer.weekly,
        trigger: WeekdayTrigger(DateTime.tuesday),
        night: true,
      ),
    ]);
    final q = queue(
      t(14, 20),
      items: [],
      events: [prayed(PrayerId.isha, t(14, 19))],
      seasons: pack,
    );
    expect(refs(q), ['season:a_night', 'season:z_day']);
  });

  test('a graduated habit is passive: on Today\'s list, no card', () {
    final q = queue(
      t(14, 16, 5),
      items: [
        for (final i in fixture)
          i.id == 'gym' ? i.copyWith(mode: ItemMode.graduated) : i,
      ],
      events: [
        took('metformin', t(14, 8, 10)),
        prayed(PrayerId.asr, t(14, 14, 50)),
      ],
    );
    expect(refs(q), ['item:doctor', 'item:quran']);
    expect(q.todaysList.habits, [entry('gym')]);
  });

  test('welcome back after a two-day gap, not on first launch', () {
    LogEvent on(int day) =>
        ev(t(day, 9), const ItemRef.item('creatine'), EventKind.done);
    expect(queue(t(14, 9), events: [on(11)]).welcomeBack, isTrue);
    expect(queue(t(14, 9)).welcomeBack, isFalse);
    expect(queue(t(14, 9), events: [on(13)]).welcomeBack, isFalse);
  });

  test('Friday Dhuhr is Jumuah unless kept as Dhuhr', () {
    const fri = CivilDate(2026, 12, 18);
    NowCard dhuhr(PrayerSettings s) =>
        queue(t(18, 12, 30), items: [], settings: s).cards.single;
    expect(
      dhuhr(clock.settings),
      prayerCard(PrayerId.dhuhr, PrayerId.asr, day: fri, isJumuah: true),
    );
    expect(
      dhuhr(clock.settings.copyWith(jumuahAsDhuhr: true)).isJumuah,
      isFalse,
    );
    expect(
      dhuhr(clock.settings.copyWith(logPrayers: false)).acknowledgeOnly,
      isTrue,
    );
  });

  LogEvent travelFrom(
    tz.TZDateTime at, {
    String? mode,
    tz.TZDateTime? plannedEnd,
  }) => ev(
    at,
    const ItemRef.none(),
    EventKind.stateStarted,
    payload: {
      'type': 'travelling',
      'travelMode': ?mode,
      'plannedEndUtc': ?plannedEnd?.toUtc().toIso8601String(),
    },
  );

  test('on the road, Friday Dhuhr stays Dhuhr, combined (D2)', () {
    final q = queue(t(18, 12, 30), items: [], events: [travelFrom(t(18, 6))]);
    expect(refs(q), ['prayer:dhuhr', 'prayer:asr']);
    expect(q.cards.first.isJumuah, isFalse);
  });

  test('staying in a city: Jumu\'ah, and Asr keeps its own window (D2)', () {
    final staying = [travelFrom(t(18, 6), mode: 'staying')];
    final q = queue(t(18, 12, 30), items: [], events: staying);
    expect(refs(q), ['prayer:dhuhr']);
    expect(q.cards.single.isJumuah, isTrue);
    expect(q.cards.single.shortened, isFalse); // Jumu'ah is not qasr
    expect(
      queue(
        t(18, 12, 30),
        items: [],
        events: staying,
        settings: clock.settings.copyWith(jumuahAsDhuhr: true),
      ).cards.single.isJumuah,
      isFalse,
    );
    // Not combined on other days either.
    final mon = [travelFrom(t(14, 6), mode: 'staying')];
    expect(refs(queue(t(14, 13), items: [], events: mon)), ['prayer:dhuhr']);
    expect(refs(queue(t(14, 20), items: [], events: mon)), ['prayer:isha']);
  });

  test('Dhuhr, Asr and Isha are shortened while travelling (D3)', () {
    // Every prayer's card over the day: shortened or not.
    Map<String, bool> shortened(
      List<LogEvent> events, [
      PrayerSettings? settings,
    ]) => {
      for (final h in [6, 13, 15, 18, 20])
        for (final c in queue(
          t(14, h),
          items: [],
          events: events,
          settings: settings,
        ).cards)
          c.ref.id: c.shortened,
    };
    const qasr = {
      'fajr': false,
      'dhuhr': true,
      'asr': true,
      'maghrib': false,
      'isha': true,
    };
    expect(shortened([travelFrom(t(14, 4))]), qasr);
    expect(shortened([travelFrom(t(14, 4), mode: 'staying')]), qasr);
    expect(shortened(const []).values, everyElement(isFalse));
    // Staying more than four days: resident under Ibn Baz's rule.
    final long = [travelFrom(t(14, 4), mode: 'staying', plannedEnd: t(24, 4))];
    expect(shortened(long).values, everyElement(isFalse));
    expect(
      shortened(
        long,
        clock.settings.copyWith(travelStayRule: TravelStayRule.noLimit),
      ),
      qasr,
    );
  });

  test('combined prayers while travelling come in order (R63)', () {
    final events = [travelFrom(t(14, 6))];
    expect(refs(queue(t(14, 13), items: [], events: events)), [
      'prayer:dhuhr',
      'prayer:asr',
    ]);
    expect(refs(queue(t(14, 20), items: [], events: events)), [
      'prayer:maghrib',
      'prayer:isha',
    ]);
  });

  test('a taken critical intake is done on Today\'s list (R64)', () {
    final pills = item('pills', ItemKind.intake, const [
      AnytimeTiming(AnytimePeriod.day),
    ]).copyWith(critical: true);
    final q = queue(
      t(14, 9),
      items: [pills],
      events: [took('pills', t(14, 8, 30))],
    );
    expect(q.todaysList.intake, [entry('pills', logged: 1, done: true)]);
  });

  test('a habit credited by a bare done is done on Today\'s list (R83)', () {
    final wird = item('wird', ItemKind.habit, const [
      AnytimeTiming(AnytimePeriod.day),
    ]).copyWith(amountType: AmountType.count, unit: 'pages', target: 10);
    final q = queue(
      t(14, 10),
      items: [wird],
      events: [ev(t(14, 9), const ItemRef.item('wird'), EventKind.done)],
    );
    expect(q.todaysList.habits, [
      entry('wird', logged: 1, target: 10, done: true),
    ]);
    expect(q.todaysList.openCount, 0);
  });

  test('the context must be for the Mizan day of now', () {
    // 04:00 on the 14th is still the 13th's Mizan day.
    expect(() => queue(t(14, 4), day: d), throwsA(isA<AssertionError>()));
  });

  test('a prayer break is still work: other cards wait or drop (R56)', () {
    final walk = item('walk', ItemKind.habit, const [
      WindowTiming(ClockRef(11, 30), ClockRef(13, 0)),
    ]);
    final metforminTaken = took('metformin', t(14, 8, 10));
    final asr = prayed(PrayerId.asr, t(14, 14, 50));
    final q = queue(
      t(14, 12),
      items: [...fixture, walk],
      events: [metforminTaken],
    );
    expect(refs(q), ['prayer:dhuhr']);
    expect(q.banner?.pausedFor, PrayerId.dhuhr);
    // Its window closed inside work: dropped, not shown after work either.
    expect(
      refs(
        queue(
          t(14, 16, 5),
          items: [...fixture, walk],
          events: [metforminTaken, asr],
        ),
      ),
      ['item:doctor', 'item:quran', 'item:gym'],
    );
    // In the Asr break, Quran (open until Maghrib) waits for 16:00.
    expect(refs(queue(t(14, 14, 55), events: [metforminTaken, asr])), isEmpty);
  });

  test('a missed appointment does not come back the next day (R57)', () {
    final yesterday = doctor.copyWith(
      repeat: const OnceRepeat(CivilDate(2026, 12, 13)),
    );
    final q = queue(
      t(14, 16, 5),
      items: [for (final i in fixture) i.id == 'doctor' ? yesterday : i],
      events: [
        took('metformin', t(14, 8, 10)),
        prayed(PrayerId.asr, t(14, 14, 50)),
      ],
    );
    expect(refs(q), ['item:quran', 'item:gym']);
  });
}
