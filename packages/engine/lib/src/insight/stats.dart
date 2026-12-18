import 'package:collection/collection.dart';
import 'package:timezone/timezone.dart' as tz;

import '../calendar/day_clock.dart';
import '../core/civil_date.dart';
import '../core/hijri.dart';
import '../grace/consistency.dart';
import '../grace/state_periods.dart';
import '../model/anchor.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../model/repeat.dart';
import '../model/timing.dart';
import '../schedule/axioms.dart';
import '../schedule/repeat_eval.dart';

/// Descriptive stats, compared only with the user's own past (spec §6.13).
Iterable<CivilDate> _days(CivilDate from, CivilDate to) sync* {
  for (var d = from; d.compareTo(to) <= 0; d = d.addDays(1)) {
    yield d;
  }
}

final class IntakeDayStat {
  final CivilDate day;
  final double amount;
  final bool met;
  const IntakeDayStat(this.day, this.amount, this.met);

  @override
  bool operator ==(Object other) =>
      other is IntakeDayStat &&
      other.day == day &&
      other.amount == amount &&
      other.met == met;
  @override
  int get hashCode => Object.hash(day, amount, met);
  @override
  String toString() => 'IntakeDayStat($day $amount${met ? ' met' : ''})';
}

/// Per Mizan day of [from]..[to]: the amount taken (a `done`/`taken` with no
/// amount counts 1) and whether that day's target was met (any amount when
/// there is no target).
List<IntakeDayStat> intakeStats(
  ItemHistory h,
  CivilDate from,
  CivilDate to,
  EffectiveEvents e,
) {
  final ref = ItemRef.item(h.id);
  final evs = e.forRef(ref).toList();
  return [
    for (final d in _days(from, to))
      () {
        final amount = evs
            .where((ev) => ev.mizanDay == d)
            .fold<double>(
              0,
              (s, ev) =>
                  s +
                  switch (ev.kind) {
                    EventKind.amountAdded ||
                    EventKind.partial => ev.amount ?? 0,
                    EventKind.done || EventKind.taken => ev.amount ?? 1,
                    _ => 0,
                  },
            );
        final target = h.at(d)?.target;
        return IntakeDayStat(
          d,
          amount,
          target == null ? amount > 0 : amount >= target,
        );
      }(),
  ];
}

/// Intake [h]'s consistency in its natural unit ([naturalUnitOf]: a week
/// for "n a week", a month for "n a month" or a monthly one, else a day):
/// of its last 28 days' worth of due units (28 days, 4 weeks, a month),
/// how many met their need (one day's target, or n days for "n a week").
/// As a habit's ([consistencyFor]), the current unit counts only once met,
/// so the span holds steady: "3 of the last 4 weeks" all week long. Days
/// before its start never count.
// ponytail: looks back 400 days at most, for sparse due days.
({int done, int of, NaturalUnit unit}) intakeConsistency(
  ItemHistory h,
  EffectiveEvents events,
  DayClock clock,
  CivilDate today, {
  required Map<String, ItemHistory> all,
}) {
  final weekStart = clock.settings.weekStart;
  final unit = unitOf(h, today, weekStart, clock).$1;
  final window = switch (unit) {
    NaturalUnit.day => 28,
    NaturalUnit.week => 4,
    _ => 1,
  };
  final start = h.revisions.first.item.startDate;
  // Each unit's due days, newest unit first.
  final units = <(CivilDate, List<IntakeDayStat>)>[];
  bool ok((CivilDate, List<IntakeDayStat>) u) =>
      u.$2.where((s) => s.met).length >=
      switch (h.at(u.$2.last.day)!.repeat) {
        TimesPerRepeat(:final count) => count,
        _ => 1,
      };
  // A unit counts once it has a due day; the current one (0) only once met.
  List<(CivilDate, List<IntakeDayStat>)> counted() => [
    for (final (i, u) in units.indexed)
      if (u.$2.isNotEmpty && (i > 0 || ok(u))) u,
  ];
  for (
    var d = today, i = 0;
    i < 400 && d.compareTo(start) >= 0;
    d = d.addDays(-1), i++
  ) {
    final first = unitOf(h, d, weekStart, clock).$2;
    if (units.isEmpty || units.last.$1 != first) {
      // An older unit begins: every one so far is whole.
      if (counted().length >= window) break;
      units.add((first, []));
    }
    if (isDueOn(
      h,
      d,
      clock: clock,
      events: events,
      all: all,
      weekStart: weekStart,
    )) {
      units.last.$2.add(intakeStats(h, d, d, events).single);
    }
  }
  final last = counted().take(window);
  return (done: last.where(ok).length, of: last.length, unit: unit);
}

/// Total axiom segment time over [from]..[to] (prayer breaks excluded).
Duration axiomTime(
  ItemHistory axiom,
  CivilDate from,
  CivilDate to, {
  required DayClock clock,
  required EffectiveEvents events,
}) {
  final periods = statePeriodsFrom(events);
  return _days(from, to).fold(Duration.zero, (sum, d) {
    final day = axiomDayFor(
      d,
      axioms: [axiom],
      clock: clock,
      events: events,
      coveredBySick: sickAxiomIds(d, [axiom], periods, clock),
      weekStart: clock.settings.weekStart,
    );
    return day.segments.fold(sum, (s, seg) => s + seg.window.length);
  });
}

