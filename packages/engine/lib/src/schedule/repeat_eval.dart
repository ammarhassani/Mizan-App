import 'dart:math' as math;

import '../calendar/day_clock.dart';
import '../core/civil_date.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../model/repeat.dart';

/// Whether [h] is due on Mizan day [d], judged by the revision in force on [d].
bool isDueOn(
  ItemHistory h,
  CivilDate d, {
  required DayClock clock,
  required EffectiveEvents events,
  required Map<String, ItemHistory> all,
  required int weekStart,
}) => _due(h, d, clock, events, all, weekStart, {});

bool _due(
  ItemHistory h,
  CivilDate d,
  DayClock clock,
  EffectiveEvents events,
  Map<String, ItemHistory> all,
  int weekStart,
  Set<String> visited,
) {
  final item = h.at(d);
  if (item == null ||
      item.archived ||
      item.mode == ItemMode.paused ||
      d.compareTo(item.startDate) < 0 ||
      (item.endDate != null && d.compareTo(item.endDate!) > 0)) {
    return false;
  }
  return switch (item.repeat) {
    // Open tasks roll forward; the day they're done is still a due day.
    OnceRepeat(:final date) when item.kind == ItemKind.task =>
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
      _creditedDays(
            h,
            period == RepeatPeriod.week
                ? d.addDays(-((d.weekday - weekStart) % 7))
                : CivilDate(d.year, d.month, 1),
            d,
            events,
          ) <
          count,
    EveryNDaysRepeat(:final n) => item.startDate.daysUntil(d) % n == 0,
    MonthlyGregorianRepeat(:final day) =>
      d.day == math.min(day, DateTime.utc(d.year, d.month + 1, 0).day),
    MonthlyHijriRepeat(:final day) => clock.hijriDaytime(d).day == day,
    LinkedRepeat(:final itemId) =>
      visited.add(h.id) &&
          all[itemId] != null &&
          _due(all[itemId]!, d, clock, events, all, weekStart, visited),
  };
}

/// Credited days in [from, until).
int _creditedDays(
  ItemHistory h,
  CivilDate from,
  CivilDate until,
  EffectiveEvents events,
) => Iterable.generate(
  from.daysUntil(until),
  from.addDays,
).where((day) => _credited(h, day, events)).length;

// ponytail: stand-in for Task 10's public creditedOn; switch to it there.
bool _credited(ItemHistory h, CivilDate day, EffectiveEvents events) {
  var sum = 0.0;
  for (final e in events.forRef(ItemRef.item(h.id))) {
    if (e.mizanDay != day) continue;
    if (e.kind == EventKind.done || e.kind == EventKind.madeUp) return true;
    if (e.kind == EventKind.partial || e.kind == EventKind.amountAdded) {
      sum += e.amount ?? 0;
    }
  }
  final target = h.at(day)?.target;
  return target == null ? sum > 0 : sum >= target;
}
