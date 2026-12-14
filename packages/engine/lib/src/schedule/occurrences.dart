import 'package:timezone/timezone.dart' as tz;

import '../calendar/day_clock.dart';
import '../config.dart';
import '../core/civil_date.dart';
import '../model/anchor.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../model/timing.dart';
import 'axioms.dart';
import 'repeat_eval.dart';
import 'time_resolver.dart';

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
  final day = clock.mizanDayWindow(mizanDay);
  final axiomDay = axiomDayFor(
    mizanDay,
    axioms: items.where((h) => h.at(mizanDay)?.kind == ItemKind.axiom),
    clock: clock,
    events: events,
    coveredBySick: coveredBySick,
    weekStart: weekStart,
    travelling: travelling,
  );

  final r = TimeResolver(
    clock,
    mizanDay,
    travelling: travelling,
    axiomAnchor: (a) => switch (a) {
      AxiomStartAnchor(:final axiomId) => axiomDay.startOf(axiomId),
      AxiomEndAnchor(:final axiomId) => axiomDay.endOf(axiomId),
      _ => null,
    },
  );
  final resolve = r.resolve, anchored = r.anchored;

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
      case WindowTiming():
        final (s, e) = r.windowEnds(t);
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
        final w = p.fullWindow(anchor.prayer, travelling: travelling).end;
        final capped = w.isBefore(day.end) ? w : day.end;
        return ordered(s, s.isBefore(capped) ? capped : day.end);
    }
  }

  // "Just today": the latest effective `moved` on [key] gives the
  // occurrence a new own time (a fixed timing's time, else its start). The
  // span keeps its length; one open to the day's end stays open to it.
  (tz.TZDateTime, tz.TZDateTime) moved(
    String key,
    Item item,
    Timing t,
    (tz.TZDateTime, tz.TZDateTime) s,
  ) {
    final to = clockRefOf(
      events
          .forOccurrence(key)
          .where((e) => e.kind == EventKind.moved)
          .lastOrNull
          ?.payload['start'],
    );
    if (to == null) return s;
    final lead = t is FixedTiming ? item.reminderLead : null;
    final shift = clock
        .resolveClock(mizanDay, to)
        .difference(s.$1.add(lead ?? Duration.zero));
    final (start, end) = s;
    final e = end == day.end ? end : end.add(shift);
    return ordered(start.add(shift), e.isAfter(day.end) ? day.end : e) ?? s;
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
      if (fastTimingHeld(
        h,
        item,
        t,
        mizanDay,
        clock: clock,
        events: events,
        all: all,
        weekStart: weekStart,
      )) {
        continue;
      }
      final key = occurrenceKey(ref, mizanDay, i);
      final raw = span(item, t);
      if (t is! AnytimeTiming && raw == null) continue;
      final s = raw == null ? null : moved(key, item, t, raw);
      out.add(
        Occurrence(
          ref: ref,
          key: key,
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
