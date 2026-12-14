import 'package:timezone/timezone.dart' as tz;

import '../calendar/day_clock.dart';
import '../config.dart';
import '../core/civil_date.dart';
import '../model/anchor.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../model/timing.dart';
import '../prayer/prayer_day.dart';
import 'axioms.dart';
import 'repeat_eval.dart';

/// One concrete instance of an item's timing on a Mizan day.
final class Occurrence {
  final ItemRef ref;
  final String key;
  final int index;
  final Timing timing;
  final tz.TZDateTime? start, end;
  final AnytimePeriod? anytime;
  final bool triggered;

  const Occurrence({
    required this.ref,
    required this.key,
    required this.index,
    required this.timing,
    this.start,
    this.end,
    this.anytime,
    this.triggered = false,
  });

  @override
  bool operator ==(Object other) =>
      other is Occurrence &&
      other.ref == ref &&
      other.key == key &&
      other.index == index &&
      other.timing == timing &&
      other.start == start &&
      other.end == end &&
      other.anytime == anytime &&
      other.triggered == triggered;
  @override
  int get hashCode =>
      Object.hash(ref, key, index, timing, start, end, anytime, triggered);
  @override
  String toString() =>
      'Occurrence($key, ${anytime?.name ?? '$start..$end'}'
      '${triggered ? ', triggered' : ''})';
}

/// Concrete occurrences of every due, non-axiom item on [mizanDay],
/// ordered by item ref then timing index.
List<Occurrence> expandOccurrences(
  CivilDate mizanDay, {
  required Iterable<ItemHistory> items,
  required DayClock clock,
  required EffectiveEvents events,
  required int weekStart,
  bool travelling = false,
  Set<String> coveredBySick = const {},
}) {
  final all = {for (final h in items) h.id: h};
  final pd = clock.prayerDay(mizanDay);
  final next = clock.prayerDay(mizanDay.addDays(1));
  final day = clock.mizanDayWindow(mizanDay);
  final axiomDay = axiomDayFor(
    mizanDay,
    axioms: items.where((h) => h.at(mizanDay)?.kind == ItemKind.axiom),
    clock: clock,
    events: events,
    coveredBySick: coveredBySick,
    weekStart: weekStart,
  );

  tz.TZDateTime? anchorAt(AnchorRef a, PrayerDay p) => switch (a) {
    PrayerStartAnchor(:final prayer) => p.start[prayer],
    PrayerEndAnchor(:final prayer) =>
      p.window(prayer, travelling: travelling).end,
    SunriseAnchor() => p.sunrise,
    AxiomStartAnchor(:final axiomId) => axiomDay.startOf(axiomId),
    AxiomEndAnchor(:final axiomId) => axiomDay.endOf(axiomId),
    // Only valid as an AfterEvent anchor, handled there.
    ItemDoneAnchor() => null,
  };

  // Before the Mizan day starts means the coming prayer day
  // (suhoor "Fajr - 30" is the next Fajr), with the prayer day used.
  (tz.TZDateTime, PrayerDay)? anchored(AnchorRef a, Duration offset) {
    final t = anchorAt(a, pd)?.add(offset);
    if (t == null) return null;
    if (!t.isBefore(day.start)) return (t, pd);
    return (anchorAt(a, next)!.add(offset), next);
  }

  tz.TZDateTime? resolve(TimeRef r) => switch (r) {
    ClockRef() => clock.resolveClock(mizanDay, r),
    AnchorOffsetRef(:final anchor, :final offset) => anchored(
      anchor,
      offset,
    )?.$1,
  };

  tz.TZDateTime? firstDone(String itemId) {
    final e = events
        .forRef(ItemRef.item(itemId))
        .where((e) => e.kind == EventKind.done && e.mizanDay == mizanDay)
        .firstOrNull;
    return e == null
        ? null
        : tz.TZDateTime.from(e.occurredAtUtc, clock.loc.zone);
  }

  // Timed spans with end <= start are dropped.
  (tz.TZDateTime, tz.TZDateTime)? ordered(tz.TZDateTime? s, tz.TZDateTime? e) =>
      s != null && e != null && e.isAfter(s) ? (s, e) : null;

  (tz.TZDateTime, tz.TZDateTime)? span(Item item, Timing t) {
    switch (t) {
      case AnytimeTiming():
        return null;
      case FixedTiming(:final at, :final duration):
        final a = resolve(at);
        if (a == null) return null;
        return ordered(
          a.subtract(item.reminderLead ?? Duration.zero),
          duration != null
              ? a.add(duration)
              : item.critical
              ? day.end
              : a.add(kFixedGrace),
        );
      case WindowTiming(:final start, :final end):
        final s = resolve(start);
        var e = resolve(end);
        // An anchored end at or before the start is the next one (Isha -> Fajr).
        if (s != null && e != null && !e.isAfter(s) && end is AnchorOffsetRef) {
          e = anchorAt(end.anchor, next)?.add(end.offset);
        }
        return ordered(s, e);
      case AfterEventTiming(:final anchor, :final offset, :final deadline):
        final end = deadline != null ? resolve(deadline) : day.end;
        if (anchor is ItemDoneAnchor) {
          return ordered(firstDone(anchor.itemId)?.add(offset), end);
        }
        final a = anchored(anchor, offset);
        if (a == null) return null;
        final (s, p) = a;
        if (deadline != null || anchor is! PrayerStartAnchor) {
          return ordered(s, end);
        }
        // The prayer's window end, capped at day end; once past it
        // ("Maghrib + 90" = Isha) open until day end.
        final w = p.window(anchor.prayer, travelling: travelling).end;
        final capped = w.isBefore(day.end) ? w : day.end;
        return ordered(s, s.isBefore(capped) ? capped : day.end);
    }
  }

  final out = <Occurrence>[];
  for (final h in items) {
    final item = h.at(mizanDay);
    if (item == null ||
        item.kind == ItemKind.axiom ||
        !isDueOn(
          h,
          mizanDay,
          clock: clock,
          events: events,
          all: all,
          weekStart: weekStart,
        )) {
      continue;
    }
    final ref = ItemRef.item(h.id);
    for (final (i, t) in item.timings.indexed) {
      final s = span(item, t);
      if (t is! AnytimeTiming && s == null) continue;
      out.add(
        Occurrence(
          ref: ref,
          key: occurrenceKey(ref, mizanDay, i),
          index: i,
          timing: t,
          start: s?.$1,
          end: s?.$2,
          anytime: t is AnytimeTiming ? t.period : null,
          triggered: t is AfterEventTiming && t.anchor is ItemDoneAnchor,
        ),
      );
    }
  }
  return out..sort((a, b) {
    final c = a.ref.key.compareTo(b.ref.key);
    return c != 0 ? c : a.index - b.index;
  });
}
