import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  late DayClock clock;
  setUpAll(() {
    initEngineTimeZones();
    clock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
  });

  const d = CivilDate(2026, 12, 14);

  LogEvent ev(
    String id,
    EventKind k,
    DateTime at,
    Map<String, Object?> payload,
  ) => clock.stamp(
    id: id,
    at: tz.TZDateTime.from(at, tz.UTC),
    ref: const ItemRef.none(),
    kind: k,
    payload: payload,
  );

  DateTime noon(int day) => DateTime.utc(2026, 12, day, 9);

  List<StatePeriod> periods(List<LogEvent> es) =>
      statePeriodsFrom(EffectiveEvents(es));

  StatePeriod p(
    StateType t, {
    Set<String> added = const {},
    Set<String> removed = const {},
    DateTime? end,
  }) => StatePeriod(
    type: t,
    startUtc: noon(13),
    endUtc: end,
    addedItemIds: added,
    removedItemIds: removed,
  );

  Item item(
    String id,
    ItemKind kind, {
    Set<String> tags = const {},
    HabitClass? hc,
  }) => Item(
    id: id,
    kind: kind,
    name: id,
    timings: const [],
    repeat: const DailyRepeat(),
    startDate: const CivilDate(2026, 1, 1),
    tags: tags,
    habitClass: kind == ItemKind.habit ? (hc ?? HabitClass.life) : null,
  );

  final qiyam = item(
    'qiyam',
    ItemKind.habit,
    tags: {kTagPrayer},
    hc: HabitClass.worshipVoluntary,
  );
  final monday = item(
    'mon',
    ItemKind.habit,
    tags: {kTagFast},
    hc: HabitClass.worshipVoluntary,
  );
  final gym = item('gym', ItemKind.habit);
  final quran = item(
    'quran',
    ItemKind.habit,
    tags: {kTagQuran},
    hc: HabitClass.worshipVoluntary,
  );

  Coverage cov(Item i, List<StatePeriod> ps, {bool q = false}) =>
      coverageForItem(i, d, ps, clock, quranInExcused: q);

  group('statePeriodsFrom', () {
    test('start/end pairing', () {
      final ps = periods([
        ev('a', EventKind.stateStarted, noon(13), {'type': 'sick'}),
        ev('b', EventKind.stateEnded, noon(15), {'type': 'sick'}),
        ev('c', EventKind.stateEnded, noon(16), {'type': 'excused'}),
      ]);
      expect(ps, hasLength(1));
      expect(ps.single.type, StateType.sick);
      expect(ps.single.startUtc, noon(13));
      expect(ps.single.endUtc, noon(15));
    });

    test('planned end earlier than close wins; open stays open', () {
      final ps = periods([
        ev('a', EventKind.stateStarted, noon(13), {
          'type': 'travelling',
          'plannedEndUtc': noon(14).toIso8601String(),
        }),
        ev('b', EventKind.stateEnded, noon(20), {'type': 'travelling'}),
        ev('c', EventKind.stateStarted, noon(13), {'type': 'excused'}),
      ]);
      expect(
        ps.firstWhere((x) => x.type == StateType.travelling).endUtc,
        noon(14),
      );
      expect(ps.firstWhere((x) => x.type == StateType.excused).endUtc, isNull);
    });

    test('undoing a start removes the period', () {
      final ps = periods([
        ev('a', EventKind.stateStarted, noon(13), {'type': 'sick'}),
        ev('u', EventKind.undo, noon(13).add(const Duration(minutes: 1)), {
          'eventId': 'a',
        }),
      ]);
      expect(ps, isEmpty);
    });

    test('travel mode: road unless staying; old periods read as road (D2)', () {
      final ps = periods([
        ev('a', EventKind.stateStarted, noon(1), {'type': 'travelling'}),
        ev('b', EventKind.stateEnded, noon(2), {'type': 'travelling'}),
        ev('c', EventKind.stateStarted, noon(3), {
          'type': 'travelling',
          'travelMode': 'staying',
        }),
        ev('d', EventKind.stateEnded, noon(4), {'type': 'travelling'}),
        ev('e', EventKind.stateStarted, noon(5), {
          'type': 'travelling',
          'travelMode': 'bogus',
        }),
      ]);
      expect(
        [for (final x in ps) x.travelMode],
        [TravelMode.road, TravelMode.staying, TravelMode.road],
      );
    });

    test('the mode changes by ending the period and starting another', () {
      final ps = periods([
        ev('a', EventKind.stateStarted, noon(13), {'type': 'travelling'}),
        ev('b', EventKind.stateEnded, noon(14), {'type': 'travelling'}),
        ev('c', EventKind.stateStarted, noon(14), {
          'type': 'travelling',
          'travelMode': 'staying',
        }),
      ]);
      final before = tz.TZDateTime.utc(2026, 12, 13, 12);
      final after = tz.TZDateTime.utc(2026, 12, 14, 12);
      expect(onTheRoad(before, ps), isTrue);
      expect(onTheRoad(after, ps), isFalse);
      expect(isTravelling(after, ps), isTrue);
    });

    test('an end and a start at the same instant close the old period, '
        'whatever their IDs sort to', () {
      // The start's ID sorts before the end's, so the log replays the start
      // first; the end must still close the Road period, not the new one.
      final ps = periods([
        ev('a', EventKind.stateStarted, noon(13), {'type': 'travelling'}),
        ev('m', EventKind.stateStarted, noon(14), {
          'type': 'travelling',
          'travelMode': 'staying',
        }),
        ev('z', EventKind.stateEnded, noon(14), {'type': 'travelling'}),
      ]);
      expect(ps.first.travelMode, TravelMode.road);
      expect(ps.first.endUtc, noon(14));
      expect(ps.last.travelMode, TravelMode.staying);
      expect(ps.last.endUtc, isNull);
      expect(onTheRoad(tz.TZDateTime.utc(2026, 12, 15, 9), ps), isFalse);
    });

    test('the planned end survives an early close', () {
      final ps = periods([
        ev('a', EventKind.stateStarted, noon(13), {
          'type': 'travelling',
          'plannedEndUtc': noon(20).toIso8601String(),
        }),
        ev('b', EventKind.stateEnded, noon(15), {'type': 'travelling'}),
      ]);
      expect(ps.single.endUtc, noon(15));
      expect(ps.single.plannedEndUtc, noon(20));
    });

    test('added/removed parsed', () {
      final ps = periods([
        ev('a', EventKind.stateStarted, noon(13), {
          'type': 'sick',
          'added': ['x'],
          'removed': ['y'],
        }),
      ]);
      expect(ps.single.addedItemIds, {'x'});
      expect(ps.single.removedItemIds, {'y'});
    });
  });

  group('coverage', () {
    test('excused hides prayer/fast, not gym; quran follows setting', () {
      final ps = [p(StateType.excused)];
      expect(cov(qiyam, ps), Coverage.hidden);
      expect(cov(monday, ps), Coverage.hidden);
      expect(cov(gym, ps), Coverage.none);
      expect(cov(quran, ps), Coverage.none);
      expect(cov(quran, ps, q: true), Coverage.hidden);
    });

    test('sick makes habits optional', () {
      expect(cov(gym, [p(StateType.sick)]), Coverage.optional);
    });

    test('travelling makes fasts optional only', () {
      final ps = [p(StateType.travelling)];
      expect(cov(monday, ps), Coverage.optional);
      expect(cov(gym, ps), Coverage.none);
    });

    test('removedItemIds overrides; addedItemIds adds', () {
      expect(
        cov(gym, [
          p(StateType.sick, removed: {'gym'}),
        ]),
        Coverage.none,
      );
      expect(
        cov(gym, [
          p(StateType.excused, added: {'gym'}),
        ]),
        Coverage.hidden,
      );
      expect(
        cov(gym, [
          p(StateType.travelling, added: {'gym'}),
        ]),
        Coverage.optional,
      );
    });

    test('no overlap means none; ended mid-day still covers the day', () {
      final before = StatePeriod(
        type: StateType.excused,
        startUtc: noon(1),
        endUtc: noon(2),
      );
      expect(cov(qiyam, [before]), Coverage.none);
      final w = clock.mizanDayWindow(d);
      final mid = StatePeriod(
        type: StateType.excused,
        startUtc: noon(1),
        endUtc: w.start.toUtc().add(const Duration(hours: 1)),
      );
      expect(cov(qiyam, [mid]), Coverage.hidden);
    });

    test('max across periods', () {
      expect(
        cov(monday, [p(StateType.travelling), p(StateType.excused)]),
        Coverage.hidden,
      );
    });

    test('prayer and fast card', () {
      expect(
        coverageForPrayer(PrayerId.fajr, d, [p(StateType.excused)], clock),
        Coverage.hidden,
      );
      expect(
        coverageForPrayer(PrayerId.fajr, d, [p(StateType.sick)], clock),
        Coverage.none,
      );
      expect(
        coverageForFastCard(d, [p(StateType.sick)], clock),
        Coverage.optional,
      );
      expect(
        coverageForFastCard(d, [p(StateType.excused)], clock),
        Coverage.hidden,
      );
      expect(coverageForFastCard(d, const [], clock), Coverage.none);
    });
  });

  test('isTravelling half-open', () {
    final t = p(StateType.travelling, end: noon(14));
    expect(isTravelling(tz.TZDateTime.utc(2026, 12, 13, 9), [t]), isTrue);
    expect(isTravelling(tz.TZDateTime.utc(2026, 12, 13, 8), [t]), isFalse);
    expect(isTravelling(tz.TZDateTime.utc(2026, 12, 14, 9), [t]), isFalse);
  });

  group('a resident traveller (D3)', () {
    StatePeriod staying(int days) => StatePeriod(
      type: StateType.travelling,
      startUtc: noon(13),
      endUtc: noon(13 + days),
      plannedEndUtc: noon(13 + days),
      travelMode: TravelMode.staying,
    );
    DayClock noLimit() => DayClock(
      clock.loc,
      clock.settings.copyWith(travelStayRule: TravelStayRule.noLimit),
    );

    test('is Staying more than 4 days, under Ibn Baz\'s rule only', () {
      expect(isResident(staying(5), TravelStayRule.ibnBaz4Days), isTrue);
      expect(isResident(staying(4), TravelStayRule.ibnBaz4Days), isFalse);
      expect(isResident(staying(5), TravelStayRule.noLimit), isFalse);
      final road = StatePeriod(
        type: StateType.travelling,
        startUtc: noon(13),
        plannedEndUtc: noon(20),
      );
      expect(isResident(road, TravelStayRule.ibnBaz4Days), isFalse);
    });

    test('fasts as a resident does: fasting is not optional', () {
      expect(cov(monday, [staying(5)]), Coverage.none);
      expect(coverageForFastCard(d, [staying(5)], clock), Coverage.none);
      expect(cov(monday, [staying(4)]), Coverage.optional);
      expect(coverageForFastCard(d, [staying(4)], clock), Coverage.optional);
      expect(
        coverageForItem(
          monday,
          d,
          [staying(5)],
          noLimit(),
          quranInExcused: false,
        ),
        Coverage.optional,
      );
      expect(
        coverageForFastCard(d, [staying(5)], noLimit()),
        Coverage.optional,
      );
    });
  });

  group('a restart keeps the stay since arrival (R28)', () {
    const ms = Duration(milliseconds: 1);
    final arrival = noon(4); // a 10-day stay, planned to noon on the 14th
    LogEvent start(String id, DateTime at, [String? since]) =>
        ev(id, EventKind.stateStarted, at, {
          'type': 'travelling',
          'travelMode': 'staying',
          'plannedEndUtc': noon(14).toIso8601String(),
          'since': ?since,
        });
    LogEvent end(String id, DateTime at) =>
        ev(id, EventKind.stateEnded, at, {'type': 'travelling'});

    test('since is read and kept when the period ends; none is its own '
        'start', () {
      final edit = noon(6);
      final ps = periods([
        start('a', arrival),
        end('b', edit),
        start('c', edit.add(ms), arrival.toIso8601String()),
        end('d', noon(8)),
      ]);
      expect(ps.first.sinceUtc, isNull);
      expect(ps.last.sinceUtc, arrival);
      expect(ps.last.endUtc, noon(8));
    });

    for (final day in [2, 8]) {
      test('scope edited on day $day of 10: still resident under Ibn Baz, '
          'nothing shortened', () {
        final edit = arrival.add(Duration(days: day - 1));
        final ps = periods([
          start('a', arrival),
          end('b', edit),
          start('c', edit.add(ms), arrival.toIso8601String()),
        ]);
        expect(isResident(ps.last, TravelStayRule.ibnBaz4Days), isTrue);
        final after = tz.TZDateTime.from(
          edit.add(const Duration(hours: 1)),
          tz.UTC,
        );
        expect(shortensAt(after, ps, TravelStayRule.ibnBaz4Days), isFalse);
        // Without since, the stay would count from the edit.
        final bare = periods([
          start('a', arrival),
          end('b', edit),
          start('c', edit.add(ms)),
        ]);
        expect(
          isResident(bare.last, TravelStayRule.ibnBaz4Days),
          day == 2 ? isTrue : isFalse,
        );
      });
    }
  });

  test('activeState: the latest of a type in force, a restart counting '
      'from its end', () {
    const ms = Duration(milliseconds: 1);
    final ps = periods([
      ev('a', EventKind.stateStarted, noon(10), {'type': 'sick'}),
      ev('b', EventKind.stateEnded, noon(11), {'type': 'sick'}),
      ev('c', EventKind.stateStarted, noon(11).add(ms), {'type': 'sick'}),
      ev('d', EventKind.stateStarted, noon(10), {
        'type': 'travelling',
        'plannedEndUtc': noon(12).toIso8601String(),
      }),
    ]);
    expect(activeState(StateType.sick, noon(9), ps), isNull);
    expect(
      activeState(
        StateType.sick,
        noon(10).add(const Duration(hours: 1)),
        ps,
      )?.startUtc,
      noon(10),
    );
    expect(
      activeState(StateType.sick, noon(11), ps)?.startUtc,
      noon(11).add(ms),
    );
    expect(activeState(StateType.travelling, noon(11), ps)?.startUtc, noon(10));
    expect(activeState(StateType.travelling, noon(12), ps), isNull);
    expect(activeState(StateType.excused, noon(11), ps), isNull);
  });

  group('shortensAt (D3)', () {
    final at = tz.TZDateTime.utc(2026, 12, 14, 9);
    StatePeriod travel(TravelMode mode, {int? plannedDays}) => StatePeriod(
      type: StateType.travelling,
      startUtc: noon(13),
      endUtc: plannedDays == null ? null : noon(13 + plannedDays),
      plannedEndUtc: plannedDays == null ? null : noon(13 + plannedDays),
      travelMode: mode,
    );
    bool shortens(
      StatePeriod t, [
      TravelStayRule r = TravelStayRule.ibnBaz4Days,
    ]) => shortensAt(at, [t], r);

    test('on the road, always', () {
      expect(shortens(travel(TravelMode.road)), isTrue);
      expect(shortens(travel(TravelMode.road, plannedDays: 10)), isTrue);
    });

    test('staying: 4 days or less, or no set end, still shortens', () {
      expect(shortens(travel(TravelMode.staying)), isTrue);
      expect(shortens(travel(TravelMode.staying, plannedDays: 4)), isTrue);
    });

    test('staying more than 4 days is resident under Ibn Baz only', () {
      final long = travel(TravelMode.staying, plannedDays: 5);
      expect(shortens(long), isFalse);
      expect(shortens(long, TravelStayRule.noLimit), isTrue);
    });

    test('not travelling, or sick: no', () {
      expect(shortensAt(at, const [], TravelStayRule.noLimit), isFalse);
      expect(
        shortensAt(at, [p(StateType.sick)], TravelStayRule.noLimit),
        isFalse,
      );
    });
  });

  test('sickAxiomIds', () {
    Item ax(String id) => item(id, ItemKind.axiom);
    final hs = [
      ItemHistory('work', [
        ItemRevision(const CivilDate(2026, 1, 1), ax('work')),
      ]),
      ItemHistory('sleep', [
        ItemRevision(const CivilDate(2026, 1, 1), ax('sleep')),
      ]),
      ItemHistory('late', [
        ItemRevision(const CivilDate(2027, 1, 1), ax('late')),
      ]),
    ];
    expect(
      sickAxiomIds(d, hs, [
        p(StateType.sick, removed: {'sleep'}),
      ], clock),
      {'work'},
    );
    expect(sickAxiomIds(d, hs, [p(StateType.travelling)], clock), isEmpty);
  });
}
