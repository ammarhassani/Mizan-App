import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:mizan_engine/mizan_engine.dart';

/// A habit's rolling consistency and the units behind it.
class HabitStats {
  const HabitStats(this.consistency, this.units);
  final Consistency consistency;
  final List<ConsistencyUnit> units;
}

/// How many times [habitStats] computed rather than reused (for tests).
@visibleForTesting
int habitStatsRuns = 0;

/// One memo per events snapshot (a new snapshot is a data change); it also
/// holds the items snapshot, the clock (settings) and the Mizan day it was filled for.
final _memos = Expando<_Memo>('habitStats');

class _Memo {
  _Memo(this.items, this.clock, this.day);
  final DayClock clock;
  final Map<String, ItemHistory> items;
  final CivilDate day;
  final stats = <String, HabitStats>{};
}

/// [h]'s stats, recomputed only when the items or events snapshot or the
/// Mizan day changes, not on every minute tick.
HabitStats habitStats(DayContext ctx, ItemHistory h) {
  var m = _memos[ctx.events];
  if (m == null ||
      !identical(m.items, ctx.items) ||
      !identical(m.clock, ctx.clock) ||
      m.day != ctx.mizanDay) {
    _memos[ctx.events] = m = _Memo(ctx.items, ctx.clock, ctx.mizanDay);
  }
  return m.stats[h.id] ??= _compute(ctx, h);
}

HabitStats _compute(DayContext ctx, ItemHistory h) {
  habitStatsRuns++;
  final s = ctx.clock.settings;
  final periods = statePeriodsFrom(ctx.events);
  return HabitStats(
    consistencyFor(
      h,
      ctx.mizanDay,
      events: ctx.events,
      periods: periods,
      clock: ctx.clock,
      all: ctx.items,
      weekStart: s.weekStart,
      quranInExcused: s.quranInExcused,
    ),
    consistencyUnits(
      h,
      ctx.mizanDay,
      events: ctx.events,
      periods: periods,
      clock: ctx.clock,
      all: ctx.items,
      weekStart: s.weekStart,
      quranInExcused: s.quranInExcused,
    ),
  );
}
