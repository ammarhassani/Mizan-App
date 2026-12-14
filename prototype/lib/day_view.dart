import 'package:flutter/material.dart' show Theme;
import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

import 'cards/card_shell.dart';
import 'cards/todays_list_card.dart' show listRow;
import 'clay/edges.dart';
import 'clay/slab.dart';
import 'day/band.dart';
import 'day/plan.dart';
import 'scrubber.dart';
import 'sky.dart';
import 'strings.dart';
import 'tokens.dart';

export 'day/band.dart' show SunBand, tickKey;

const backKey = ValueKey('back');
const nowKey = ValueKey('now');
const listKey = ValueKey('todaysList');

/// A period of the list, by its prayer (or 'sunrise'); a line, by its id.
Key periodKey(Object id) => ValueKey<Object>(('period', id));
Key lineKey(Object id) => ValueKey<Object>(('line', id));

/// The whole Mizan day, reachable from every card (spec §6.3): the sun's
/// path across the top, then the day as a list, period by period between
/// the prayers, the night one period; Today's list at its foot.
class DayView extends StatelessWidget {
  const DayView({
    super.key,
    required this.state,
    required this.tokens,
    this.lang = Lang.en,
    this.arabicDigits,
    this.bottom,
  });
  final ScrubberState state;
  final MizanTokens tokens;
  final Lang lang;

  /// Null follows the language.
  final bool? arabicDigits;

  /// Sits at the foot of the wall (the scrubber).
  final Widget? bottom;

  // Keyed by the Mizan day: a new day opens afresh on its current period.
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) =>
        _Day(key: ValueKey(state.context.mizanDay), view: this),
  );
}

/// One Mizan day of the view, with its scroll and where it last followed.
class _Day extends StatefulWidget {
  const _Day({super.key, required this.view});
  final DayView view;

  @override
  State<_Day> createState() => _DayState();
}

class _DayState extends State<_Day> {
  final _scroll = ScrollController();
  final _periods = <Object, GlobalKey>{};
  final _now = GlobalKey();
  DateTime? _followed;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Brings period [id] to the top of the list.
  void _toPeriod(Object id, {bool animate = true}) {
    final c = _periods[id]?.currentContext;
    if (c == null) return;
    final t = widget.view.tokens;
    Scrollable.ensureVisible(
      c,
      duration: animate ? t.motion(context, t.standard) : Duration.zero,
      curve: Curves.easeInOutCubic,
    );
  }

