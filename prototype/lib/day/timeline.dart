import 'dart:collection';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../cards/card_shell.dart';
import '../tokens.dart';
import 'pieces.dart';

/// Handles on the drawn timeline (tests find blocks by the engine's windows).
Key axiomKey(TimeWindow w) => ValueKey<Object>(('axiom', w));
Key rowKey(Object id) => ValueKey<Object>(('row', id));
Key prayerKey(PrayerId p) => ValueKey<Object>(('prayer', p));
const nowKey = ValueKey('now');

/// Shows what an item's timing means, in words.
typedef Explain = void Function(MizanKind kind, String name, String words);

/// The Mizan day top to bottom, Fajr to next Fajr (spec §6.3). Prayers are
/// the spine: full-width rules. Axioms are blocks that each prayer break
/// cuts, and the block parts while its break is running. Timed items sit
/// at their own time; spans hang from their row down to their end.
///
/// Time maps to height piecewise: one pixel a minute (times density), but
/// every instant gets the room its rule and rows need, and times between two
/// instants fall in the free space after the first one's rows.
class DayTimeline extends StatefulWidget {
  const DayTimeline({
    super.key,
    required this.look,
    required this.ctx,
    required this.now,
    required this.explain,
  });
  final Look look;
  final DayContext ctx;
  final tz.TZDateTime now;
  final Explain explain;

  @override
  State<DayTimeline> createState() => _DayTimelineState();
}

class _Rule {
  const _Rule(this.at, {this.prayer, this.text, this.note, this.key});
  final tz.TZDateTime at;
  final PrayerId? prayer;
  final String? text, note;
  final Key? key;
}

class _Row {
  _Row(
    this.id,
    this.at,
    this.kind,
    this.name,
    this.onTap, {
    this.trailing,
    this.until,
    this.done = false,
  });
  final Object id;
  final tz.TZDateTime at;
  final MizanKind kind;
  final String name;
  final VoidCallback onTap;
  final String? trailing;

  /// A span's end: a line hangs from the row down to it.
  final tz.TZDateTime? until;
  final bool done;
  int lane = 0;
}

/// One instant: a rule centred on it, then the rows that start then.
class _Knot {
  double half = 0;
  final rows = <_Row>[];
}

const _done = {EventKind.done, EventKind.taken};

class _DayTimelineState extends State<DayTimeline> {
  final _scroll = ScrollController();
  var _nowY = 0.0;

  @override
  void initState() {
    super.initState();
    // Open on the present: the now line a third of the way down.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      final p = _scroll.position;
      _scroll.jumpTo(
        (_nowY - p.viewportDimension / 3).clamp(0, p.maxScrollExtent),
      );
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    controller: _scroll,
    padding: EdgeInsetsDirectional.symmetric(
      horizontal: widget.look.t.space(3),
    ),
    child: _timeline(context),
  );

