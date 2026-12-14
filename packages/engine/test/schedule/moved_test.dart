import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

// `moved` shifts one occurrence on one Mizan day ("Just today").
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

  const d = CivilDate(2026, 12, 14);
  tz.TZDateTime t(int day, int hour, [int minute = 0]) =>
      tz.TZDateTime(rz, 2026, 12, day, hour, minute);

  Item item(String id, ItemKind kind, Timing timing) => Item(
    id: id,
    kind: kind,
    name: id,
    timings: [timing],
    repeat: const DailyRepeat(),
    startDate: const CivilDate(2026, 12, 1),
    habitClass: kind == ItemKind.habit ? HabitClass.life : null,
  );
  final walk = item('walk', ItemKind.habit, const FixedTiming(ClockRef(7, 0)));
  final key = occurrenceKey(const ItemRef.item('walk'), d, 0);

  var n = 0;
  LogEvent ev(
    tz.TZDateTime at,
    EventKind kind,
    Map<String, Object?> payload, {
    String id = 'walk',
  }) => clock.stamp(
    id: 'e${n++}',
    at: at,
    ref: ItemRef.item(id),
    kind: kind,
    occurrenceKey: occurrenceKey(ItemRef.item(id), d, 0),
    payload: payload,
  );
  LogEvent moved(tz.TZDateTime at, String start, {String id = 'walk'}) =>
      ev(at, EventKind.moved, {'start': start}, id: id);

  Occurrence on(CivilDate day, Item i, List<LogEvent> events) =>
      expandOccurrences(
        day,
        items: [
          ItemHistory(i.id, [ItemRevision(i.startDate, i)]),
        ],
        clock: clock,
        events: EffectiveEvents(events),
        weekStart: clock.settings.weekStart,
      ).single;

  test('moves that occurrence that day only, keeping its length', () {
    final m = moved(t(14, 6), '18:00');
    final o = on(d, walk, [m]);
    expect(o.key, key);
    expect(o.start, t(14, 18));
    expect(o.end, t(14, 18).add(kFixedGrace));
    expect(on(d.addDays(1), walk, [m]).start, t(15, 7));
  });

  test('the latest move wins; an undone move is gone', () {
    final first = moved(t(14, 6), '18:00');
    final second = moved(t(14, 6, 30), '19:30');
    expect(on(d, walk, [first, second]).start, t(14, 19, 30));
    final undo = ev(t(14, 6, 40), EventKind.undo, {'eventId': second.id});
    expect(on(d, walk, [first, second, undo]).start, t(14, 18));
  });

  test('a window keeps its length; a critical dose stays to day end', () {
    final read = item(
      'read',
      ItemKind.habit,
      const WindowTiming(ClockRef(7, 0), ClockRef(8, 30)),
    );
    final o = on(d, read, [moved(t(14, 6), '20:00', id: 'read')]);
    expect((o.start, o.end), (t(14, 20), t(14, 21, 30)));

    final dose = item(
      'dose',
      ItemKind.intake,
      const FixedTiming(ClockRef(8, 0)),
    ).copyWith(critical: true, reminderLead: const Duration(minutes: 10));
    final c = on(d, dose, [moved(t(14, 6), '9:00', id: 'dose')]);
    // The dose's own time moves; the lead still comes before it.
    expect(c.start, t(14, 8, 50));
    expect(c.end, clock.mizanDayWindow(d).end);
  });
}
