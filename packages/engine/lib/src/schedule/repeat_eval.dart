import 'dart:math' as math;

import '../calendar/day_clock.dart';
import '../core/civil_date.dart';
import '../model/anchor.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../model/repeat.dart';
import '../model/timing.dart';

/// Whether [h] is due on Mizan day [d], judged by the revision in force on [d].
bool isDueOn(
  ItemHistory h,
  CivilDate d, {
  required DayClock clock,
  required EffectiveEvents events,
  required Map<String, ItemHistory> all,
  required int weekStart,
}) => _due(h, d, clock, events, all, weekStart, {});

/// The revision in force on [d] exists, is not archived or paused, and [d]
/// lies within its start and end dates.
bool isLiveOn(ItemHistory h, CivilDate d) {
  final item = h.at(d);
  return item != null &&
      !item.archived &&
      item.mode != ItemMode.paused &&
      d.compareTo(item.startDate) >= 0 &&
      (item.endDate == null || d.compareTo(item.endDate!) <= 0);
}

bool _due(
  ItemHistory h,
  CivilDate d,
  DayClock clock,
  EffectiveEvents events,
  Map<String, ItemHistory> all,
  int weekStart,
  Set<String> visited,
) {
  if (!isLiveOn(h, d)) return false;
  final item = h.at(d)!;
  // A timing is structurally absent when its anchor can't happen today: an
  // axiom that isn't due or is off (an axiom's own axiom anchors never
  // resolve), or an item with no effective `done` today (R75).
  bool happens(AnchorRef a) => switch (a) {
    AxiomStartAnchor(:final axiomId) || AxiomEndAnchor(:final axiomId) =>
      item.kind != ItemKind.axiom &&
          !visited.contains(axiomId) &&
          all[axiomId]?.at(d)?.kind == ItemKind.axiom &&
          axiomExceptionOn(axiomId, d, events)?.kind != EventKind.axiomOff &&
          _due(all[axiomId]!, d, clock, events, all, weekStart, {
            ...visited,
            h.id,
          }),
    ItemDoneAnchor(:final itemId) =>
      events
          .forRef(ItemRef.item(itemId))
          .any((e) => e.kind == EventKind.done && e.mizanDay == d),
    _ => true,
  };
  bool resolves(TimeRef? t) => t is! AnchorOffsetRef || happens(t.anchor);
  bool present(Timing t) => switch (t) {
    AnytimeTiming() => true,
    FixedTiming(:final at) => resolves(at),
    WindowTiming(:final start, :final end) => resolves(start) && resolves(end),
    AfterEventTiming(:final anchor, :final deadline) =>
      happens(anchor) && resolves(deadline),
  };
  final byRule = switch (item.repeat) {
    // Open untimed tasks roll forward; the day they're done is still a due
    // day. A timed one (appointment) is due only on its date (R57).
    OnceRepeat(:final date)
        when item.kind == ItemKind.task &&
            item.timings.every((t) => t is AnytimeTiming) =>
      d.compareTo(date) >= 0 &&
          !events
              .forRef(ItemRef.item(h.id))
              .any(
                (e) => e.kind == EventKind.done && e.mizanDay.compareTo(d) < 0,
              ),
    OnceRepeat(:final date) => d == date,
    DailyRepeat() => true,
    WeekdaysRepeat(:final weekdays) => weekdays.contains(d.weekday),
    TimesPerRepeat(:final count, :final period) =>
      _creditedIn(
            creditedDays(h, events, clock),
            period == RepeatPeriod.week
                ? d.addDays(-((d.weekday - weekStart) % 7))
                : CivilDate(d.year, d.month, 1),
            d,
          ) <
          count,
    EveryNDaysRepeat(:final n) => item.startDate.daysUntil(d) % n == 0,
    MonthlyGregorianRepeat(:final day) =>
      d.day == math.min(day, DateTime.utc(d.year, d.month + 1, 0).day),
    MonthlyHijriRepeat(:final day) => _hijriDue(clock, d, day),
    LinkedRepeat(:final itemId) =>
      visited.add(h.id) &&
          all[itemId] != null &&
          _due(all[itemId]!, d, clock, events, all, weekStart, visited),
  };
  return byRule && item.timings.any(present);
}

/// The axiom's exception on [d]: its later effective `axiomOff` /
/// `axiomHoursChanged` that day, or null.
LogEvent? axiomExceptionOn(
  String axiomId,
  CivilDate d,
  EffectiveEvents events,
) => events
    .forRef(ItemRef.item(axiomId))
    .where(
      (e) =>
          e.mizanDay == d &&
          (e.kind == EventKind.axiomOff ||
              e.kind == EventKind.axiomHoursChanged),
    )
    .lastOrNull;

// Like Gregorian: a day past the month's length falls on its last day.
bool _hijriDue(DayClock clock, CivilDate d, int day) {
  final today = clock.hijriDaytime(d).day;
  return today == day ||
      (today < day && clock.hijriDaytime(d.addDays(1)).day == 1);
}

/// Credited days in [from, until).
int _creditedIn(Set<CivilDate> days, CivilDate from, CivilDate until) =>
    days.where((c) => c.compareTo(from) >= 0 && c.compareTo(until) < 0).length;

/// Whether [h] gets credit for Mizan day [d]; see [creditedDays].
bool creditedOn(
  ItemHistory h,
  CivilDate d,
  EffectiveEvents e,
  DayClock clock,
) => creditedDays(h, e, clock).contains(d);

/// Every Mizan day [h] gets credit for — the one credit rule: an effective
/// `done`; `partial`/`amountAdded` summing to the target of that day's
/// revision (any amount without one); or a make-up of a night item logged
/// between Fajr and Dhuhr the next morning (spec §6.9, Muslim 747).
Set<CivilDate> creditedDays(ItemHistory h, EffectiveEvents e, DayClock clock) {
  final days = <CivilDate>{};
  final sums = <CivilDate, double>{};
  for (final ev in e.forRef(ItemRef.item(h.id))) {
    final d = ev.mizanDay;
    switch (ev.kind) {
      case EventKind.done:
        days.add(d);
      case EventKind.partial || EventKind.amountAdded:
        sums[d] = (sums[d] ?? 0) + (ev.amount ?? 0);
      case EventKind.madeUp:
        final missed = d.addDays(-1);
        final item = h.at(missed);
        final p = clock.prayerDay(d).start;
        if (ev.payload['targetMizanDay'] == missed.toIso() &&
            item != null &&
            _night(item) &&
            !ev.occurredAtUtc.isBefore(p[PrayerId.fajr]!) &&
            ev.occurredAtUtc.isBefore(p[PrayerId.dhuhr]!)) {
          days.add(missed);
        }
      default:
        break;
    }
  }
  sums.forEach((d, sum) {
    final target = h.at(d)?.target;
    if (target == null ? sum > 0 : sum >= target) days.add(d);
  });
  return days;
}

const _isha = PrayerStartAnchor(PrayerId.isha);

/// Tagged `night`, or a timing that starts at Isha.
bool _night(Item i) =>
    i.tags.contains(kTagNight) ||
    i.timings.any(
      (t) => switch (t) {
        AfterEventTiming(anchor: _isha) ||
        WindowTiming(start: AnchorOffsetRef(anchor: _isha)) ||
        FixedTiming(at: AnchorOffsetRef(anchor: _isha)) => true,
        _ => false,
      },
    );
