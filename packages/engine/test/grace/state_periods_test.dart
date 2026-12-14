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
