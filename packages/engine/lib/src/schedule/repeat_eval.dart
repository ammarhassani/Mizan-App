import 'dart:math' as math;

import '../calendar/day_clock.dart';
import '../core/civil_date.dart';
import '../core/hijri.dart';
import '../model/anchor.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../model/repeat.dart';
import '../model/timing.dart';
import '../seasons/season_cards.dart' show fastForbidden;
import 'time_resolver.dart';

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
  Set<String> visited, {
  bool friday = true,
}) {
  if (!isLiveOn(h, d)) return false;
  final item = h.at(d)!;
  bool present(Timing t) => _present(
    h,
    item,
    t,
    d,
    clock,
    events,
    all,
    weekStart,
    visited,
    friday: friday,
  );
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
                ? weekStartOf(d, weekStart)
                : CivilDate(d.year, d.month, 1),
            d,
          ) <
          count,
    EveryNDaysRepeat(:final n) => item.startDate.daysUntil(d) % n == 0,
    MonthlyGregorianRepeat(:final day) =>
      d.day == math.min(day, DateTime.utc(d.year, d.month + 1, 0).day),
    MonthlyHijriRepeat(:final days) => days.any(
      (day) => _hijriDue(clock, d, day),
    ),
    LinkedRepeat(:final itemId) =>
      visited.add(h.id) &&
          all[itemId] != null &&
          _due(
            all[itemId]!,
            d,
            clock,
            events,
            all,
            weekStart,
            visited,
            friday: friday,
          ),
  };
  return byRule && item.timings.any(present);
}

/// The effective `done`s that close untimed task [h]'s occurrence open on
/// [day]: a one-off's, any; a recurring one's, those since its latest due
/// day on or before [day] (a year back at most), so a Done closes only that
/// occurrence and the task comes back on its next due day.
Iterable<LogEvent> taskDones(
  ItemHistory h,
  CivilDate day, {
  required DayClock clock,
  required EffectiveEvents events,
  required Map<String, ItemHistory> all,
  required int weekStart,
}) {
  final item = h.at(day);
  final dones = events
      .forRef(ItemRef.item(h.id))
      .where((e) => e.kind == EventKind.done);
  if (item == null || item.repeat is OnceRepeat) return dones;
  var since = item.startDate;
  // ponytail: looks back a year at most for the last due day; a rarer
  // repeat counts every done since its start.
  for (
    var d = day, i = 0;
    i < 366 && d.compareTo(item.startDate) >= 0;
    d = d.addDays(-1), i++
  ) {
    if (isDueOn(
      h,
      d,
      clock: clock,
      events: events,
      all: all,
      weekStart: weekStart,
    )) {
      since = d;
      break;
    }
  }
  return dones.where((e) => e.mizanDay.compareTo(since) >= 0);
}

/// Whether [e] completes its item for an [ItemDoneAnchor]: a `done`, or a
/// dose's `taken` (R9).
bool anchorDone(LogEvent e) =>
    e.kind == EventKind.done || e.kind == EventKind.taken;

/// Whether timing [t] of [item] ([h] on [d]) happens on [d]. It is
/// structurally absent when its anchor can't happen today: an axiom that
/// isn't due or is off (an axiom's own axiom anchors never resolve), an item
/// not done today ([anchorDone], R75), or a window whose ends cross today
/// (far north, [TimeResolver.crossed]); or a fast guard holds it ([_held]).
/// With [history] false only the date guards apply: the credit rule reads
/// this, and the other guards read the credit rule.
bool _present(
  ItemHistory h,
  Item item,
  Timing t,
  CivilDate d,
  DayClock clock,
  EffectiveEvents events,
  Map<String, ItemHistory> all,
  int weekStart,
  Set<String> visited, {
  bool friday = true,
  bool history = true,
}) {
  bool happens(AnchorRef a) => switch (a) {
    AxiomStartAnchor(:final axiomId) || AxiomEndAnchor(:final axiomId) =>
      item.kind != ItemKind.axiom &&
          !visited.contains(axiomId) &&
          all[axiomId]?.at(d)?.kind == ItemKind.axiom &&
          axiomExceptionOn(axiomId, d, events)?.kind != EventKind.axiomOff &&
          _due(all[axiomId]!, d, clock, events, all, weekStart, {
            ...visited,
            h.id,
          }, friday: friday),
    ItemDoneAnchor(:final itemId) =>
      events
          .forRef(ItemRef.item(itemId))
          .any((e) => anchorDone(e) && e.mizanDay == d),
    _ => true,
  };
  bool resolves(TimeRef? t) => t is! AnchorOffsetRef || happens(t.anchor);
  return switch (t) {
        AnytimeTiming() => true,
        FixedTiming(:final at) => resolves(at),
        WindowTiming(:final start, :final end) =>
          resolves(start) &&
              resolves(end) &&
              !TimeResolver(clock, d).crossed(t),
        AfterEventTiming(:final anchor, :final deadline) =>
          happens(anchor) && resolves(deadline),
      } &&
      !_held(
        h,
        item,
        t,
        d,
        clock,
        events,
        friday ? all : null,
        weekStart,
        history: history,
      );
}

