import 'dart:math' as math;

import 'package:collection/collection.dart';

import '../calendar/day_clock.dart';
import '../config.dart';
import '../core/civil_date.dart';
import '../grace/consistency.dart';
import '../grace/state_periods.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../schedule/occurrences.dart';
import '../schedule/repeat_eval.dart';
import 'path_def.dart';

/// A habit's place on a path; [contentVersion] pins the pack it started on
/// and [floor] is the floor at enrollment (step-ups: [currentFloor]).
final class PathEnrollment {
  final String itemId;
  final String pathId;
  final int contentVersion;
  final double floor;
  final CivilDate startedOn;
  const PathEnrollment({
    required this.itemId,
    required this.pathId,
    required this.contentVersion,
    required this.floor,
    required this.startedOn,
  });
}

/// [stepIndex] counts the current rung's steps reached (0 = none). When
/// [complete], it points at the last rung with every step reached.
final class PathProgress {
  final int rungIndex, stepIndex, completedRungs;
  final double rungValue;
  final bool complete;
  const PathProgress({
    required this.rungIndex,
    required this.stepIndex,
    required this.rungValue,
    required this.completedRungs,
    required this.complete,
  });

  @override
  bool operator ==(Object other) =>
      other is PathProgress &&
      other.rungIndex == rungIndex &&
      other.stepIndex == stepIndex &&
      other.rungValue == rungValue &&
      other.completedRungs == completedRungs &&
      other.complete == complete;
  @override
  int get hashCode =>
      Object.hash(rungIndex, stepIndex, rungValue, completedRungs, complete);
  @override
  String toString() =>
      'PathProgress(rung $rungIndex step $stepIndex value $rungValue, '
      'completed $completedRungs${complete ? ', complete' : ''})';
}

/// Where enrollment [e] stands on [def] as of [today] (spec §6.8).
///
/// Rung 0 counts real history from `startedOn − kHeadStartLookbackDays`; each
/// later rung starts the day after the previous one completes. Frequency
/// rungs count credited days of [item] in the whole current calendar period
/// (week, Gregorian month or Hijri month from its daytime day 1; never
/// before the lookback), but complete only from their start day;
/// cumulative rungs sum `done` (no amount = the floor in force that day,
/// shared among the revision's timings),
/// `partial` and `amountAdded` amounts since their start, plus the previous
/// cumulative rung's excess. Steps reached are never lost within a rung.
/// [events] must be the complete effective history (from the lookback on,
/// with every step-up).
PathProgress pathProgress(
  PathDef def,
  PathEnrollment e, {
  required ItemHistory item,
  required EffectiveEvents events,
  required DayClock clock,
  required CivilDate today,
}) {
  if (item.latest.kind != ItemKind.habit || item.id != e.itemId) {
    throw ArgumentError.value(item.id, 'item', 'not the enrolled habit');
  }
  final credited = creditedDays(item, events, clock);
  final ups = _stepUps(e, events).toList();
  double floorOn(CivilDate d) =>
      ups.lastWhereOrNull((u) => u.mizanDay.compareTo(d) <= 0)?.amount ??
      e.floor;
  final amounts = <CivilDate, double>{};
  for (final ev in events.forRef(ItemRef.item(e.itemId))) {
    final a = switch (ev.kind) {
      // With several timings a bare done is its share of the floor (R5).
      EventKind.done =>
        ev.amount ??
            floorOn(ev.mizanDay) /
                math.max(1, item.at(ev.mizanDay)?.timings.length ?? 1),
      EventKind.partial || EventKind.amountAdded => ev.amount ?? 0,
      _ => 0.0,
    };
    amounts[ev.mizanDay] = (amounts[ev.mizanDay] ?? 0) + a;
  }
  final weekStart = clock.settings.weekStart;
  final lookback = e.startedOn.addDays(-kHeadStartLookbackDays);

  // Credited days in d's calendar period up to d, never before [lookback].
  // ponytail: recounts per day, O(days × credited); fine for path lengths.
  double periodCount(NaturalUnit? unit, CivilDate d) {
    final p = switch (unit) {
      NaturalUnit.week => weekStartOf(d, weekStart),
      NaturalUnit.hijriMonth => d.addDays(1 - clock.hijriDaytime(d).day),
      _ => CivilDate(d.year, d.month, 1),
    };
    final from = p.compareTo(lookback) < 0 ? lookback : p;
    return credited
        .where((c) => c.compareTo(from) >= 0 && c.compareTo(d) <= 0)
        .length
        .toDouble();
  }

  var rung = 0;
  double value = 0, best = 0;
  PathProgress at(int i, double v, {bool complete = false}) => PathProgress(
    rungIndex: i,
    stepIndex: def.rungs[i].steps.where((s) => s.target <= best).length,
    rungValue: v,
    completedRungs: complete ? i + 1 : i,
    complete: complete,
  );

  for (var d = lookback; d.compareTo(today) <= 0; d = d.addDays(1)) {
    final r = def.rungs[rung];
    value = r.measure == RungMeasure.frequency
        ? periodCount(r.period, d)
        : value + (amounts[d] ?? 0);
    best = math.max(best, value);
    if (value < r.target) continue;
    if (rung == def.rungs.length - 1) return at(rung, value, complete: true);
    // The next rung appears at once, seeded from today: a frequency rung with
    // its whole period (R38), a cumulative one with the excess (R46). It can
    // only complete from tomorrow.
    final n = def.rungs[++rung];
    value = n.measure == RungMeasure.frequency
        ? periodCount(n.period, d)
        : r.measure == RungMeasure.cumulative
        ? value - r.target
        : 0;
    best = value;
  }
  return at(rung, value);
}

