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

  Item item(
    String id,
    List<Timing> timings, {
    ItemKind kind = ItemKind.habit,
    RepeatRule repeat = const DailyRepeat(),
    ItemMode mode = ItemMode.normal,
    bool critical = false,
    Duration? reminderLead,
  }) => Item(
    id: id,
    kind: kind,
    name: id,
    timings: timings,
    repeat: repeat,
    startDate: const CivilDate(2026, 12, 1),
    habitClass: kind == ItemKind.habit ? HabitClass.life : null,
    mode: mode,
    critical: critical,
    reminderLead: reminderLead,
  );

  List<Occurrence> expand(
    List<Item> items, {
    List<LogEvent> events = const [],
    CivilDate day = d,
  }) => expandOccurrences(
    day,
    items: [
      for (final i in items) ItemHistory(i.id, [ItemRevision(i.startDate, i)]),
    ],
    clock: clock,
    events: EffectiveEvents(events),
    weekStart: DateTime.saturday,
  );

  tz.TZDateTime t(int day, int hour, [int minute = 0]) =>
      tz.TZDateTime(rz, 2026, 12, day, hour, minute);

  AnchorOffsetRef prayer(PrayerId p) =>
      AnchorOffsetRef(PrayerStartAnchor(p), Duration.zero);

  test('Anytime yields an untimed occurrence with its period', () {
    const timing = AnytimeTiming(AnytimePeriod.week);
    expect(
      expand([
        item('q', const [timing]),
      ]).single,
      Occurrence(
        ref: const ItemRef.item('q'),
        key: occurrenceKey(const ItemRef.item('q'), d, 0),
        index: 0,
        timing: timing,
        anytime: AnytimePeriod.week,
      ),
    );
  });

  test('Fixed 01:00 lands after midnight on the same Mizan day', () {
    final o = expand([
      item('dose', const [FixedTiming(ClockRef(1, 0))], kind: ItemKind.intake),
    ]).single;
    expect(o.start, t(15, 1));
    expect(o.end, t(15, 3)); // kFixedGrace
    expect(clock.mizanDayOf(o.start!), d);
  });

  test('Fixed honours duration, reminderLead and critical', () {
    final occ = expand([
      item('a', const [
        FixedTiming(ClockRef(9, 0), duration: Duration(minutes: 45)),
      ]),
      item(
        'b',
        const [FixedTiming(ClockRef(9, 0))],
        kind: ItemKind.intake,
        critical: true,
        reminderLead: const Duration(minutes: 10),
      ),
    ]);
    expect(occ[0].start, t(14, 9));
    expect(occ[0].end, t(14, 9, 45));
    expect(occ[1].start, t(14, 8, 50));
    expect(occ[1].end, clock.mizanDayWindow(d).end);
  });

  test('Window "Asr -> Maghrib" equals Asr\'s whole time', () {
    final o = expand([
      item('w', [WindowTiming(prayer(PrayerId.asr), prayer(PrayerId.maghrib))]),
    ]).single;
    expect(
      TimeWindow(o.start!, o.end!),
      clock.prayerDay(d).fullWindow(PrayerId.asr),
    );
  });

  test('Window or Fixed with end <= start is dropped', () {
    expect(
      expand([
        item('w', const [WindowTiming(ClockRef(20, 0), ClockRef(19, 0))]),
      ]),
      isEmpty,
    );
  });

  test('AfterEvent "after Asr" without deadline ends at Maghrib', () {
    final pd = clock.prayerDay(d);
    final occ = expand([
      item('a', const [AfterEventTiming(PrayerStartAnchor(PrayerId.asr))]),
      item('b', const [
        AfterEventTiming(
          SunriseAnchor(),
          offset: Duration(minutes: 20),
          deadline: ClockRef(9, 0),
        ),
      ]),
    ]);
    expect(occ[0].start, pd.start[PrayerId.asr]);
    expect(occ[0].end, pd.start[PrayerId.maghrib]);
    expect(occ[1].start, pd.sunrise.add(const Duration(minutes: 20)));
    expect(occ[1].end, t(14, 9));
  });

  test('Window "Isha -> Fajr" ends at the next Fajr', () {
    final o = expand([
      item('witr', [
        WindowTiming(prayer(PrayerId.isha), prayer(PrayerId.fajr)),
      ]),
    ]).single;
    expect(o.start, clock.prayerDay(d).start[PrayerId.isha]);
    expect(o.end, clock.prayerDay(d.addDays(1)).start[PrayerId.fajr]);
  });

  test('a window whose anchors cross is absent that day (Bodø)', () {
    final bodo = DayClock(
      const GeoLocation(67.28, 14.40, 'Europe/Oslo'),
      PrayerSettings.defaults(
        method: CalcMethod.muslimWorldLeague,
      ).copyWith(highLat: HighLatRule.seventhOfTheNight),
    );
    // Duha: sunrise + 30 -> Dhuhr - 30. On 21 December the sun is up less
    // than an hour before Dhuhr, so the ends cross: no Duha that day, not a
    // window through the night to tomorrow's Dhuhr - 30.
    final duha = item('duha', const [
      WindowTiming(
        AnchorOffsetRef(SunriseAnchor(), Duration(minutes: 30)),
        AnchorOffsetRef(
          PrayerStartAnchor(PrayerId.dhuhr),
          Duration(minutes: -30),
        ),
      ),
    ]);
    final witr = item('witr', [
      WindowTiming(prayer(PrayerId.isha), prayer(PrayerId.fajr)),
    ]);
    final all = {
      for (final i in [duha, witr])
        i.id: ItemHistory(i.id, [ItemRevision(i.startDate, i)]),
    };
    List<Occurrence> on(CivilDate day) => expandOccurrences(
      day,
      items: all.values,
      clock: bodo,
      events: EffectiveEvents(const []),
      weekStart: DateTime.saturday,
    );
    bool due(String id, CivilDate day) => isDueOn(
      all[id]!,
      day,
      clock: bodo,
      events: EffectiveEvents(const []),
      all: all,
      weekStart: DateTime.saturday,
    );
    const winter = CivilDate(2026, 12, 21), autumn = CivilDate(2026, 12, 1);
    expect(on(winter).map((o) => o.ref.id), ['witr']);
    expect(due('duha', winter), isFalse);
    // Isha -> Fajr still runs into the next day.
    expect(
      on(winter).single.end,
      bodo.prayerDay(winter.addDays(1)).start[PrayerId.fajr],
    );
    final o = on(autumn).firstWhere((o) => o.ref.id == 'duha');
    expect(o.start!.isBefore(o.end!), isTrue);
    expect(
      o.end!.isBefore(bodo.prayerDay(autumn).start[PrayerId.dhuhr]!),
      true,
    );
    expect(due('duha', autumn), isTrue);
  });

  test('"Fajr - 30 min" (suhoor) wraps to the coming Fajr', () {
    const minus30 = Duration(minutes: -30);
    final nextFajr = clock.prayerDay(d.addDays(1)).start[PrayerId.fajr]!;
    final occ = expand([
      item('suhoor', const [
        FixedTiming(AnchorOffsetRef(PrayerStartAnchor(PrayerId.fajr), minus30)),
      ]),
      item('suhoor2', const [
        AfterEventTiming(PrayerStartAnchor(PrayerId.fajr), offset: minus30),
      ]),
    ]);
    expect(occ[0].start, nextFajr.add(minus30));
    expect(occ[0].end, nextFajr.add(minus30).add(kFixedGrace));
    expect(occ[1].start, nextFajr.add(minus30));
    expect(occ[1].end, nextFajr);
  });

  test(
    'AfterEvent "Maghrib + 90 min" past its window stays open to day end',
    () {
      const plus90 = Duration(minutes: 90);
      final o = expand([
        item('r', const [
          AfterEventTiming(PrayerStartAnchor(PrayerId.maghrib), offset: plus90),
        ]),
      ]).single;
      expect(o.start, clock.prayerDay(d).start[PrayerId.maghrib]!.add(plus90));
      expect(o.end, clock.mizanDayWindow(d).end);
    },
  );

  test('ItemDone anchor triggers only after the gym is done that day', () {
    final gym = item('gym', const [AnytimeTiming(AnytimePeriod.day)]);
    final shake = item('shake', const [
      AfterEventTiming(ItemDoneAnchor('gym'), offset: Duration(minutes: 30)),
    ]);
    LogEvent done(String id, tz.TZDateTime at) => clock.stamp(
      id: id,
      at: at,
      ref: const ItemRef.item('gym'),
      kind: EventKind.done,
    );
    final yesterday = done('e0', t(13, 18));
    expect(expand([gym, shake], events: [yesterday]).map((o) => o.ref.id), [
      'gym',
    ]);

    final occ = expand(
      [gym, shake],
      events: [yesterday, done('e1', t(14, 18)), done('e2', t(14, 20))],
    );
    final s = occ.singleWhere((o) => o.ref.id == 'shake');
    expect(s.start, t(14, 18, 30));
    expect(s.end, clock.mizanDayWindow(d).end);
    expect(s.triggered, isTrue);
    expect(occ.singleWhere((o) => o.ref.id == 'gym').triggered, isFalse);
  });

  test('ItemDone anchor: a dose taken counts as done (R9)', () {
    final dose = item(
      'dose',
      const [FixedTiming(ClockRef(8, 0))],
      kind: ItemKind.intake,
      critical: true,
    );
    final walk = item('walk', const [
      AfterEventTiming(ItemDoneAnchor('dose'), offset: Duration(minutes: 30)),
    ]);
    final taken = clock.stamp(
      id: 'e1',
      at: t(14, 8, 5),
      ref: const ItemRef.item('dose'),
      kind: EventKind.taken,
    );
    final w = expand([
      dose,
      walk,
    ], events: [taken]).singleWhere((o) => o.ref.id == 'walk');
    expect(w.start, t(14, 8, 35));
    expect(w.triggered, isTrue);
  });

  test('two timings produce indexes 0 and 1 with distinct keys', () {
    const ref = ItemRef.item('med');
    final occ = expand([
      item('med', const [
        FixedTiming(ClockRef(8, 0)),
        FixedTiming(ClockRef(20, 0)),
      ], kind: ItemKind.intake),
    ]);
    expect(occ.map((o) => o.index), [0, 1]);
    expect(occ.map((o) => o.key), [
      occurrenceKey(ref, d, 0),
      occurrenceKey(ref, d, 1),
    ]);
    expect(occ[0].key, isNot(occ[1].key));
  });

  test('timing indexes sort numerically (10 after 2)', () {
    final occ = expand([
      item('many', [
        for (var h = 8; h < 19; h++) FixedTiming(ClockRef(h, 0)),
      ], kind: ItemKind.intake),
    ]);
    expect(occ.map((o) => o.index), List.generate(11, (i) => i));
  });

  test('triggered occurrence past its deadline is dropped', () {
    final gym = item('gym', const [AnytimeTiming(AnytimePeriod.day)]);
    final shake = item('shake', const [
      AfterEventTiming(
        ItemDoneAnchor('gym'),
        offset: Duration(minutes: 30),
        deadline: ClockRef(22, 0),
      ),
    ]);
    final lateDone = clock.stamp(
      id: 'e1',
      at: t(14, 23),
      ref: const ItemRef.item('gym'),
      kind: EventKind.done,
    );
    expect(expand([gym, shake], events: [lateDone]).map((o) => o.ref.id), [
      'gym',
    ]);
  });

  test('paused item yields nothing', () {
    expect(
      expand([
        item('p', const [
          AnytimeTiming(AnytimePeriod.day),
        ], mode: ItemMode.paused),
      ]),
      isEmpty,
    );
  });

  final work = item(
    'work',
    const [WindowTiming(ClockRef(7, 0), ClockRef(16, 0))],
    kind: ItemKind.axiom,
    repeat: const WeekdaysRepeat({1, 2, 3, 4}),
  );
  final gymAfterWork = item('gym', const [
    AfterEventTiming(AxiomEndAnchor('work')),
  ]);

  test('axiom items are not expanded as cards', () {
    expect(expand([work]), isEmpty);
  });

  test(
    'gym after work (Work Mon-Thu 07:00-16:00) starts at 16:00 on 2026-12-14',
    () {
      expect(expand([work, gymAfterWork]).single.start, t(14, 16));
    },
  );

  test('a timing anchored to an axiom with no block today is not expanded', () {
    // Friday: Work has no block.
    expect(
      expand([work, gymAfterWork], day: const CivilDate(2026, 12, 18)),
      isEmpty,
    );
  });
}
