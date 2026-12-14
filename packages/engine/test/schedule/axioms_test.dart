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

  const d = CivilDate(2026, 12, 14); // Monday
  const work = 'work';

  Item workItem({
    Map<String, Object?> details = const {},
    List<Timing> timings = const [
      WindowTiming(ClockRef(7, 0), ClockRef(16, 0)),
    ],
  }) => Item(
    id: work,
    kind: ItemKind.axiom,
    name: work,
    timings: timings,
    repeat: const WeekdaysRepeat({1, 2, 3, 4}),
    startDate: const CivilDate(2026, 12, 1),
    details: details,
  );

  AxiomDay day({
    Map<String, Object?> details = const {},
    List<LogEvent> events = const [],
    Set<String> sick = const {},
    CivilDate on = d,
    List<Timing> timings = const [
      WindowTiming(ClockRef(7, 0), ClockRef(16, 0)),
    ],
    bool travelling = false,
  }) {
    final i = workItem(details: details, timings: timings);
    return axiomDayFor(
      on,
      axioms: [
        ItemHistory(work, [ItemRevision(i.startDate, i)]),
      ],
      clock: clock,
      events: EffectiveEvents(events),
      coveredBySick: sick,
      weekStart: DateTime.saturday,
      travelling: travelling,
    );
  }

  tz.TZDateTime at(int h, int m) => clock.resolveClock(d, ClockRef(h, m));
  PrayerDay pd() => clock.prayerDay(d);
  const twenty = Duration(minutes: 20);

  LogEvent ev(
    EventKind k,
    Map<String, Object?> payload, {
    String id = 'e',
    int minute = 0,
  }) => clock.stamp(
    id: id,
    at: at(6, minute),
    ref: const ItemRef.item(work),
    kind: k,
    payload: payload,
  );

  test('Dhuhr and Asr cut the day into three segments', () {
    final a = day();
    final dh = pd().start[PrayerId.dhuhr]!, asr = pd().start[PrayerId.asr]!;
    expect(a.breaks.map((b) => b.prayer), [PrayerId.dhuhr, PrayerId.asr]);
    expect(a.breaks.first.window, TimeWindow(dh, dh.add(twenty)));
    expect(a.segments.map((s) => s.window), [
      TimeWindow(at(7, 0), dh),
      TimeWindow(dh.add(twenty), asr),
      TimeWindow(asr.add(twenty), at(16, 0)),
    ]);
    expect(a.endOf(work), at(16, 0));
    expect(a.startOf(work), at(7, 0));
  });

  test('breakAt moves the Dhuhr break', () {
    final a = day(
      details: {
        'breakAt': {'dhuhr': '12:30'},
      },
    );
    final asr = pd().start[PrayerId.asr]!;
    expect(
      a.breaks.first.window,
      TimeWindow(at(12, 30), at(12, 30).add(twenty)),
    );
    expect(a.segments.map((s) => s.window), [
      TimeWindow(at(7, 0), at(12, 30)),
      TimeWindow(at(12, 50), asr),
      TimeWindow(asr.add(twenty), at(16, 0)),
    ]);
  });

  test('axiomOff removes the day', () {
    final a = day(events: [ev(EventKind.axiomOff, {})]);
    expect(a.segments, isEmpty);
    expect(a.endOf(work), isNull);
  });

  test('axiomHoursChanged replaces the block', () {
    final a = day(
      events: [
        ev(EventKind.axiomHoursChanged, {'start': '09:00', 'end': '13:00'}),
      ],
    );
    expect(a.breaks.map((b) => b.prayer), [PrayerId.dhuhr]);
    final dh = pd().start[PrayerId.dhuhr]!;
    expect(a.segments.map((s) => s.window), [
      TimeWindow(at(9, 0), dh),
      TimeWindow(dh.add(twenty), at(13, 0)),
    ]);
    expect(a.endOf(work), at(13, 0));
  });

  test('coveredBySick removes the block', () {
    expect(day(sick: {work}).segments, isEmpty);
  });

  test('segmentAt is null inside a break; breakAt finds Dhuhr', () {
    final a = day();
    expect(a.segmentAt(at(12, 0)), isNull);
    expect(a.breakAt(at(12, 0))!.prayer, PrayerId.dhuhr);
    expect(a.segmentAt(at(8, 0)), isNotNull);
  });

  test('no block on a non-working day', () {
    expect(day(on: const CivilDate(2026, 12, 18)).endOf(work), isNull);
  });

  group('exceptions and edge cases', () {
    late LogEvent off, hours;
    setUp(() {
      off = ev(EventKind.axiomOff, {}, id: 'a', minute: 1);
      hours = ev(
        EventKind.axiomHoursChanged,
        {'start': '09:00', 'end': '13:00'},
        id: 'b',
        minute: 2,
      );
    });

    test('later effective event wins', () {
      expect(day(events: [off, hours]).endOf(work), at(13, 0));
      final offLater = ev(EventKind.axiomOff, {}, id: 'c', minute: 3);
      expect(day(events: [hours, offLater]).endOf(work), isNull);
    });

    test('an undone axiomOff brings the block back', () {
      final undo = ev(EventKind.undo, {'eventId': 'a'}, id: 'u', minute: 5);
      expect(day(events: [off, undo]).endOf(work), at(16, 0));
    });

    test('breakAt outside the prayer window or the block is ignored', () {
      final dh = pd().start[PrayerId.dhuhr]!, asr = pd().start[PrayerId.asr]!;
      final a = day(
        details: {
          'breakAt': {'dhuhr': '09:00', 'asr': '16:30'},
        },
      );
      expect(a.breaks.map((b) => b.window.start), [dh, asr]);
    });

    test('a break is clipped at the block end', () {
      final asr = pd().start[PrayerId.asr]!;
      final a = day(
        timings: const [
          FixedTiming(
            AnchorOffsetRef(
              PrayerStartAnchor(PrayerId.asr),
              Duration(hours: -1),
            ),
            duration: Duration(minutes: 70),
          ),
        ],
      );
      final end = asr.add(const Duration(minutes: 10));
      expect(a.breaks.single.window, TimeWindow(asr, end));
      expect(
        a.segments.single.window,
        TimeWindow(asr.subtract(const Duration(hours: 1)), asr),
      );
      expect(a.endOf(work), end);
    });

    test('Fixed + duration yields a block', () {
      final a = day(
        timings: const [
          FixedTiming(ClockRef(8, 0), duration: Duration(hours: 2)),
        ],
      );
      expect(a.segments.single.window, TimeWindow(at(8, 0), at(10, 0)));
    });

    test('a timing anchored to another axiom skips the block', () {
      final a = day(
        timings: const [
          WindowTiming(
            AnchorOffsetRef(AxiomEndAnchor('uni'), Duration.zero),
            ClockRef(16, 0),
          ),
        ],
      );
      expect(a.segments, isEmpty);
      expect(a.endOf(work), isNull);
    });

    test('an end anchored before the day start resolves on the next day', () {
      final a = day(
        timings: const [
          WindowTiming(
            AnchorOffsetRef(PrayerStartAnchor(PrayerId.isha), Duration.zero),
            AnchorOffsetRef(
              PrayerStartAnchor(PrayerId.fajr),
              Duration(minutes: -30),
            ),
          ),
        ],
      );
      expect(
        a.endOf(work),
        pd().nextFajr.subtract(const Duration(minutes: 30)),
      );
    });

    test('a night shift spanning the next Fajr gets a Fajr break', () {
      final a = day(
        timings: const [
          FixedTiming(
            AnchorOffsetRef(PrayerStartAnchor(PrayerId.isha), Duration.zero),
            duration: Duration(hours: 12),
          ),
        ],
      );
      expect(a.breaks.map((b) => b.prayer), [PrayerId.isha, PrayerId.fajr]);
      expect(a.breaks.last.window.start, pd().nextFajr);
    });

    test('travelling: an end at Dhuhr end is the combined window end', () {
      const t = [
        WindowTiming(
          ClockRef(7, 0),
          AnchorOffsetRef(PrayerEndAnchor(PrayerId.dhuhr), Duration.zero),
        ),
      ];
      expect(
        day(timings: t, travelling: true).endOf(work),
        pd().start[PrayerId.maghrib],
      );
      expect(day(timings: t).endOf(work), pd().start[PrayerId.asr]);
    });
  });
}