  /// Opens on the period [now] falls in; as the clock moves, scrolls only
  /// as far as keeps now in view.
  void _follow(DateTime now, Object period) {
    if (_followed?.isAtSameMomentAs(now) ?? false) return;
    final open = _followed == null;
    _followed = now;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (open) return _toPeriod(period, animate: false);
      final t = widget.view.tokens;
      _now.currentContext?.findRenderObject()?.showOnScreen(
        duration: t.motion(context, t.standard),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final view = widget.view, t = view.tokens, ctx = view.state.context;
    final now = view.state.now;
    final brightness = Theme.of(context).brightness;
    final s = S(view.lang, arabicDigits: view.arabicDigits);
    final look = Look(
      t,
      skyAt(
        now,
        ctx.clock.prayerDay(ctx.mizanDay),
        brightness: brightness,
        intensity: t.skyIntensity,
        tokens: t,
      ),
      s,
      brightness,
    );
    final plan = planDay(ctx, s: s, now: now);
    final current = plan.periodAt(now);
    _follow(now, current.id);
    final col =
        MediaQuery.textScalerOf(context).scale(t.label.size) * 3.4 + t.space(2);

    return Directionality(
      textDirection: s.ar ? TextDirection.rtl : TextDirection.ltr,
      child: DefaultTextStyle(
        style: look.style(t.body, ''),
        child: ColoredBox(
          color: look.wall,
          child: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: t.space(5),
                    vertical: t.space(3),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Header(look: look, day: ctx.mizanDay),
                      look.gap(3),
                      SunBand(
                        look: look,
                        plan: plan,
                        now: now,
                        onTick: _toPeriod,
                      ),
                      look.gap(2),
                      Expanded(
                        child: SingleChildScrollView(
                          controller: _scroll,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final p in plan.periods)
                                KeyedSubtree(
                                  key: periodKey(p.id),
                                  child: _Period(
                                    key: _periods.putIfAbsent(
                                      p.id,
                                      GlobalKey.new,
                                    ),
                                    look: look,
                                    period: p,
                                    col: col,
                                    now: identical(p, current)
                                        ? KeyedSubtree(
                                            key: nowKey,
                                            child: _NowLine(
                                              key: _now,
                                              look: look,
                                              now: now,
                                              col: col,
                                            ),
                                          )
                                        : null,
                                    at: now,
                                  ),
                                ),
                              look.gap(5),
                              _List(
                                look: look,
                                ctx: ctx,
                                list: view.state.queue.todaysList,
                                anytime: plan.anytime,
                              ),
                              look.gap(3),
                            ],
                          ),
                        ),
                      ),
                      if (view.bottom case final bottom?) ...[
                        look.gap(2),
                        bottom,
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Back, a clay mark pointing to where reading starts; and the date.
class _Header extends StatelessWidget {
  const _Header({required this.look, required this.day});
  final Look look;
  final CivilDate day;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Tap(
        key: backKey,
        onTap: () => Navigator.maybePop(context),
        focus: look.focus,
        radius: look.t.radius,
        builder: (_, down) => Semantics(
          label: look.s.back,
          child: SizedBox.square(
            dimension: 44,
            child: Center(
              child: look.glyph(
                Glyph.back,
                size: 22,
                color: down ? look.muted : look.ink,
              ),
            ),
          ),
        ),
      ),
      look.gap(2),
      Expanded(
        child: look.text(
          look.s.date(day),
          look.t.title,
          weight: FontWeight.w600,
        ),
      ),
    ],
  );
}

/// A period: its prayer (or sunrise) cut across the list, then its lines,
/// with [now] among them where it falls.
class _Period extends StatelessWidget {
  const _Period({
    super.key,
    required this.look,
    required this.period,
    required this.col,
    required this.at,
    this.now,
  });
  final Look look;
  final DayPeriod period;
  final double col;
  final DateTime at;
  final Widget? now;

  @override
  Widget build(BuildContext context) {
    final t = look.t, s = look.s, p = period.neutral ? null : period.prayer;
    final lines = period.lines;
    final nowAt = now == null
        ? -1
        : switch (lines.indexWhere((l) => l.at.isAfter(at))) {
            -1 => lines.length,
            final i => i,
          };
    return Padding(
      padding: EdgeInsetsDirectional.only(top: t.space(4)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: col,
                child: look.text(
                  s.hm(period.at),
                  t.label,
                  weight: p == null ? FontWeight.w400 : FontWeight.w600,
                  color: p == null ? look.muted : look.ink,
                ),
              ),
              // The cut runs across behind the names, which sit on the
              // plaster and wrap at large text. On an excused day: the
              // time and the cut, nothing more.
              Expanded(
                child: Stack(
                  alignment: AlignmentDirectional.centerStart,
                  children: [
                    _Cut(look, strong: p != null),
                    if (p != null || period.prayer == null)
                      ColoredBox(
                        color: look.wall,
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(end: t.space(3)),
                          child: Wrap(
                            spacing: t.space(2),
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (p == null)
                                look.text(
                                  s.sunrise,
                                  t.secondary,
                                  color: look.muted,
                                )
                              else ...[
                                look.mark(MizanKind.prayer, size: 18),
                                look.text(
                                  const S(Lang.ar).prayer(p),
                                  t.title,
                                  weight: FontWeight.w600,
                                  display: true,
                                ),
                                if (!s.ar)
                                  look.text(
                                    s.prayer(p),
                                    t.secondary,
                                    color: look.muted,
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          for (final (i, l) in lines.indexed) ...[
            if (i == nowAt) now!,
            KeyedSubtree(
              key: lineKey(l.id),
              child: _Line(look: look, line: l, col: col),
            ),
          ],
          if (nowAt == lines.length) now!,
        ],
      ),
    );
  }
}

/// An engraved line across: the cut, and its lit lip below it.
class _Cut extends StatelessWidget {
  const _Cut(this.look, {this.strong = false});
  final Look look;
  final bool strong;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        height: strong ? 1.5 : 1,
        width: double.infinity,
        child: ColoredBox(color: strong ? look.ink : look.muted),
      ),
      SizedBox(
        height: 1,
        width: double.infinity,
        child: ColoredBox(color: look.lit),
      ),
    ],
  );
}

/// One line: its time, its kind's mark, its name and where it ends; a
/// carved tick once done. A quiet marker has a small tick for a mark.
class _Line extends StatelessWidget {
  const _Line({required this.look, required this.line, required this.col});
  final Look look;
  final DayLine line;
  final double col;

  @override
  Widget build(BuildContext context) {
    final t = look.t, l = line, quiet = l.kind == null;
    final color = quiet || l.done ? look.muted : look.ink;
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(vertical: t.space(1) + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: col,
            child: look.text(look.s.hm(l.at), t.label, color: look.muted),
          ),
          SizedBox.square(
            dimension: 20,
            child: switch (l.kind) {
              final k? => look.mark(k, size: 18, color: color),
              null => Center(
                child: SizedBox(
                  width: 1.5,
                  height: 10,
                  child: ColoredBox(color: look.muted),
                ),
              ),
            },
          ),
          look.gap(3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                look.text(l.name, quiet ? t.secondary : t.body, color: color),
                if (l.until case final until?)
                  look.text(until, t.label, color: look.muted),
              ],
            ),
          ),
          if (l.done) ...[look.gap(2), look.glyph(Glyph.tick, size: 20)],
        ],
      ),
    );
  }
}

