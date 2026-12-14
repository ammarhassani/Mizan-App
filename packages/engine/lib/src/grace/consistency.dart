import 'dart:math' as math;

import 'package:collection/collection.dart';

import '../calendar/day_clock.dart';
import '../config.dart';
import '../core/civil_date.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../model/repeat.dart';
import '../schedule/repeat_eval.dart';
import 'state_periods.dart';

enum NaturalUnit { day, week, month }

NaturalUnit naturalUnitOf(RepeatRule r) => switch (r) {
  TimesPerRepeat(period: RepeatPeriod.week) => NaturalUnit.week,
  TimesPerRepeat() ||
  MonthlyGregorianRepeat() ||
  MonthlyHijriRepeat() => NaturalUnit.month,
  _ => NaturalUnit.day,
};

/// "[done] of the last [of]" units, plus the secondary run numbers.
final class Consistency {
  final int done, of, currentRun, longestRun, reservesLeft, totalCompletions;

  const Consistency({
    required this.done,
    required this.of,
    required this.currentRun,
    required this.longestRun,
    required this.reservesLeft,
    required this.totalCompletions,
  });

  @override
  bool operator ==(Object other) =>
      other is Consistency &&
      other.done == done &&
      other.of == of &&
      other.currentRun == currentRun &&
      other.longestRun == longestRun &&
      other.reservesLeft == reservesLeft &&
      other.totalCompletions == totalCompletions;
  @override
  int get hashCode => Object.hash(
    done,
    of,
    currentRun,
    longestRun,
    reservesLeft,
    totalCompletions,
  );
  @override
  String toString() =>
      'Consistency($done of $of, run $currentRun, longest $longestRun, '
      'reserves $reservesLeft, total $totalCompletions)';
}

/// Rolling consistency of habit [h] in its natural unit (spec §6.9).
///
/// Each day belongs to a unit of its own revision's natural unit: the day
/// itself when due, or its week (from [weekStart]) / Gregorian month when one
/// of that unit's days is due. Paused, hidden, and optional-but-not-done units
/// are skipped, so the window reaches back. A partial unit (the current one,
/// or one clipped by start/end/pause/archive or an edit) counts only if done.
Consistency consistencyFor(
  ItemHistory h,
  CivilDate today, {
  required EffectiveEvents events,
  required List<StatePeriod> periods,
  required DayClock clock,
  required Map<String, ItemHistory> all,
  required int weekStart,
  required bool quranInExcused,
  int window = kConsistencyWindow,
  int reservesPerMonth = kReservesPerHijriMonth,
}) {
  if (h.latest.kind != ItemKind.habit) {
    throw ArgumentError.value(h.id, 'h', 'consistency is for habits only');
  }
  // ponytail: walks all history per call (O(days)); use the derived cache
  // tables (spec §7) if this shows up in profiles.
  (NaturalUnit, CivilDate) unitOf(CivilDate d) {
    final u = naturalUnitOf((h.at(d) ?? h.latest).repeat);
    return (
      u,
      switch (u) {
        NaturalUnit.day => d,
        NaturalUnit.week => d.addDays(-((d.weekday - weekStart) % 7)),
        NaturalUnit.month => CivilDate(d.year, d.month, 1),
      },
    );
  }

  final credited = creditedDays(h, events, clock);
  final units = groupBy<CivilDate, (NaturalUnit, CivilDate)>([
    for (
      var d = h.revisions.first.item.startDate;
      d.compareTo(today) <= 0;
      d = d.addDays(1)
    )
      d,
  ], unitOf);

  final eligible = <bool>[]; // credited, per eligible unit, oldest first
  var run = 0, longest = 0, total = 0, reserves = reservesPerMonth;
  (int, int)? month;
  for (final MapEntry(key: (unit, first), value: days) in units.entries) {
    bool due(CivilDate d) => isDueOn(
      h,
      d,
      clock: clock,
      events: events,
      all: all,
      weekStart: weekStart,
    );
    if (!days.any(due)) continue;
    // Due on some day, so a revision exists from there on.
    final item = h.at(days.last)!;
    final need = switch (item.repeat) {
      TimesPerRepeat(:final count) => count,
      _ => 1,
    };
    final ok = days.where(credited.contains).length >= need;
    if (ok) total++;
    final cover = days.fold(Coverage.none, (c, d) {
      final i = h.at(d);
      final x = i == null
          ? Coverage.none
          : coverageForItem(
              i,
              d,
              periods,
              clock,
              quranInExcused: quranInExcused,
            );
      return x.index > c.index ? x : c;
    });
    final span = switch (unit) {
      NaturalUnit.day => 1,
      NaturalUnit.week => 7,
      NaturalUnit.month => DateTime.utc(first.year, first.month + 1, 0).day,
    };
    final partial =
        days.last == today ||
        days.length < span ||
        !days.every((d) => isLiveOn(h, d));
    if (cover == Coverage.hidden ||
        (!ok && (partial || cover == Coverage.optional))) {
      continue;
    }

    final hijri = clock.hijriDaytime(first);
    if ((hijri.year, hijri.month) != month) {
      month = (hijri.year, hijri.month);
      reserves = reservesPerMonth;
    }
    if (ok) {
      run++;
    } else if (reserves > 0) {
      reserves--; // the run lives on, but the unit is not done
    } else {
      run = 0;
    }
    longest = math.max(longest, run);
    eligible.add(ok);
  }

  // The current unit opening a new Hijri month has already refilled them.
  final now = clock.hijriDaytime(unitOf(today).$2);
  if ((now.year, now.month) != month) reserves = reservesPerMonth;
  final last = eligible.skip(math.max(0, eligible.length - window));
  return Consistency(
    done: last.where((ok) => ok).length,
    of: last.length,
    currentRun: run,
    longestRun: longest,
    reservesLeft: reserves,
    totalCompletions: total,
  );
}
