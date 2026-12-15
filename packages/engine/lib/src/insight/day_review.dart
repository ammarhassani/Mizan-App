import 'package:collection/collection.dart';
import 'package:timezone/timezone.dart' as tz;

import '../grace/state_periods.dart';
import '../model/anchor.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../now/day_context.dart';
import '../now/now_types.dart';
import '../schedule/occurrences.dart';
import '../schedule/repeat_eval.dart';

/// A Mizan day looked back on (muhasabah): what was done, and what is left
/// to return to. Never a score, never a count of misses.
final class DayReview {
  final List<ItemRef> done;
  final List<NowCard> open;
  const DayReview({this.done = const [], this.open = const []});

  @override
  bool operator ==(Object other) =>
      other is DayReview &&
      const ListEquality<ItemRef>().equals(other.done, done) &&
      const ListEquality<NowCard>().equals(other.open, open);
  @override
  int get hashCode => Object.hash(
    const ListEquality<ItemRef>().hash(done),
    const ListEquality<NowCard>().hash(open),
  );
  @override
  String toString() => 'DayReview(done: $done, open: $open)';
}

const _completed = {EventKind.done, EventKind.taken, EventKind.madeUp};
const _answered = {
  EventKind.done,
  EventKind.skipped,
  EventKind.taken,
  EventKind.doseSkipped,
  EventKind.notSure,
};

/// [ctx]'s day as of [now]. [DayReview.done]: each prayer, item and season
/// card completed that day (`done`, `taken`, `madeUp`; a habit only once
/// credited, so not a share of its timings), in the order logged, then
/// whatever the counted-day rule ([countedOn]) counts by its amounts.
/// [DayReview.open]: prayers whose whole time ended unlogged (none when
/// prayers are not logged), then timed items whose window ended
/// unanswered, by start. Never open: a skipped item, a counted one, a
/// graduated or covered one, a season card. A prayer hidden by a state
/// (Excused) is in neither list, even one logged before it began.
DayReview dayReview(DayContext ctx, tz.TZDateTime now) {
  final DayContext(:clock, mizanDay: day, :events) = ctx;
  final settings = clock.settings;
  final periods = statePeriodsFrom(events);
  final road = onTheRoad(now, periods);
  final pd = clock.prayerDay(day);
  bool credited(ItemHistory h) => creditedOn(h, day, events, clock);
  bool counted(ItemHistory h) => countedOn(h, day, events, clock);
  bool hidden(PrayerId p) =>
      coverageForPrayer(p, day, periods, clock) == Coverage.hidden;
  // A habit is done once credited for the day (a share of its timings is
  // not), never on a log alone.
  bool uncredited(ItemRef r) {
    final h = r.type == RefType.item ? ctx.items[r.id] : null;
    return h?.at(day)?.kind == ItemKind.habit && !credited(h!);
  }

  // A prayer log counts for its own day: a make-up logged later for this
  // day's prayer counts here, one logged today for a missed day does not.
  bool forDay(LogEvent e) =>
      (e.ref.type == RefType.prayer ? prayerLogDay(e) : e.mizanDay) == day;
  final done = <ItemRef>{
    for (final e in [
      ...events.onDay(day),
      for (final p in PrayerId.values)
        ...events.forRef(ItemRef.prayer(p)).where((e) => e.mizanDay != day),
    ])
      if (forDay(e) &&
          e.ref.type != RefType.none &&
          _completed.contains(e.kind) &&
          !uncredited(e.ref) &&
          !(e.ref.type == RefType.prayer &&
              hidden(PrayerId.values.byName(e.ref.id))))
        e.ref,
    for (final h in ctx.items.values)
      if (counted(h)) ItemRef.item(h.id),
  };

  final open = <NowCard>[];
  for (final p in PrayerId.values) {
    final ref = ItemRef.prayer(p);
    if (!settings.logPrayers ||
        pd.fullWindow(p, travelling: road).end.isAfter(now) ||
        hidden(p) ||
        events
            .forRef(ref)
            .any(
              (e) =>
                  prayerLogDay(e) == day &&
                  const {
                    EventKind.done,
                    EventKind.madeUp,
                    EventKind.acknowledged,
                  }.contains(e.kind),
            )) {
      continue;
    }
    final w = pd.window(p, travelling: road);
    open.add(
      NowCard(
        level: Ladder.prayer,
        ref: ref,
        occurrenceKey: occurrenceKey(ref, day, 0),
        start: w.start,
        deadline: w.end,
      ),
    );
  }

  final items = [
    for (final o in expandOccurrences(
      day,
      items: ctx.items.values,
      clock: clock,
      events: events,
      weekStart: settings.weekStart,
      travelling: road,
      coveredBySick: sickAxiomIds(day, ctx.items.values, periods, clock),
    ))
      if (o.end != null &&
          !o.end!.isAfter(now) &&
          !events.forOccurrence(o.key).any((e) => _answered.contains(e.kind)))
        o,
  ];
  for (final o in items..sort((a, b) => a.start!.compareTo(b.start!))) {
    final h = ctx.items[o.ref.id]!, item = h.at(day)!;
    if (item.mode == ItemMode.graduated ||
        counted(h) ||
        coverageForItem(
              item,
              day,
              periods,
              clock,
              quranInExcused: settings.quranInExcused,
            ) !=
            Coverage.none) {
      continue;
    }
    open.add(NowCard.of(o, item));
  }
  return DayReview(done: done.toList(), open: open);
}