/// Effective `stepUpAccepted` events for [e]'s item, oldest first; each
/// carries the accepted floor as its `amount`.
Iterable<LogEvent> _stepUps(PathEnrollment e, EffectiveEvents events) => events
    .forRef(ItemRef.item(e.itemId))
    .where((ev) => ev.kind == EventKind.stepUpAccepted && ev.amount != null);

/// The floor in force: the latest effective accepted step-up, else the
/// enrollment floor (R45).
double currentFloor(PathEnrollment e, EffectiveEvents events) =>
    _stepUps(e, events).lastOrNull?.amount ?? e.floor;

/// Whether to *offer* the next floor (never applied without acceptance):
/// [kStepUpDone] in [c], [kStepUpMinDaysOnFloor] days on the current floor
/// (since the latest effective `stepUpAccepted`, else `startedOn`), and a
/// larger floor within the Sunnah ceilings.
bool stepUpEligible(
  PathDef def,
  PathEnrollment e,
  Consistency c,
  CivilDate today, {
  required EffectiveEvents events,
}) {
  final since = _stepUps(e, events).lastOrNull?.mizanDay ?? e.startedOn;
  final floor = currentFloor(e, events);
  final next = def.floors.firstWhereOrNull((f) => f > floor);
  return c.done >= kStepUpDone &&
      since.daysUntil(today) >= kStepUpMinDaysOnFloor &&
      next != null &&
      def.ceilings.allows(next);
}

/// Of the last [window] eligible units of [h] (see [consistencyUnits]), how
/// many were done on time: a `done` inside that day's occurrence
/// `[start, end)`, or any credit for anytime habits.
int onTimeUnits(
  ItemHistory h,
  CivilDate today, {
  required EffectiveEvents events,
  required List<StatePeriod> periods,
  required DayClock clock,
  required Map<String, ItemHistory> all,
  required int weekStart,
  required bool quranInExcused,
  int window = kConsistencyWindow,
}) {
  final ref = ItemRef.item(h.id);
  final credited = creditedDays(h, events, clock);
  final items = {...all, h.id: h}.values;
  final dones = events.forRef(ref).where((ev) => ev.kind == EventKind.done);

  bool onTime(CivilDate d) {
    final occ = expandOccurrences(
      d,
      items: items,
      clock: clock,
      events: events,
      weekStart: weekStart,
      travelling: periods.any(
        (p) =>
            p.type == StateType.travelling &&
            p.travelMode == TravelMode.road &&
            p.overlaps(clock.mizanDayWindow(d)),
      ),
      coveredBySick: sickAxiomIds(d, items, periods, clock),
    ).where((o) => o.ref == ref);
    if (occ.any((o) => o.anytime != null)) return credited.contains(d);
    return dones.any(
      (ev) =>
          ev.mizanDay == d &&
          occ.any(
            (o) =>
                !ev.occurredAtUtc.isBefore(o.start!) &&
                ev.occurredAtUtc.isBefore(o.end!),
          ),
    );
  }

  final eligible = consistencyUnits(
    h,
    today,
    events: events,
    periods: periods,
    clock: clock,
    all: all,
    weekStart: weekStart,
    quranInExcused: quranInExcused,
  ).where((u) => u.eligible).toList();
  return eligible
      .skip(math.max(0, eligible.length - window))
      .where((u) => u.days.where(onTime).length >= u.need)
      .length;
}

/// Whether to *offer* graduation (spec §6.7): [kGraduationDone] of the last
/// 28 done and on time, at least [kGraduationMinDays] after the habit began.
bool graduationEligible(
  ItemHistory h,
  Consistency c,
  CivilDate today, {
  required int onTimeOfLast28,
}) =>
    c.done >= kGraduationDone &&
    onTimeOfLast28 >= kGraduationDone &&
    h.revisions.first.item.startDate.daysUntil(today) >= kGraduationMinDays;