/// Whether timing [t] of [item] on Mizan day [d] serves a held-back fast,
/// so that timing is absent today (a non-`fast` item: never). A fast is
/// held on Eid and Tashriq (Bukhari 1990, Muslim 1141); a voluntary one
/// from 16 Sha'ban for one who does not already keep it (D5) and in Ramadan,
/// whose fast is the obligatory one, and on a lone Friday ([_loneFriday]);
/// a [kTagRamadan] one outside Ramadan. Each timing is judged alone, so
/// suhoor and iftar in one item keep the last iftar of Ramadan.
bool fastTimingHeld(
  ItemHistory h,
  Item item,
  Timing t,
  CivilDate d, {
  required DayClock clock,
  required EffectiveEvents events,
  required Map<String, ItemHistory> all,
  required int weekStart,
}) => _held(h, item, t, d, clock, events, all, weekStart);

/// [fastTimingHeld]; with no [all] (judging a neighbour of a Friday) the
/// lone-Friday rule is skipped, so it never recurses. With [history] false
/// only the date guards apply (Eid, Tashriq, Ramadan): Sha'ban and Friday
/// read the user's fasts.
bool _held(
  ItemHistory h,
  Item item,
  Timing t,
  CivilDate d,
  DayClock clock,
  EffectiveEvents events,
  Map<String, ItemHistory>? all,
  int weekStart, {
  bool history = true,
}) {
  if (!item.tags.contains(kTagFast)) return false;
  final f = _served(t, d, clock);
  final hj = clock.hijriDaytime(f);
  final voluntary = item.habitClass == HabitClass.worshipVoluntary;
  return fastForbidden(hj) ||
      (voluntary && history && _shabanHeld(h, f, hj, events, clock)) ||
      (item.tags.contains(kTagRamadan)
          ? !hj.isRamadan
          : voluntary &&
                (hj.isRamadan ||
                    (history &&
                        all != null &&
                        !_dawud(item) &&
                        _loneFriday(f, hj, clock, events, all, weekStart))));
}

/// Dawud's fast, a day on and a day off: its Friday is not singled out
/// (R4; Ibn Uthaymeen, Nur 'ala ad-Darb tape 178).
bool _dawud(Item item) => switch (item.repeat) {
  EveryNDaysRepeat(:final n) => n == 2,
  _ => false,
};

/// Bukhari 1985: no voluntary fast on Friday [f] alone. It stands when the
/// user keeps a fast the day before or after: a `fast` item due then, or,
/// for an "n a week" one, done then. It also stands when the Friday is a
/// fast kept for its date: Arafah or Ashura (Ibn Baz, fatwas 14274 and
/// 22106), or a White Day (Muslim 1144, fatwa 11925; flagged for scholar
/// review). Dawud's fast is exempt ([_dawud]).
bool _loneFriday(
  CivilDate f,
  HijriDate hj,
  DayClock clock,
  EffectiveEvents events,
  Map<String, ItemHistory> all,
  int weekStart,
) {
  if (f.weekday != DateTime.friday ||
      (hj.day >= 13 && hj.day <= 15) ||
      (hj.month == 12 && hj.day == 9) ||
      (hj.month == 1 && hj.day == 10)) {
    return false;
  }
  bool keeps(CivilDate x) => all.values.any((g) {
    final i = g.at(x);
    if (i == null || !i.tags.contains(kTagFast)) return false;
    return i.repeat is TimesPerRepeat
        ? creditedOn(g, x, events, clock)
        : _due(g, x, clock, events, all, weekStart, {}, friday: false);
  });
  return !keeps(f.addDays(-1)) && !keeps(f.addDays(1));
}

/// The day whose fast timing [t] on Mizan day [d] serves: the next day's
/// when its start wraps past the day's end into the next Fajr's night
/// (suhoor: "Fajr − 30" is the next Fajr − 30, R19), wherever civil
/// midnight falls (R17), or starts in the night's second half, from
/// [PrayerDay.midnight] (a custom "Isha + 5 h" suhoor); otherwise [d]'s.
CivilDate _served(Timing t, CivilDate d, DayClock clock) {
  final start = switch (t) {
    AnytimeTiming() => null,
    FixedTiming(:final at) => at,
    WindowTiming(:final start) => start,
    AfterEventTiming(:final anchor, :final offset) => AnchorOffsetRef(
      anchor,
      offset,
    ),
  };
  if (start == null) return d;
  final r = TimeResolver(clock, d);
  final at = r.resolve(start);
  final wraps = switch (start) {
    // A clock time before the day's Fajr resolves on the next civil day.
    ClockRef() => at != null && at.day != d.day,
    AnchorOffsetRef(:final anchor, :final offset) => identical(
      r.anchored(anchor, offset)?.$2,
      r.next,
    ),
  };
  return wraps || (at != null && !at.isBefore(r.pd.midnight))
      ? d.addDays(1)
      : d;
}