/// Now, where it falls among the lines: its time and a line across.
class _NowLine extends StatelessWidget {
  const _NowLine({
    super.key,
    required this.look,
    required this.now,
    required this.col,
  });
  final Look look;
  final DateTime now;
  final double col;

  @override
  Widget build(BuildContext context) => Semantics(
    label: look.s.now,
    child: Padding(
      padding: EdgeInsetsDirectional.symmetric(vertical: look.t.space(1)),
      child: Row(
        children: [
          SizedBox(
            width: col,
            child: look.text(
              look.s.hm(now),
              look.t.label,
              weight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: SizedBox(height: 2, child: ColoredBox(color: look.ink)),
          ),
        ],
      ),
    ),
  );
}

/// Today's list at the day's foot: every anytime item, on the recessed
/// panel. A timed item moved onto the list (a season card took its place)
/// already has its line above: once is enough.
class _List extends StatelessWidget {
  const _List({
    required this.look,
    required this.ctx,
    required this.list,
    required this.anytime,
  });
  final Look look;
  final DayContext ctx;
  final TodaysList list;

  /// The anytime occurrences, from the day's plan.
  final Set<String> anytime;

  @override
  Widget build(BuildContext context) {
    final t = look.t, s = look.s;
    Item item(TodayEntry e) => ctx.items[e.ref.id]!.at(ctx.mizanDay)!;
    final entries = [
      for (final (kind, all) in [
        (MizanKind.intake, list.intake),
        (MizanKind.habit, list.habits),
        (MizanKind.task, list.tasks),
      ])
        for (final e in all)
          if (anytime.contains(e.occurrenceKey)) (kind, e),
    ];
    if (entries.isEmpty) return const SizedBox.shrink();
    return Recess(
      look.shade,
      key: listKey,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: t.space(4),
        vertical: t.space(3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: look.text(s.todaysList, t.body, weight: FontWeight.w600),
              ),
              look.text(
                s.leftOf(
                  entries.where((e) => !e.$2.done).length,
                  entries.length,
                ),
                t.label,
              ),
            ],
          ),
          for (final (kind, e) in entries)
            listRow(
              look,
              kind,
              s.item(e.ref.id, item(e).name),
              done: e.done,
              detail: switch (e.target) {
                final target? => s.progress(
                  e.logged,
                  target,
                  item(e).unit ?? '',
                ),
                null => null,
              },
            ),
        ],
      ),
    );
  }
}
