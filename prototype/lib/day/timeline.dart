import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../cards/card_shell.dart';
import '../tokens.dart';
import 'layout.dart';
import 'pieces.dart';

/// Handles on the drawn timeline (tests find blocks by the engine's windows).
Key axiomKey(TimeWindow w) => ValueKey<Object>(('axiom', w));
Key rowKey(Object id) => ValueKey<Object>(('row', id));
Key prayerKey(PrayerId p) => ValueKey<Object>(('prayer', p));
const nowKey = ValueKey('now');

/// Shows what an item's timing means, in words.
typedef Explain = void Function(MizanKind kind, String name, String words);

/// The day's [layout] drawn, plus what depends on `now`: the now line, the
/// parting of a block whose break is running, and scrolling to follow.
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

class _DayTimelineState extends State<DayTimeline> {
  final _scroll = ScrollController();
  var _nowY = 0.0;

  /// When the person last scrolled; following waits a few seconds after.
  DateTime? _scrolledAt;
  Object? _key;
  DayLayout? _layout;

  @override
  void initState() {
    super.initState();
    // Open on the present.
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow(open: true));
  }

  @override
  void didUpdateWidget(DayTimeline old) {
    super.didUpdateWidget(old);
    if (!old.now.isAtSameMomentAs(widget.now)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Keeps the now line in view: on open, at a third of the way down; when
  /// the scrubber moves it, only once it nears an edge, and never within a
  /// few seconds of the person's own scroll.
  void _follow({bool open = false}) {
    if (!mounted || !_scroll.hasClients) return;
    final p = _scroll.position, view = p.viewportDimension;
    if (!open) {
      final since = _scrolledAt == null
          ? null
          : DateTime.now().difference(_scrolledAt!);
      if (since != null && since < const Duration(seconds: 3)) return;
      final at = _nowY - p.pixels;
      if (at > view * .15 && at < view * .85) return;
    }
    var to = _nowY - view / 3;
    // Open on whole rules: one the top edge would cut shows in full.
    if (open) {
      for (final r in _layout?.rules ?? const <LaidRule>[]) {
        final top = r.y - r.height / 2;
        if (top < to && to < r.y + r.height / 2) to = top;
      }
    }
    to = to.clamp(0.0, p.maxScrollExtent);
    final t = widget.look.t,
        d = open ? Duration.zero : t.motion(context, t.standard);
    if (d == Duration.zero) {
      _scroll.jumpTo(to);
    } else {
      _scroll.animateTo(to, duration: d, curve: Curves.easeInOutCubic);
    }
  }

  /// The layout, rebuilt only when what it reads changes; a scrubber tick
  /// alone reuses it.
  // ponytail: events keyed by count and last id; the prototype only
  // appends or resets them. Key on a revision counter if edits arrive.
  DayLayout _laid(DayMetrics m, double k, bool travelling) {
    final DayTimeline(:look, :ctx) = widget;
    final events = ctx.events.events;
    final key = (
      ctx.mizanDay,
      events.length,
      events.lastOrNull?.id,
      Object.hashAll([
        for (final h in ctx.items.values) identityHashCode(h.at(ctx.mizanDay)),
      ]),
      travelling,
      look.s.lang,
      look.s.arabicDigits,
      identityHashCode(look.t),
      k,
    );
    if (key != _key || _layout == null) {
      _key = key;
      _layout = layout(ctx, s: look.s, m: m, travelling: travelling);
    }
    return _layout!;
  }

  @override
  Widget build(BuildContext context) {
    final DayTimeline(:look, :ctx, :now, :explain) = widget;
    final t = look.t;
    final k = MediaQuery.textScalerOf(context).scale(t.body.size) / t.body.size;
    final m = DayMetrics(t, k);
    final l = _laid(m, k, isTravelling(now, statePeriodsFrom(ctx.events)));
    _nowY = l.y(now);
    final axiomColor = look.accent(MizanKind.axiom);
    bool running(TimeWindow? brk) => brk?.contains(now) ?? false;

    return NotificationListener<UserScrollNotification>(
      onNotification: (n) {
        if (n.direction != ScrollDirection.idle) _scrolledAt = DateTime.now();
        return false;
      },
      child: SingleChildScrollView(
        controller: _scroll,
        padding: EdgeInsetsDirectional.symmetric(horizontal: m.pad),
        child: SizedBox(
          width: double.infinity,
          height: l.height,
          child: Stack(
            children: [
              // The day's axis, Fajr to Fajr.
              PositionedDirectional(
                start: m.gutter + m.lane / 2 - .5,
                width: 1,
                top: l.y(l.day.start),
                height: l.y(l.day.end) - l.y(l.day.start),
                child: ColoredBox(color: look.muted.withValues(alpha: .3)),
              ),
              // Axiom blocks. A running break parts its two neighbours.
              for (final b in l.blocks)
                () {
                  final top = b.top + (running(b.breakBefore) ? m.part : 0);
                  final bottom =
                      b.bottom - (running(b.breakAfter) ? m.part : 0);
                  return AnimatedPositionedDirectional(
                    key: axiomKey(b.window),
                    duration: t.motion(context, t.slow),
                    curve: Curves.easeInOutCubic,
                    start: m.gutter + m.lane / 2 - 2,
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
              for (final r in l.rows)
                if (r.spanBottom case final bottom?)
                  PositionedDirectional(
                    start:
                        m.gutter +
                        m.lane +
                        r.lane * m.spanW +
                        m.spanW / 2 -
                        1.5,
                    width: 3,
                    top: r.top + m.rowH / 2,
                    height: math.max(0, bottom - r.top - m.rowH / 2),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: look.accent(r.kind).withValues(alpha: .45),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              // The spine: prayers as full-width rules; sunrise and
              // midnight as quiet ones.
              for (final r in l.rules)
                PositionedDirectional(
                  key: r.next
                      ? const ValueKey('next')
                      : r.prayer == null
                      ? null
                      : prayerKey(r.prayer!),
                  start: 0,
                  end: 0,
                  top: r.y - r.height / 2,
                  height: r.height,
                  child: DayRule(
                    look: look,
                    at: r.at,
                    gutter: m.gutter,
                    lane: m.lane,
                    prayer: r.prayer,
                    text: r.text,
                    note: r.note,
                    neutral: r.neutral,
                  ),
                ),
              for (final r in l.rows)
                PositionedDirectional(
                  key: rowKey(r.id),
                  start: 0,
                  end: 0,
                  top: r.top,
                  height: m.rowH,
                  child: DayRow(
                    look: look,
                    at: r.at,
                    kind: r.kind,
                    name: r.name,
                    gutter: m.gutter,
                    indent: m.lane + l.inset + t.space(1),
                    onTap: () => explain(r.kind, r.name, r.words),
                    showTime: r.showTime,
                    trailing: r.trailing,
                    done: r.done,
                  ),
                ),
              PositionedDirectional(
                key: nowKey,
                start: 0,
                end: 0,
                top: _nowY - m.minorH / 2,
                height: m.minorH,
                child: NowLine(
                  look: look,
                  now: now,
                  gutter: m.gutter,
                  lane: m.lane,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
