import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

/// The two-year dataset of the performance pass: 60 items (10 habits,
/// 5 intakes of which 2 critical with 3 doses, 3 axioms, 42 tasks), and about 40,000 events up to [PerfData.today].
class PerfData {
  PerfData._(this.clock, this.items, this.events);

  static const today = CivilDate(2026, 12, 14);
  static const start = CivilDate(2024, 12, 15);

  final DayClock clock;
  final Map<String, ItemHistory> items;
  final List<LogEvent> events;

  List<ItemHistory> get habits => [
    for (final h in items.values)
      if (h.latest.kind == ItemKind.habit) h,
  ];

  tz.TZDateTime at(int hour, [int minute = 0]) => tz.TZDateTime(
    clock.loc.zone,
    today.year,
    today.month,
    today.day,
    hour,
    minute,
  );

  static PerfData build() {
    initEngineTimeZones();
    final clock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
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
      startDate: start,
      habitClass: kind == ItemKind.habit ? HabitClass.life : null,
    );
    const anytime = [AnytimeTiming(AnytimePeriod.day)];
    final list = <Item>[
      for (var i = 0; i < 10; i++) item('habit$i', ItemKind.habit, anytime),
      item('work', ItemKind.axiom, const [
        WindowTiming(ClockRef(7, 0), ClockRef(16, 0)),
      ], repeat: const WeekdaysRepeat({1, 2, 3, 4})),
      item('sleep', ItemKind.axiom, const [
        WindowTiming(ClockRef(22, 0), ClockRef(23, 0)),
      ]),
      item('study', ItemKind.axiom, const [
        WindowTiming(ClockRef(17, 0), ClockRef(18, 0)),
      ], repeat: const WeekdaysRepeat({6, 7})),
      for (final c in ['metformin', 'insulin'])
        item(c, ItemKind.intake, const [
          FixedTiming(ClockRef(8, 0)),
          FixedTiming(ClockRef(14, 0)),
          FixedTiming(ClockRef(20, 0)),
        ]).copyWith(critical: true),
      item(
        'water',
        ItemKind.intake,
        anytime,
      ).copyWith(amountType: AmountType.measure, unit: 'L', target: 3),
      item('creatine', ItemKind.intake, anytime),
      item('vitamin_d', ItemKind.intake, const [
        WindowTiming(ClockRef(8, 0), ClockRef(11, 0)),
      ]),
      // 20 tasks: 16 done long ago, 4 for today (one with a time).
      for (var i = 0; i < 20; i++)
        item(
          'task$i',
          ItemKind.task,
          i == 16 ? const [FixedTiming(ClockRef(16, 0))] : anytime,
          repeat: OnceRepeat(i < 16 ? start.addDays(30 * i + 3) : today),
        ),
      // The rest of the 60: 22 more tasks, long done.
      for (var i = 0; i < 22; i++)
        item(
          'old$i',
          ItemKind.task,
          anytime,
          repeat: OnceRepeat(start.addDays(20 * i + 5)),
        ),
    ];
    final items = {
      for (final i in list)
        i.id: ItemHistory(i.id, [ItemRevision(i.startDate, i)]),
    };

    final events = <LogEvent>[];
    var n = 0;
    void log(
      CivilDate d,
      int hour,
      int minute,
      ItemRef ref,
      EventKind kind,
      int index, {
      double? amount,
    }) => events.add(
      clock.stamp(
        id: 'e${n++}',
        at: tz.TZDateTime(clock.loc.zone, d.year, d.month, d.day, hour, minute),
        ref: ref,
        kind: kind,
        occurrenceKey: occurrenceKey(ref, d, index),
        amount: amount,
      ),
    );
    const prayers = PrayerId.values;
    for (var d = start; d.compareTo(today) < 0; d = d.addDays(1)) {
      for (var p = 0; p < prayers.length; p++) {
        log(d, 9 + p * 2, 0, ItemRef.prayer(prayers[p]), EventKind.done, 0);
      }
      for (var h = 0; h < 10; h++) {
        // Every ninth day missed, so runs and reserves have work to do.
        if ((start.daysUntil(d) + h) % 9 != 0) {
          log(d, 10, h, ItemRef.item('habit$h'), EventKind.done, 0);
        }
      }
      for (final c in ['metformin', 'insulin']) {
        for (var i = 0; i < 3; i++) {
          log(d, 8 + i * 6, 5, ItemRef.item(c), EventKind.taken, i);
        }
      }
      for (var i = 0; i < 16; i++) {
        log(
          d,
          9,
          i,
          ItemRef.item('water'),
          EventKind.amountAdded,
          0,
          amount: 0.2,
        );
      }
      for (final c in ['creatine', 'vitamin_d']) {
        for (var i = 0; i < 8; i++) {
          log(
            d,
            9,
            20 + i,
            ItemRef.item(c),
            EventKind.amountAdded,
            0,
            amount: 1,
          );
        }
      }
      // The workdays' axiom-off exceptions.
      if (start.daysUntil(d) % 7 == 0) {
        log(d, 7, 30, ItemRef.item('work'), EventKind.axiomOff, 0);
      }
    }
    for (var i = 0; i < 16; i++) {
      log(
        start.addDays(30 * i + 3),
        12,
        0,
        ItemRef.item('task$i'),
        EventKind.done,
        0,
      );
    }
    for (var i = 0; i < 22; i++) {
      log(
        start.addDays(20 * i + 5),
        12,
        0,
        ItemRef.item('old$i'),
        EventKind.done,
        0,
      );
    }
    return PerfData._(clock, items, events);
  }
}