/// D5: from 16 Sha'ban, only if [h] was credited on at least 2 of the 28
/// Mizan days before it (Ibn Baz, Majmu' 15/384 and fatwa 16823).
bool _shabanHeld(
  ItemHistory h,
  CivilDate f,
  HijriDate hj,
  EffectiveEvents events,
  DayClock clock,
) {
  if (hj.month != 8 || hj.day < 16) return false;
  final mid = f.addDays(16 - hj.day);
  return _creditedIn(creditedDays(h, events, clock), mid.addDays(-28), mid) < 2;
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

/// A counted day stops prompting (spec §6.7): a habit credited on [d], or
/// a non-critical intake with a target whose amounts reach it (R18).
/// Critical intake closes only by its own answers.
bool countedOn(ItemHistory h, CivilDate d, EffectiveEvents e, DayClock clock) {
  final item = h.at(d);
  return item != null &&
      (item.kind == ItemKind.habit ||
          item.kind == ItemKind.intake &&
              !item.critical &&
              item.target != null) &&
      creditedOn(h, d, e, clock);
}

/// Every Mizan day [h] gets credit for — the one credit rule: an effective
/// `done`; `partial`/`amountAdded` summing to the target of that day's
/// revision (any amount without one); or a make-up of a night item logged
/// between Fajr and Dhuhr the next morning (spec §6.9, Muslim 747).
///
/// A revision with several timings (R5) is credited only when every
/// occurrence happening that day has its own `done` or `madeUp`, or, with
/// a target, when the amounts logged (a `done`'s too) reach it.
/// ponytail: "happening" here sees no other item, so a timing anchored on
/// an axiom is not required; pass the items if that matters.
Set<CivilDate> creditedDays(ItemHistory h, EffectiveEvents e, DayClock clock) {
  final days = <CivilDate>{};
  final sums = <CivilDate, double>{};
  final keys = <String>{}, several = <CivilDate>{};
  bool many(CivilDate d) => (h.at(d)?.timings.length ?? 0) > 1;
  for (final ev in e.forRef(ItemRef.item(h.id))) {
    final d = ev.mizanDay;
    if (many(d) &&
        ev.occurrenceKey != null &&
        (ev.kind == EventKind.done || ev.kind == EventKind.madeUp)) {
      keys.add(ev.occurrenceKey!);
      several.add(d);
    }
    switch (ev.kind) {
      case EventKind.done when many(d):
        if (ev.amount != null) sums[d] = (sums[d] ?? 0) + ev.amount!;
      case EventKind.done:
        days.add(d);
      case EventKind.partial || EventKind.amountAdded:
        sums[d] = (sums[d] ?? 0) + (ev.amount ?? 0);
      case EventKind.madeUp:
        final missed = d.addDays(-1);
        if (ev.payload['targetMizanDay'] == missed.toIso() &&
            makeUpOpen(h, missed, ev.occurredAtUtc, clock)) {
          days.add(missed);
        }
      default:
        break;
    }
  }
  sums.forEach((d, sum) {
    final target = h.at(d)?.target;
    if (target == null ? sum > 0 && !many(d) : sum >= target) days.add(d);
  });
  for (final d in several) {
    final item = h.at(d)!;
    final ref = ItemRef.item(h.id);
    if (item.timings.indexed.every(
      (x) =>
          keys.contains(occurrenceKey(ref, d, x.$1)) ||
          !_present(
            h,
            item,
            x.$2,
            d,
            clock,
            e,
            {h.id: h},
            DateTime.monday,
            {},
            history: false,
          ),
    )) {
      days.add(d);
    }
  }
  return days;
}

/// Whether [h]'s night [missed] can be made up at [at]: it was a night wird
/// that night, tagged [kTagNight] (qiyam, witr; an Isha timing alone, as
/// bedtime or Isha's Sunnah, is not one), and [at] is between Fajr and
/// Dhuhr the next morning (spec §6.9, Muslim 747).
bool makeUpOpen(ItemHistory h, CivilDate missed, DateTime at, DayClock clock) {
  final p = clock.prayerDay(missed.addDays(1)).start;
  return h.at(missed)?.tags.contains(kTagNight) == true &&
      !at.isBefore(p[PrayerId.fajr]!) &&
      at.isBefore(p[PrayerId.dhuhr]!);
}
