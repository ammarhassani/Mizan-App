import 'dart:collection';
import 'dart:math' as math;

import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../strings.dart';
import '../tokens.dart';

/// Sizes on the timeline, from the tokens; room grows with the text scale
/// [k] so large type never overlaps.
class DayMetrics {
  DayMetrics(MizanTokens t, double k)
    : rowH = math.max(48.0, t.body.size * t.body.arabicHeight * k + t.space(3)),
      ruleH = t.title.size * t.title.arabicHeight * k + t.space(4),
      minorH = t.label.size * t.label.arabicHeight * k + t.space(3),
      gutter = t.label.size * 3.6 * k + t.space(2),
      lane = t.space(5),
      spanW = t.space(2),
      part = t.space(4),
      pad = t.space(3),
      minGap = t.space(2),
      perMinute = t.density.factor;

  /// Heights: a row, a prayer rule, a quiet rule.
  final double rowH, ruleH, minorH;

  /// Widths: time gutter, axis lane, one span lane.
  final double gutter, lane, spanW;

  /// How far a block's halves part for a running break.
  final double part;
  final double pad, minGap, perMinute;
}

/// A rule across the day, centred on [y]: a prayer, or a quiet marker
/// ([text]: sunrise, midnight). On an excused day a prayer is [neutral]:
/// time and hairline only (spec §6.9.1, red line 10).
class LaidRule {
  LaidRule(
    this.at,
    this.height, {
    this.prayer,
    this.text,
    this.note,
    this.neutral = false,
    this.next = false,
  });
  final tz.TZDateTime at;
  final double height;
  late final double y;
  final PrayerId? prayer;
  final String? text, note;
  final bool neutral;

  /// Next Fajr, where the day ends.
  final bool next;
}

/// One thing at its own time; [words] is its timing for the sheet. A span
/// hangs from the row's middle down to [spanBottom], in lane [lane].
class LaidRow {
  const LaidRow({
    required this.id,
    required this.at,
    required this.kind,
    required this.name,
    required this.words,
    required this.top,
    required this.showTime,
    this.trailing,
    this.done = false,
    this.lane = 0,
    this.spanBottom,
  });
  final Object id;
  final tz.TZDateTime at;
  final MizanKind kind;
  final String name, words;
  final double top;
  final bool showTime, done;
  final String? trailing;
  final int lane;
  final double? spanBottom;
}

/// An axiom block at rest, and the breaks either side that part it.
class LaidBlock {
  const LaidBlock(
    this.window,
    this.top,
    this.bottom, {
    this.breakBefore,
    this.breakAfter,
  });
  final TimeWindow window;
  final double top, bottom;
  final TimeWindow? breakBefore, breakAfter;
}

/// The day drawn from the engine, before `now` is known.
class DayLayout {
  const DayLayout({
    required this.day,
    required this.height,
    required this.inset,
    required this.rules,
    required this.rows,
    required this.blocks,
    required this.y,
  });
  final TimeWindow day;
  final double height;

  /// Room the span lanes take before each row's mark.
  final double inset;
  final List<LaidRule> rules;
  final List<LaidRow> rows;
  final List<LaidBlock> blocks;

  /// Where any instant of the day falls.
  final double Function(DateTime) y;
}

class _Row {
  _Row(this.id, this.at, this.kind, this.name, this.words, {this.until});
  final Object id;
  final tz.TZDateTime at;
  final MizanKind kind;
  final String name, words;
  final tz.TZDateTime? until;
  String? trailing;
  bool done = false;
}

/// One instant: a rule centred on it, then the rows that start then.
class _Knot {
  double half = 0;
  final rows = <_Row>[];
}

const _done = {EventKind.done, EventKind.taken};

