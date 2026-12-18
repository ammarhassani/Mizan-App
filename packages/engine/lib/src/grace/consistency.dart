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

/// [month] is Gregorian; [hijriMonth] starts on Hijri day 1.
enum NaturalUnit { day, week, month, hijriMonth }

NaturalUnit naturalUnitOf(RepeatRule r) => switch (r) {
  TimesPerRepeat(period: RepeatPeriod.week) => NaturalUnit.week,
  TimesPerRepeat() || MonthlyGregorianRepeat() => NaturalUnit.month,
  MonthlyHijriRepeat() => NaturalUnit.hijriMonth,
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

/// One due unit of a habit: its days, the credited days it [need]s, whether
/// it is done ([ok]), and whether it counts in the rolling window.
typedef ConsistencyUnit = ({
  CivilDate first,
  List<CivilDate> days,
  int need,
  bool ok,
  bool eligible,
});

/// The natural unit of [h]'s revision on [d], and the unit's first day.
(NaturalUnit, CivilDate) unitOf(
  ItemHistory h,
  CivilDate d,
  int weekStart,
  DayClock clock,
) {
  final u = naturalUnitOf((h.at(d) ?? h.latest).repeat);
  return (
    u,
    switch (u) {
      NaturalUnit.day => d,
      NaturalUnit.week => weekStartOf(d, weekStart),
      NaturalUnit.month => CivilDate(d.year, d.month, 1),
      NaturalUnit.hijriMonth => d.addDays(1 - clock.hijriDaytime(d).day),
    },
  );
}

/// Every unit of habit [h] up to [today] with a due day, oldest first.
///
/// Each day belongs to a unit of its own revision's natural unit: the day
/// itself when due, or its week (from [weekStart]) / Gregorian month / Hijri
/// month when one of that unit's days is due. Paused, hidden, and optional-but-not-done units
/// are not eligible, so the window reaches back. A partial unit (the current
/// one, or one clipped by start/end/pause/archive or an edit) is eligible only
/// if done. A done week or month is always eligible; an undone one is not
/// when any of its days is covered by a state.
List<ConsistencyUnit> consistencyUnits(
  ItemHistory h,
  CivilDate today, {
  required EffectiveEvents events,
  required List<StatePeriod> periods,
  required DayClock clock,
  required Map<String, ItemHistory> all,
  required int weekStart,
  required bool quranInExcused,
}) {
  if (h.latest.kind != ItemKind.habit) {
    throw ArgumentError.value(h.id, 'h', 'consistency is for habits only');
  }
  // ponytail: walks all history per call (O(days)); use the derived cache
  // tables (spec §7) if this shows up in profiles.
  final credited = creditedDays(h, events, clock);
  final units = groupBy<CivilDate, (NaturalUnit, CivilDate)>([
    for (
      var d = h.revisions.first.item.startDate;
      d.compareTo(today) <= 0;
      d = d.addDays(1)
    )
      d,
  ], (d) => unitOf(h, d, weekStart, clock));

  final out = <ConsistencyUnit>[];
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
      NaturalUnit.hijriMonth =>
        clock.hijriDaytime(first.addDays(29)).day == 30 ? 30 : 29,
    };
    final partial =
        days.last == today ||
        days.length < span ||
        !days.every((d) => isLiveOn(h, d));
    out.add((
      first: first,
      days: days,
      need: need,
      ok: ok,
      // A day hidden by a state is never judged. A done week/month always
      // counts; an undone one only when whole and uncovered (R76).
      eligible: unit == NaturalUnit.day
          ? cover != Coverage.hidden &&
                (ok || !(partial || cover == Coverage.optional))
          : ok || !(partial || cover != Coverage.none),
    ));
  }
  return out;
}

/// Rolling consistency of habit [h] in its natural unit (spec §6.9), over
/// the last [window] eligible [consistencyUnits]. [events] must be the
/// complete effective history: units, runs and reserves start at the habit's
/// first day.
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
  final units = consistencyUnits(
    h,
    today,
    events: events,
    periods: periods,
    clock: clock,
    all: all,
    weekStart: weekStart,
    quranInExcused: quranInExcused,
  );
  final eligible = <bool>[]; // credited, per eligible unit, oldest first
  var run = 0, longest = 0, reserves = reservesPerMonth;
  (int, int)? month;
  for (final u in units.where((u) => u.eligible)) {
    final hijri = clock.hijriDaytime(u.first);
    if ((hijri.year, hijri.month) != month) {
      month = (hijri.year, hijri.month);
      reserves = reservesPerMonth;
    }
    if (u.ok) {
      run++;
    } else if (reserves > 0) {
      reserves--; // the run lives on, but the unit is not done
    } else {
      run = 0;
    }
    longest = math.max(longest, run);
    eligible.add(u.ok);
  }

  // The current unit opening a new Hijri month has already refilled them.
  final now = clock.hijriDaytime(unitOf(h, today, weekStart, clock).$2);
  if ((now.year, now.month) != month) reserves = reservesPerMonth;
  final last = eligible.skip(math.max(0, eligible.length - window));
  return Consistency(
    done: last.where((ok) => ok).length,
    of: last.length,
    currentRun: run,
    longestRun: longest,
    reservesLeft: reserves,
    totalCompletions: units.where((u) => u.ok).length,
  );
}
