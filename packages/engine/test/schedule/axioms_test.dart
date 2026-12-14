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

  Item workItem({Map<String, Object?> details = const {}}) => Item(
    id: work,
    kind: ItemKind.axiom,
    name: work,
    timings: const [WindowTiming(ClockRef(7, 0), ClockRef(16, 0))],
    repeat: const WeekdaysRepeat({1, 2, 3, 4}),
    startDate: const CivilDate(2026, 12, 1),
    details: details,
  );

  AxiomDay day({
    Map<String, Object?> details = const {},
    List<LogEvent> events = const [],
    Set<String> sick = const {},
    CivilDate on = d,
  }) {
    final i = workItem(details: details);
    return axiomDayFor(
      on,
      axioms: [
        ItemHistory(work, [ItemRevision(i.startDate, i)]),
      ],
      clock: clock,
      events: EffectiveEvents(events),
      coveredBySick: sick,
    );
  }

  tz.TZDateTime at(int h, int m) => clock.resolveClock(d, ClockRef(h, m));
  PrayerDay pd() => clock.prayerDay(d);
  const twenty = Duration(minutes: 20);

  LogEvent ev(EventKind k, Map<String, Object?> payload) => clock.stamp(
    id: 'e',
    at: at(6, 0),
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
    expect(
      a.breaks.first.window,
      TimeWindow(at(12, 30), at(12, 30).add(twenty)),
    );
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
    expect(a.segments.first.window.start, at(9, 0));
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
}