final class TaskStats {
  final int done, appointmentsKept, rescheduled;
  const TaskStats(this.done, this.appointmentsKept, this.rescheduled);

  @override
  bool operator ==(Object other) =>
      other is TaskStats &&
      other.done == done &&
      other.appointmentsKept == appointmentsKept &&
      other.rescheduled == rescheduled;
  @override
  int get hashCode => Object.hash(done, appointmentsKept, rescheduled);
  @override
  String toString() =>
      'TaskStats(done $done, kept $appointmentsKept, rescheduled $rescheduled)';
}

bool _timed(Item i) => !i.timings.every((t) => t is AnytimeTiming);

/// Tasks done in [from]..[to], timed ones done on their due day, and timed
/// tasks whose timing was later edited. [clock] decides what is due; [all] is
/// the full item map (axioms included) that anchors resolve against.
TaskStats taskStats(
  Iterable<ItemHistory> tasks,
  CivilDate from,
  CivilDate to,
  EffectiveEvents e, {
  required DayClock clock,
  required Map<String, ItemHistory> all,
}) {
  bool inRange(CivilDate d) => d.compareTo(from) >= 0 && d.compareTo(to) <= 0;
  var done = 0, kept = 0, moved = 0;
  for (final h in tasks) {
    for (final ev in e.forRef(ItemRef.item(h.id))) {
      if (ev.kind != EventKind.done || !inRange(ev.mizanDay)) continue;
      done++;
      final item = h.at(ev.mizanDay);
      if (item != null &&
          _timed(item) &&
          isDueOn(
            h,
            ev.mizanDay,
            clock: clock,
            events: e,
            all: all,
            weekStart: clock.settings.weekStart,
          )) {
        kept++;
      }
    }
    // Compared with the last revision that had a time; going to anytime is
    // not a reschedule.
    List<Object?>? lastTimed;
    for (final r in h.revisions) {
      final json = [for (final t in r.item.timings) t.toJson()];
      if (!_timed(r.item)) continue;
      if (lastTimed != null &&
          inRange(r.effectiveFrom) &&
          !const DeepCollectionEquality().equals(lastTimed, json)) {
        moved++;
      }
      lastTimed = json;
    }
  }
  return TaskStats(done, kept, moved);
}

final class PrayerConsistency {
  final int withinWindow, of;
  const PrayerConsistency(this.withinWindow, this.of);

  @override
  bool operator ==(Object other) =>
      other is PrayerConsistency &&
      other.withinWindow == withinWindow &&
      other.of == of;
  @override
  int get hashCode => Object.hash(withinWindow, of);
  @override
  String toString() => 'PrayerConsistency($withinWindow of $of)';
}

/// Of the last 28 Mizan days not excused, how many had prayer [p] done inside
/// its window. Muhasabah only: `madeUp` and `acknowledged` never count.
/// Today is counted only once it has a qualifying `done`; days before the
/// first effective event (before the user started) never count (R77).
PrayerConsistency prayerConsistency(
  PrayerId p,
  CivilDate today, {
  required EffectiveEvents events,
  required List<StatePeriod> periods,
  required DayClock clock,
}) {
  final dones = events
      .forRef(ItemRef.prayer(p))
      .where((e) => e.kind == EventKind.done)
      .toList();
  bool within(CivilDate d) => dones.any((e) {
    if (e.mizanDay != d) return false;
    final at = tz.TZDateTime.from(e.occurredAtUtc, clock.loc.zone);
    return clock
        .prayerDay(d)
        // Combining is allowed to any non-resident traveller, staying or
        // not; only the default view keeps normal windows when staying (D2).
        .window(
          p,
          travelling: shortensAt(at, periods, clock.settings.travelStayRule),
        )
        .contains(at);
  });

  final first = events.events.map((e) => e.mizanDay).minOrNull ?? today;
  var ofDays = 0, hit = 0;
  for (var i = 0; i < 400 && ofDays < 28; i++) {
    final d = today.addDays(-i);
    if (d.compareTo(first) < 0) break;
    if (coverageForPrayer(p, d, periods, clock) == Coverage.hidden) continue;
    final ok = within(d);
    if (i == 0 && !ok) continue;
    ofDays++;
    if (ok) hit++;
  }
  return PrayerConsistency(hit, ofDays);
}

/// A recap of Hijri [month] of [year] (from its daytime day 1), compared
/// only with the user's own past ("this Ramadan vs last Ramadan"): of a
/// habit's [units] (see [consistencyUnits]) the eligible ones that start in
/// it, and how many of those were done. A day a state hides (Excused) is
/// never eligible, so it is in neither count.
({int done, int of}) hijriMonthRecap(
  Iterable<ConsistencyUnit> units,
  int year,
  int month, {
  required DayClock clock,
}) {
  final off = clock.settings.hijriOffsetDays;
  final from = civilOf(HijriDate(year, month, 1), offsetDays: off);
  final until = civilOf(
    month == 12 ? HijriDate(year + 1, 1, 1) : HijriDate(year, month + 1, 1),
    offsetDays: off,
  );
  final inMonth = [
    for (final u in units)
      if (u.eligible &&
          u.first.compareTo(from) >= 0 &&
          u.first.compareTo(until) < 0)
        u,
  ];
  return (done: inMonth.where((u) => u.ok).length, of: inMonth.length);
}