/// Lays out the Mizan day of [ctx], Fajr to next Fajr (spec §6.3), from the
/// same engine inputs the Now queue uses. Pure: no widgets, no `now`.
///
/// Time maps to height piecewise: [DayMetrics.perMinute] a minute, but each
/// instant gets the room its rule and rows need, and a time between two
/// instants falls in the free space after the first one's rows.
DayLayout layout(
  DayContext ctx, {
  required S s,
  required DayMetrics m,
  required bool travelling,
}) {
  final clock = ctx.clock, today = ctx.mizanDay, events = ctx.events;
  final pd = clock.prayerDay(today), day = clock.mizanDayWindow(today);
  int min(DateTime x) => x.difference(day.start).inMinutes;

  final histories = ctx.items.values;
  final periods = statePeriodsFrom(events);
  final sick = sickAxiomIds(today, histories, periods, clock);
  final weekStart = clock.settings.weekStart;
  final axioms = axiomDayFor(
    today,
    axioms: histories.where((h) => h.at(today)?.kind == ItemKind.axiom),
    clock: clock,
    events: events,
    coveredBySick: sick,
    weekStart: weekStart,
    travelling: travelling,
  );
  String name(String id) => s.item(id, ctx.items[id]?.at(today)?.name ?? id);
  String anchor(AnchorRef a) => switch (a) {
    PrayerStartAnchor(:final prayer) ||
    PrayerEndAnchor(:final prayer) => s.prayer(prayer),
    SunriseAnchor() => s.sunrise,
    AxiomStartAnchor(:final axiomId) ||
    AxiomEndAnchor(:final axiomId) => name(axiomId),
    ItemDoneAnchor(:final itemId) => name(itemId),
  };
  // "until Maghrib" / "until Fajr" when an end is a prayer, else the time.
  String until(tz.TZDateTime end) {
    final p = pd.nextFajr.isAtSameMomentAs(end)
        ? PrayerId.fajr
        : PrayerId.values
              .where((p) => pd.start[p]!.isAtSameMomentAs(end))
              .firstOrNull;
    return p == null ? s.until(end) : s.untilPrayer(p);
  }

  final knots = SplayTreeMap<int, _Knot>();
  _Knot at(tz.TZDateTime x) => knots.putIfAbsent(min(x), _Knot.new);

  // The spine. An excused day keeps the times as neutral anchors: no
  // accent, no name, no break note, and no reason anywhere.
  bool excused(PrayerId p, CivilDate d) =>
      coverageForPrayer(p, d, periods, clock) == Coverage.hidden;
  final next = today.addDays(1);
  final midnight = tz.TZDateTime(
    clock.loc.zone,
    next.year,
    next.month,
    next.day,
  );
  String? breakNote(PrayerId p) => axioms.breaks
      .where(
        (b) =>
            b.prayer == p &&
            pd.window(p, travelling: travelling).contains(b.window.start),
      )
      .map((b) => s.breakUntil(b.window.end))
      .firstOrNull;
  LaidRule prayer(
    tz.TZDateTime t,
    PrayerId p,
    CivilDate d, {
    bool next = false,
  }) => excused(p, d)
      ? LaidRule(t, m.minorH, prayer: p, neutral: true, next: next)
      : LaidRule(
          t,
          m.ruleH,
          prayer: p,
          note: next ? null : breakNote(p),
          next: next,
        );
  final rules = [
    for (final p in PrayerId.values) prayer(pd.start[p]!, p, today),
    prayer(pd.nextFajr, PrayerId.fajr, next, next: true),
    LaidRule(pd.sunrise, m.minorH, text: s.sunrise),
    // The night is the end of this day, not the start of tomorrow.
    if (day.contains(midnight))
      LaidRule(midnight, m.minorH, text: s.stillDay(today)),
  ];
  for (final r in rules) {
    final knot = at(r.at);
    knot.half = math.max(knot.half, r.height / 2);
  }

  // Axiom segments: a row at each start; a block to each end.
  final segments = [
    for (final seg in axioms.segments)
      if (day.contains(seg.window.start))
        (seg, seg.window.end.isAfter(day.end) ? day.end : seg.window.end),
  ];
  for (final (seg, end) in segments) {
    final id = seg.axiomId;
    at(end);
    at(seg.window.start).rows.add(
      _Row(
        seg.window,
        seg.window.start,
        MizanKind.axiom,
        name(id),
        s.fromTo(axioms.startOf(id)!, axioms.endOf(id)!),
      )..trailing = until(end),
    );
  }

  for (final o in expandOccurrences(
    today,
    items: histories,
    clock: clock,
    events: events,
    weekStart: weekStart,
    travelling: travelling,
    coveredBySick: sick,
  )) {
    final item = ctx.items[o.ref.id]!.at(today)!;
    final (start, end, timing) = (o.start, o.end, o.timing);
    if (start == null ||
        end == null ||
        coverageForItem(
              item,
              today,
              periods,
              clock,
              quranInExcused: clock.settings.quranInExcused,
            ) ==
            Coverage.hidden) {
      continue; // anytime: the tray
    }
    // The item's own time: the engine starts a fixed item early by its
    // reminder lead and, with no duration, ends it late by grace.
    final own = timing is FixedTiming
        ? start.add(item.reminderLead ?? Duration.zero)
        : start;
    if (!day.contains(own)) {
      assert(false, '${o.key} at $own is outside its Mizan day $day');
      continue;
    }
    final span =
        end.isBefore(day.end) &&
        (timing is! FixedTiming || timing.duration != null);
    final kind = switch (item.kind) {
      ItemKind.task => MizanKind.task,
      ItemKind.habit => MizanKind.habit,
      _ => MizanKind.intake,
    };
    final words = switch (timing) {
      FixedTiming(:final duration) => s.fixedAt(own, duration?.inMinutes),
      WindowTiming() => s.windowSpan(own, end),
      AfterEventTiming(anchor: final a) => s.then(
        s.after(anchor(a)),
        until(end),
      ),
      AnytimeTiming() => s.anytimeToday,
    };
    if (span) at(end);
    at(own).rows.add(
      _Row(o.key, own, kind, name(item.id), words, until: span ? end : null)
        ..trailing = span ? until(end) : null
        ..done = events.forOccurrence(o.key).any((e) => _done.contains(e.kind)),
    );
  }

  // Heights: each gap is its minutes, or the room its instants need.
  final ms = knots.keys.toList();
  final above = [for (final k in ms) knots[k]!.half];
  final below = [
    for (final k in ms) knots[k]!.half + knots[k]!.rows.length * m.rowH,
  ];
  final ys = [m.pad + above.first];
  for (var i = 0; i + 1 < ms.length; i++) {
    ys.add(
      ys[i] +
          math.max(
            (ms[i + 1] - ms[i]) * m.perMinute,
            below[i] + above[i + 1] + m.minGap,
          ),
    );
  }
  double y(DateTime x) {
    final v = min(x), i = ms.lastIndexWhere((k) => k <= v);
    if (i < 0) return ys.first;
    if (ms[i] == v || i == ms.length - 1) return ys[i];
    final from = ys[i] + below[i], to = ys[i + 1] - above[i + 1];
    return from + (to - from) * (v - ms[i]) / (ms[i + 1] - ms[i]);
  }

  double half(DateTime x) => knots[min(x)]?.half ?? 0;

  // Rows in place; spans that overlap in time take separate lanes.
  final rows = <LaidRow>[];
  final laneEnds = <int>[];
  for (final (i, key) in ms.indexed) {
    final knot = knots[key]!;
    for (final (j, r) in knot.rows.indexed) {
      final top = ys[i] + knot.half + j * m.rowH;
      var lane = 0;
      if (r.until case final end?) {
        lane = laneEnds.indexWhere((e) => e <= key);
        if (lane < 0) {
          lane = laneEnds.length;
          laneEnds.add(0);
        }
        laneEnds[lane] = min(end);
      }
      rows.add(
        LaidRow(
          id: r.id,
          at: r.at,
          kind: r.kind,
          name: r.name,
          words: r.words,
          top: top,
          showTime: j == 0 && knot.half == 0,
          trailing: r.trailing,
          done: r.done,
          lane: lane,
          spanBottom: r.until == null ? null : y(r.until!) - half(r.until!),
        ),
      );
    }
  }

  TimeWindow? breakAt(String id, bool Function(TimeWindow) where) => axioms
      .breaks
      .where((b) => b.axiomId == id && where(b.window))
      .firstOrNull
      ?.window;
  return DayLayout(
    day: day,
    height: ys.last + below.last + m.pad,
    inset: laneEnds.length * m.spanW,
    rules: [for (final r in rules) r..y = y(r.at)],
    rows: rows,
    blocks: [
      for (final (seg, end) in segments)
        LaidBlock(
          seg.window,
          y(seg.window.start) + half(seg.window.start),
          y(end) - half(end),
          breakBefore: breakAt(
            seg.axiomId,
            (b) => b.end.isAtSameMomentAs(seg.window.start),
          ),
          breakAfter: breakAt(
            seg.axiomId,
            (b) => b.start.isAtSameMomentAs(seg.window.end),
          ),
        ),
    ],
    y: y,
  );
}