  Widget _timeline(BuildContext context) {
    final DayTimeline(:look, :ctx, :now, :explain) = widget;
    final t = look.t, s = look.s, clock = ctx.clock, today = ctx.mizanDay;
    final pd = clock.prayerDay(today), day = clock.mizanDayWindow(today);
    final total = day.end.difference(day.start).inMinutes;
    int m(DateTime x) => x.difference(day.start).inMinutes.clamp(0, total);

    // Room grows with the text, so large type never overlaps.
    final k = MediaQuery.textScalerOf(context).scale(t.body.size) / t.body.size;
    final rowH = math.max(
      48.0,
      t.body.size * t.body.arabicHeight * k + t.space(3),
    );
    final ruleH = t.title.size * t.title.arabicHeight * k + t.space(4);
    final minorH = t.label.size * t.label.arabicHeight * k + t.space(3);
    final gutter = t.label.size * 3.6 * k + t.space(2);
    final lane = t.space(5), spanW = t.space(2), part = t.space(4);

    // The engine's view of the day, as the Now queue sees it.
    final histories = ctx.items.values;
    final periods = statePeriodsFrom(ctx.events);
    final travelling = isTravelling(now, periods);
    final sick = sickAxiomIds(today, histories, periods, clock);
    final weekStart = clock.settings.weekStart;
    final axioms = axiomDayFor(
      today,
      axioms: histories.where((h) => h.at(today)?.kind == ItemKind.axiom),
      clock: clock,
      events: ctx.events,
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
    // "until Maghrib" when an end is a prayer's start, else the time.
    String until(tz.TZDateTime end) {
      final p = PrayerId.values
          .where((p) => pd.start[p]!.isAtSameMomentAs(end))
          .firstOrNull;
      return p == null ? s.until(end) : s.untilPrayer(p);
    }

    final knots = SplayTreeMap<int, _Knot>();
    _Knot at(tz.TZDateTime x) => knots.putIfAbsent(m(x), _Knot.new);

    final next = today.addDays(1);
    final midnight = tz.TZDateTime(
      clock.loc.zone,
      next.year,
      next.month,
      next.day,
    );
    final rules = [
      for (final p in PrayerId.values)
        _Rule(
          pd.start[p]!,
          prayer: p,
          key: prayerKey(p),
          note: axioms.breaks
              .where(
                (b) =>
                    b.prayer == p &&
                    pd
                        .window(p, travelling: travelling)
                        .contains(b.window.start),
              )
              .map((b) => s.breakUntil(b.window.end))
              .firstOrNull,
        ),
      _Rule(pd.nextFajr, prayer: PrayerId.fajr, key: const ValueKey('next')),
      _Rule(pd.sunrise, text: s.sunrise),
      // The night is the end of this day, not the start of tomorrow.
      if (day.contains(midnight)) _Rule(midnight, text: s.stillDay(today)),
    ];
    for (final r in rules) {
      final knot = at(r.at);
      knot.half = math.max(knot.half, (r.prayer == null ? minorH : ruleH) / 2);
    }

    for (final seg in axioms.segments) {
      final id = seg.axiomId, w = seg.window;
      at(w.end);
      at(w.start).rows.add(
        _Row(
          w,
          w.start,
          MizanKind.axiom,
          name(id),
          () => explain(
            MizanKind.axiom,
            name(id),
            s.fromTo(axioms.startOf(id)!, axioms.endOf(id)!),
          ),
          trailing: until(w.end),
        ),
      );
    }

    for (final o in expandOccurrences(
      today,
      items: histories,
      clock: clock,
      events: ctx.events,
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
        AfterEventTiming(anchor: final a) =>
          span ? s.then(s.after(anchor(a)), until(end)) : s.after(anchor(a)),
        AnytimeTiming() => s.anytimeToday,
      };
      final n = name(item.id);
      if (span) at(end);
      at(own).rows.add(
        _Row(
          o.key,
          own,
          kind,
          n,
          () => explain(kind, n, words),
          trailing: span ? until(end) : null,
          until: span ? end : null,
          done: ctx.events
              .forOccurrence(o.key)
              .any((e) => _done.contains(e.kind)),
        ),
      );
    }

    // Heights: each gap is its minutes, or the room its instants need.
    final ms = knots.keys.toList();
    double above(int i) => knots[ms[i]]!.half;
    double below(int i) =>
        knots[ms[i]]!.half + knots[ms[i]]!.rows.length * rowH;
    final ys = [t.space(3) + above(0)];
    for (var i = 0; i + 1 < ms.length; i++) {
      ys.add(
        ys[i] +
            math.max(
              (ms[i + 1] - ms[i]) * t.density.factor,
              below(i) + above(i + 1) + t.space(2),
            ),
      );
    }
    final height = ys.last + below(ms.length - 1) + t.space(3);
    double y(DateTime x) {
      final v = m(x), i = ms.lastIndexWhere((k) => k <= v);
      if (ms[i] == v || i == ms.length - 1) return ys[i];
      final from = ys[i] + below(i), to = ys[i + 1] - above(i + 1);
      return from + (to - from) * (v - ms[i]) / (ms[i + 1] - ms[i]);
    }

    double half(DateTime x) => knots[m(x)]?.half ?? 0;
    _nowY = y(now);

    // Rows in place; spans that overlap in time take separate lanes.
    final placed = <(_Row, double, bool)>[];
    final laneEnds = <int>[];
    for (final (i, key) in ms.indexed) {
      final knot = knots[key]!;
      for (final (j, r) in knot.rows.indexed) {
        placed.add((r, ys[i] + knot.half + j * rowH, j == 0 && knot.half == 0));
        if (r.until case final end?) {
          var l = laneEnds.indexWhere((e) => e <= key);
          if (l < 0) {
            l = laneEnds.length;
            laneEnds.add(0);
          }
          laneEnds[l] = m(end);
          r.lane = l;
        }
      }
    }
    final inset = laneEnds.length * spanW;

    final axiomColor = look.accent(MizanKind.axiom);
    final open = axioms.breakAt(now);
    return SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        children: [
          // The day's axis, Fajr to Fajr.
          PositionedDirectional(
            start: gutter + lane / 2 - .5,
            width: 1,
            top: y(day.start),
            height: y(day.end) - y(day.start),
            child: ColoredBox(color: look.muted.withValues(alpha: .3)),
          ),
          // Axiom blocks. A running break parts its two neighbours.
          for (final seg in axioms.segments)
            () {
              final w = seg.window;
              bool parted(tz.TZDateTime a, tz.TZDateTime b) =>
                  open?.axiomId == seg.axiomId && a.isAtSameMomentAs(b);
              final top =
                  y(w.start) +
                  half(w.start) +
                  (open != null && parted(open.window.end, w.start) ? part : 0);
              final bottom =
                  y(w.end) -
                  half(w.end) -
                  (open != null && parted(open.window.start, w.end) ? part : 0);
              return AnimatedPositionedDirectional(
                key: axiomKey(w),
                duration: t.motion(context, t.slow),
                curve: Curves.easeInOutCubic,
                start: gutter + lane / 2 - 2,
                end: 0,
                top: top,
                height: math.max(0, bottom - top),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(t.radiusSmall),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: axiomColor.withValues(alpha: .08),
                      border: BorderDirectional(
                        start: BorderSide(color: axiomColor, width: 4),
                      ),
                    ),
                  ),
                ),
              );
            }(),
          for (final (r, top, _) in placed)
            if (r.until case final end?)
              PositionedDirectional(
                start: gutter + lane + r.lane * spanW + spanW / 2 - 1.5,
                width: 3,
                top: top + rowH / 2,
                height: math.max(0, y(end) - half(end) - top - rowH / 2),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: look.accent(r.kind).withValues(alpha: .45),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
          // The spine: prayers as full-width rules; sunrise and midnight
          // as quiet ones.
          for (final r in rules)
            PositionedDirectional(
              key: r.key,
              start: 0,
              end: 0,
              top: y(r.at) - (r.prayer == null ? minorH : ruleH) / 2,
              height: r.prayer == null ? minorH : ruleH,
              child: DayRule(
                look: look,
                at: r.at,
                gutter: gutter,
                lane: lane,
                prayer: r.prayer,
                text: r.text,
                note: r.note,
              ),
            ),
          for (final (r, top, showTime) in placed)
            PositionedDirectional(
              key: rowKey(r.id),
              start: 0,
              end: 0,
              top: top,
              height: rowH,
              child: DayRow(
                look: look,
                at: r.at,
                kind: r.kind,
                name: r.name,
                gutter: gutter,
                indent: lane + inset + t.space(1),
                onTap: r.onTap,
                showTime: showTime,
                trailing: r.trailing,
                done: r.done,
              ),
            ),
          PositionedDirectional(
            key: nowKey,
            start: 0,
            end: 0,
            top: _nowY - minorH / 2,
            height: minorH,
            child: NowLine(look: look, now: now, gutter: gutter, lane: lane),
          ),
        ],
      ),
    );
  }
}
