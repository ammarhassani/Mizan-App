import 'dart:convert';
import 'dart:io';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

Map<String, Object?> seedJson(String name) =>
    (jsonDecode(
              File('../../assets/content/paths/$name.json').readAsStringSync(),
            )
            as Map)
        .cast();

void main() {
  late tz.Location rz;
  late DayClock clock;
  late PathDef gymPath, quran;
  setUpAll(() {
    initEngineTimeZones();
    rz = tz.getLocation('Asia/Riyadh');
    clock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
    gymPath = PathDef.fromJson(seedJson('gym_visits'));
    quran = PathDef.fromJson(seedJson('quran_wird'));
  });

  Item item(
    String id, {
    CivilDate start = const CivilDate(2026, 11, 1),
    List<Timing> timings = const [AnytimeTiming(AnytimePeriod.day)],
  }) => Item(
    id: id,
    kind: ItemKind.habit,
    name: id,
    timings: timings,
    repeat: const DailyRepeat(),
    startDate: start,
    habitClass: HabitClass.life,
  );

  ItemHistory one(Item i) => ItemHistory(i.id, [ItemRevision(i.startDate, i)]);

  LogEvent log(
    String id,
    CivilDate d, {
    EventKind kind = EventKind.done,
    double? amount,
    int hour = 12,
    int minute = 0,
  }) => clock.stamp(
    id: '$id-${kind.name}-${d.toIso()}',
    at: tz.TZDateTime(rz, d.year, d.month, d.day, hour, minute),
    ref: ItemRef.item(id),
    kind: kind,
    amount: amount,
  );

  PathEnrollment enroll(
    PathDef def,
    String itemId,
    CivilDate start, {
    double floor = 1,
  }) => PathEnrollment(
    itemId: itemId,
    pathId: def.id,
    contentVersion: def.version,
    floor: floor,
    startedOn: start,
  );

  PathProgress progress(
    PathDef def,
    PathEnrollment e,
    ItemHistory h,
    List<LogEvent> evs,
    CivilDate today,
  ) => pathProgress(
    def,
    e,
    item: h,
    events: EffectiveEvents(evs),
    clock: clock,
    today: today,
  );

  PathProgress at(int rung, int step, double value, {bool complete = false}) =>
      PathProgress(
        rungIndex: rung,
        stepIndex: step,
        rungValue: value,
        completedRungs: complete ? rung + 1 : rung,
        complete: complete,
      );

  Consistency cons(int done) => Consistency(
    done: done,
    of: 28,
    currentRun: done,
    longestRun: done,
    reservesLeft: 2,
    totalCompletions: done,
  );

  final gym = one(item('gym'));

  group('onTimeUnits', () {
    const d1 = CivilDate(2026, 12, 1), d2 = CivilDate(2026, 12, 2);
    const today = CivilDate(2026, 12, 3);
    final afterWork = one(
      item(
        'gym',
        start: d1,
        timings: const [WindowTiming(ClockRef(16, 0), ClockRef(20, 0))],
      ),
    );
    late List<LogEvent> evs;
    setUpAll(() {
      evs = [
        log('gym', d1, hour: 16, minute: 30), // inside the after-work window
        // Back-filled for Dec 2 at 23:59 on Dec 3: credited, not on time.
        LogEvent(
          id: 'late',
          occurredAtUtc: tz.TZDateTime(rz, 2026, 12, 3, 23, 59).toUtc(),
          mizanDay: d2,
          hijri: clock.hijriDaytime(d2),
          tzName: 'Asia/Riyadh',
          ref: const ItemRef.item('gym'),
          kind: EventKind.done,
        ),
      ];
    });

    int onTime(ItemHistory h) => onTimeUnits(
      h,
      today,
      events: EffectiveEvents(evs),
      periods: const [],
      clock: clock,
      all: {h.id: h},
      weekStart: DateTime.saturday,
      quranInExcused: false,
    );

    test(
      'a done inside the after-work window counts; a back-fill does not',
      () {
        final c = consistencyFor(
          afterWork,
          today,
          events: EffectiveEvents(evs),
          periods: const [],
          clock: clock,
          all: {'gym': afterWork},
          weekStart: DateTime.saturday,
          quranInExcused: false,
        );
        expect(c.done, 2);
        expect(onTime(afterWork), 1);
      },
    );

    test('anytime habits: every credited unit counts', () {
      expect(onTime(one(item('gym', start: d1))), 2);
    });
  });

  group('pathProgress', () {
    test('head start credits real visits from the 28 days before', () {
      const enrolled = CivilDate(2026, 12, 31); // lookback starts Dec 3
      final e = enroll(gymPath, 'gym', enrolled);
      final evs = [
        for (final d in [1, 5, 10, 15]) log('gym', CivilDate(2026, 12, d)),
      ];
      expect(progress(gymPath, e, gym, evs, enrolled), at(0, 3, 3));
      // No history, no invented progress.
      expect(progress(gymPath, e, gym, const [], enrolled), at(0, 0, 0));
    });

    test('a frequency rung keeps its steps when a new month starts', () {
      final e = enroll(gymPath, 'gym', const CivilDate(2026, 12, 20));
      final evs = [
        log('gym', const CivilDate(2026, 12, 21)),
        log('gym', const CivilDate(2026, 12, 22)),
      ];
      expect(
        progress(gymPath, e, gym, evs, const CivilDate(2026, 12, 31)),
        at(0, 2, 2),
      );
      expect(
        progress(gymPath, e, gym, evs, const CivilDate(2027, 1, 3)),
        at(0, 2, 0),
      );
    });

    test('a frequency rung counts the whole current period (R38)', () {
      final e = enroll(gymPath, 'gym', const CivilDate(2026, 12, 1));
      final evs = [
        for (final d in [1, 4, 7, 10, 12, 14, 16, 18])
          log('gym', CivilDate(2026, 12, d)),
      ];
      PathProgress p(CivilDate today) => progress(gymPath, e, gym, evs, today);
      // Rung 0 (4/month) completes Dec 10; rung 1 (8/month) shows
      // December's 4 visits at once.
      expect(p(const CivilDate(2026, 12, 10)), at(1, 2, 4));
      expect(p(const CivilDate(2026, 12, 11)), at(1, 2, 4));
      expect(p(const CivilDate(2026, 12, 16)), at(1, 3, 7));
      // 4 more December visits complete rung 1; rung 2 (12/month) shows 8.
      expect(p(const CivilDate(2026, 12, 18)), at(2, 2, 8));
      // A new month resets the count, never the steps.
      expect(p(const CivilDate(2027, 1, 2)), at(2, 2, 0));
    });

    test('steps hold when a rung completes on a period\'s last day', () {
      final e = enroll(gymPath, 'gym', const CivilDate(2026, 12, 1));
      final evs = [
        for (final d in [28, 29, 30, 31]) log('gym', CivilDate(2026, 12, d)),
      ];
      PathProgress p(CivilDate today) => progress(gymPath, e, gym, evs, today);
      expect(p(const CivilDate(2026, 12, 31)), at(1, 2, 4));
      expect(p(const CivilDate(2027, 1, 1)), at(1, 2, 0));
    });

    test('a cumulative rung completes; the excess carries over (R46)', () {
      final wird = one(item('wird'));
      final e = enroll(quran, 'wird', const CivilDate(2026, 12, 1), floor: 10);
      final evs = [
        log('wird', const CivilDate(2026, 12, 1)), // no amount: the floor
        log(
          'wird',
          const CivilDate(2026, 12, 2),
          kind: EventKind.partial,
          amount: 12,
        ),
        log(
          'wird',
          const CivilDate(2026, 12, 3),
          kind: EventKind.amountAdded,
          amount: 7,
        ),
      ];
      PathProgress p(int day) =>
          progress(quran, e, wird, evs, CivilDate(2026, 12, day));
      expect(p(1), at(0, 2, 10));
      expect(p(2), at(1, 0, 2)); // 22 >= 20; the next rung appears at once
      expect(p(3), at(1, 0, 9));
    });

    test('White Days across a Gregorian month end still complete (R6)', () {
      final beed = PathDef.fromJson(seedJson('ayyam_al_beed_path'));
      final fast = one(item('beed', start: const CivilDate(2026, 4, 1)));
      final e = enroll(beed, 'beed', const CivilDate(2026, 4, 20));
      // 13–15 Dhu al-Qa'dah 1447 fall on 30 April and 1–2 May 2026.
      final evs = [
        for (final h in [13, 14, 15])
          log('beed', civilOf(HijriDate(1447, 11, h))),
      ];
      expect(
        progress(beed, e, fast, evs, const CivilDate(2026, 5, 2)),
        at(2, 3, 3, complete: true),
      );
    });

    test('all rungs done: complete', () {
      final wird = one(item('wird'));
      final e = enroll(quran, 'wird', const CivilDate(2026, 12, 1));
      final evs = [
        for (final (i, a) in [20.0, 60.0, 120.0, 302.0, 604.0].indexed)
          log('wird', CivilDate(2026, 12, i + 1), amount: a),
      ];
      expect(
        progress(quran, e, wird, evs, const CivilDate(2026, 12, 4)),
        at(4, 0, 0),
      );
      expect(
        progress(quran, e, wird, evs, const CivilDate(2026, 12, 9)),
        at(4, 4, 604, complete: true),
      );
    });

    test('a done without an amount is valued at its day\'s floor (R45)', () {
      final wird = one(item('wird'));
      final e = enroll(quran, 'wird', const CivilDate(2026, 12, 1), floor: 2);
      final evs = [
        log('wird', const CivilDate(2026, 12, 1)),
        log('wird', const CivilDate(2026, 12, 2)),
        log(
          'wird',
          const CivilDate(2026, 12, 3),
          kind: EventKind.stepUpAccepted,
          amount: 10,
          hour: 8,
        ),
        log('wird', const CivilDate(2026, 12, 3)),
      ];
      PathProgress p(int day) =>
          progress(quran, e, wird, evs, CivilDate(2026, 12, day));
      expect(p(2), at(0, 0, 4)); // 2 + 2
      expect(p(3), at(0, 2, 14)); // past days keep their floor of 2
    });

    test('with several timings, each done is its share of the floor (R5)', () {
      // Two cards at floor 6: both ticked make 6 a day, not 12.
      final wird = one(
        item(
          'wird',
          timings: const [
            AfterEventTiming(PrayerStartAnchor(PrayerId.fajr)),
            AfterEventTiming(PrayerStartAnchor(PrayerId.dhuhr)),
          ],
        ),
      );
      final e = enroll(quran, 'wird', const CivilDate(2026, 12, 1), floor: 6);
      const day = CivilDate(2026, 12, 1);
      final evs = [
        for (final (i, hour) in [(0, 6), (1, 13)])
          clock.stamp(
            id: 'w$i',
            at: tz.TZDateTime(rz, 2026, 12, 1, hour),
            ref: const ItemRef.item('wird'),
            kind: EventKind.done,
            occurrenceKey: occurrenceKey(const ItemRef.item('wird'), day, i),
          ),
      ];
      expect(progress(quran, e, wird, evs, day).rungValue, 6);
    });

    test('habits only, and only the enrolled item (R47)', () {
      final e = enroll(gymPath, 'gym', const CivilDate(2026, 12, 1));
      final intake = one(
        Item(
          id: 'gym',
          kind: ItemKind.intake,
          name: 'gym',
          timings: const [AnytimeTiming(AnytimePeriod.day)],
          repeat: const DailyRepeat(),
          startDate: const CivilDate(2026, 11, 1),
        ),
      );
      const day = CivilDate(2026, 12, 1);
      expect(
        () => progress(gymPath, e, intake, const [], day),
        throwsArgumentError,
      );
      expect(
        () => progress(gymPath, e, one(item('run')), const [], day),
        throwsArgumentError,
      );
    });
  });

  group('stepUpEligible', () {
    const start = CivilDate(2026, 12, 1);
    final none = EffectiveEvents(const []);

    test('needs 24 of 28 and 14 days on the floor', () {
      final e = enroll(quran, 'wird', start);
      bool ok(int done, int day) => stepUpEligible(
        quran,
        e,
        cons(done),
        CivilDate(2026, 12, day),
        events: none,
      );
      expect(ok(24, 14), isFalse); // 13 days
      expect(ok(24, 15), isTrue); // 14 days
      expect(ok(23, 15), isFalse);
    });

    test('the floor is the latest effective accepted step-up (R45)', () {
      final e = enroll(quran, 'wird', start); // floor 1
      final up10 = log(
        'wird',
        const CivilDate(2026, 12, 10),
        kind: EventKind.stepUpAccepted,
        amount: 10,
      );
      final evs = [
        log(
          'gym',
          const CivilDate(2026, 12, 12),
          kind: EventKind.stepUpAccepted,
          amount: 2,
        ),
        log(
          'wird',
          const CivilDate(2026, 12, 5),
          kind: EventKind.stepUpAccepted,
          amount: 2,
        ),
        up10,
        clock.stamp(
          id: 'undo-up10',
          at: tz.TZDateTime(rz, 2026, 12, 10, 13),
          ref: const ItemRef.item('wird'),
          kind: EventKind.undo,
          payload: {'eventId': up10.id},
        ),
      ];
      final undone = EffectiveEvents(evs);
      final kept = EffectiveEvents(evs.take(3).toList());
      bool ok(int day, EffectiveEvents events) => stepUpEligible(
        quran,
        e,
        cons(28),
        CivilDate(2026, 12, day),
        events: events,
      );
      expect(currentFloor(e, undone), 2);
      expect(ok(18, undone), isFalse); // 13 days since Dec 5
      expect(ok(19, undone), isTrue); // offers 10
      expect(currentFloor(e, kept), 10);
      expect(ok(31, kept), isFalse); // already on the top floor
    });

    test('no larger floor, no offer; never above the ceiling', () {
      const later = CivilDate(2027, 2, 1);
      expect(
        stepUpEligible(
          quran,
          enroll(quran, 'wird', start, floor: 10),
          cons(28),
          later,
          events: none,
        ),
        isFalse,
      );
      final over = PathDef.fromJson(
        seedJson('quran_wird')..['floors'] = [1, 2, 250],
      );
      bool ok(double floor) => stepUpEligible(
        over,
        enroll(over, 'wird', start, floor: floor),
        cons(28),
        later,
        events: none,
      );
      expect(ok(1), isTrue); // to 2 pages
      expect(ok(2), isFalse); // 250 > 201 (Abu Dawud 1394)
    });
  });

  test('graduationEligible needs all three conditions', () {
    const start = CivilDate(2026, 12, 1);
    const sixWeeks = CivilDate(2027, 1, 12); // 42 days
    final h = one(item('gym', start: start));
    bool ok(ItemHistory h, int done, int onTime, CivilDate today) =>
        graduationEligible(h, cons(done), today, onTimeOfLast28: onTime);

    expect(ok(h, 24, 24, sixWeeks), isTrue);
    expect(ok(h, 23, 24, sixWeeks), isFalse);
    expect(ok(h, 24, 23, sixWeeks), isFalse);
    expect(ok(h, 24, 24, sixWeeks.addDays(-1)), isFalse);
    // Counted from the first revision's start, not a later edit's.
    final first = item('gym', start: start);
    final edited = ItemHistory('gym', [
      ItemRevision(start, first),
      ItemRevision(
        const CivilDate(2027, 1, 1),
        first.copyWith(startDate: const CivilDate(2027, 1, 1)),
      ),
    ]);
    expect(ok(edited, 24, 24, sixWeeks), isTrue);
  });
}
