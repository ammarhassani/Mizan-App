import 'package:timezone/timezone.dart' as tz;

import '../calendar/day_clock.dart';
import '../core/civil_date.dart';
import '../core/time_window.dart';
import '../model/anchor.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../model/timing.dart';
import '../prayer/prayer_day.dart';
import 'repeat_eval.dart';

final class AxiomSegment {
  final String axiomId;
  final TimeWindow window;
  const AxiomSegment(this.axiomId, this.window);
}

final class PrayerBreak {
  final String axiomId;
  final PrayerId prayer;
  final TimeWindow window;
  const PrayerBreak(this.axiomId, this.prayer, this.window);
}

/// A Mizan day's axiom segments (blocks minus prayer breaks) and breaks.
final class AxiomDay {
  final List<AxiomSegment> segments;
  final List<PrayerBreak> breaks;
  final Map<String, tz.TZDateTime> _starts, _ends;

  AxiomDay._(this.segments, this.breaks, this._starts, this._ends);

  AxiomSegment? segmentAt(tz.TZDateTime t) =>
      segments.where((s) => s.window.contains(t)).firstOrNull;
  PrayerBreak? breakAt(tz.TZDateTime t) =>
      breaks.where((b) => b.window.contains(t)).firstOrNull;

  /// First block start / last block end today (a break reaching the end
  /// doesn't move it); null with no block.
  tz.TZDateTime? startOf(String axiomId) => _starts[axiomId];
  tz.TZDateTime? endOf(String axiomId) => _ends[axiomId];
}

AxiomDay axiomDayFor(
  CivilDate mizanDay, {
  required Iterable<ItemHistory> axioms,
  required DayClock clock,
  required EffectiveEvents events,
  required Set<String> coveredBySick,
  int weekStart = DateTime.saturday,
}) {
  final all = {for (final h in axioms) h.id: h};
  final pd = clock.prayerDay(mizanDay);
  final next = clock.prayerDay(mizanDay.addDays(1));
  final dayStart = clock.mizanDayWindow(mizanDay).start;

  // Axioms anchored to another axiom are unsupported (null).
  tz.TZDateTime? anchorAt(AnchorRef a, PrayerDay p) => switch (a) {
    PrayerStartAnchor(:final prayer) => p.start[prayer],
    PrayerEndAnchor(:final prayer) => p.window(prayer).end,
    SunriseAnchor() => p.sunrise,
    _ => null,
  };

  tz.TZDateTime? resolve(TimeRef r) => switch (r) {
    ClockRef() => clock.resolveClock(mizanDay, r),
    AnchorOffsetRef(:final anchor, :final offset) => () {
      final t = anchorAt(anchor, pd)?.add(offset);
      if (t == null || !t.isBefore(dayStart)) return t;
      return anchorAt(anchor, next)?.add(offset);
    }(),
  };

  final prayers = <(PrayerId, tz.TZDateTime)>[
    for (final p in PrayerId.values) (p, pd.start[p]!),
    (PrayerId.fajr, pd.nextFajr),
  ];

  final segments = <AxiomSegment>[], breaks = <PrayerBreak>[];
  final starts = <String, tz.TZDateTime>{}, ends = <String, tz.TZDateTime>{};

  for (final h in axioms) {
    final item = h.at(mizanDay);
    if (item == null ||
        item.kind != ItemKind.axiom ||
        coveredBySick.contains(h.id) ||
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

    // Exceptions on this day; the later effective event wins.
    final ex = events
        .forRef(ItemRef.item(h.id))
        .where(
          (e) =>
              e.mizanDay == mizanDay &&
              (e.kind == EventKind.axiomOff ||
                  e.kind == EventKind.axiomHoursChanged),
        )
        .lastOrNull;
    if (ex?.kind == EventKind.axiomOff) continue;

    final blocks = <(tz.TZDateTime, tz.TZDateTime)>[];
    if (ex != null) {
      ClockRef? hm(Object? v) {
        final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch('$v');
        return m == null ? null : ClockRef(int.parse(m[1]!), int.parse(m[2]!));
      }

      final s = hm(ex.payload['start']), e = hm(ex.payload['end']);
      if (s != null && e != null) {
        blocks.add((
          clock.resolveClock(mizanDay, s),
          clock.resolveClock(mizanDay, e),
        ));
      }
    } else {
      for (final t in item.timings) {
        switch (t) {
          case WindowTiming(:final start, :final end):
            var s = resolve(start), e = resolve(end);
            if (s != null &&
                e != null &&
                !e.isAfter(s) &&
                end is AnchorOffsetRef) {
              e = anchorAt(end.anchor, next)?.add(end.offset);
            }
            if (s != null && e != null) blocks.add((s, e));
          case FixedTiming(:final at, :final duration) when duration != null:
            final s = resolve(at);
            if (s != null) blocks.add((s, s.add(duration)));
          default:
        }
      }
    }

    final breakAt = item.details['breakAt'];
    for (final (bs, be) in blocks) {
      if (!be.isAfter(bs)) continue;
      final block = TimeWindow(bs, be);
      starts[h.id] = starts[h.id] == null || bs.isBefore(starts[h.id]!)
          ? bs
          : starts[h.id]!;
      ends[h.id] = ends[h.id] == null || be.isAfter(ends[h.id]!)
          ? be
          : ends[h.id]!;

      final cuts = <PrayerBreak>[];
      for (final (p, ps) in prayers) {
        if (!block.contains(ps)) continue;
        var t = ps;
        final cfg = breakAt is Map ? breakAt[p.name] : null;
        if (cfg is String) {
          final m = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(cfg);
          if (m != null) {
            final c = clock.resolveClock(
              mizanDay,
              ClockRef(int.parse(m[1]!), int.parse(m[2]!)),
            );
            final w = p == PrayerId.fajr && ps == pd.nextFajr
                ? TimeWindow(pd.nextFajr, next.sunrise)
                : pd.window(p);
            if (w.contains(c) && block.contains(c)) t = c;
          }
        }
        final mins = clock.settings.breakMinutes[p] ?? 0;
        final end = t.add(Duration(minutes: mins));
        cuts.add(
          PrayerBreak(h.id, p, TimeWindow(t, end.isAfter(be) ? be : end)),
        );
      }
      cuts.sort((a, b) => a.window.start.compareTo(b.window.start));
      breaks.addAll(cuts);

      var cursor = bs;
      for (final c in cuts) {
        if (c.window.start.isAfter(cursor)) {
          segments.add(AxiomSegment(h.id, TimeWindow(cursor, c.window.start)));
        }
        if (c.window.end.isAfter(cursor)) cursor = c.window.end;
      }
      if (be.isAfter(cursor)) {
        segments.add(AxiomSegment(h.id, TimeWindow(cursor, be)));
      }
    }
  }

  int byStart(TimeWindow a, TimeWindow b) => a.start.compareTo(b.start);
  segments.sort((a, b) => byStart(a.window, b.window));
  breaks.sort((a, b) => byStart(a.window, b.window));
  return AxiomDay._(segments, breaks, starts, ends);
}
