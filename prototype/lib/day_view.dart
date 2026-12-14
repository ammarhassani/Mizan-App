import 'package:flutter/material.dart';
import 'package:mizan_engine/mizan_engine.dart';

import 'cards/card_shell.dart';
import 'day/timeline.dart';
import 'scrubber.dart';
import 'sky.dart';
import 'strings.dart';
import 'tokens.dart';

export 'day/timeline.dart' show axiomKey, nowKey, prayerKey, rowKey;

const trayKey = ValueKey('tray');

/// The whole Mizan day, reachable from every card (spec §6.3): the date,
/// the timeline on one sheet, Today's list pinned below it. Tap anything to
/// read its timing in words.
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

  /// Sits under the tray on its own surface (the scrubber).
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: state,
    builder: (context, _) {
      final t = tokens, ctx = state.context, now = state.now;
      final brightness = Theme.of(context).brightness;
      final sky = skyAt(
        now,
        ctx.clock.prayerDay(ctx.mizanDay),
        brightness: brightness,
        intensity: t.skyIntensity,
        tokens: t,
      );
      final s = S(lang, arabicDigits: arabicDigits);
      final look = Look(t, sky, s, brightness);
      final list = state.queue.todaysList;
      // A timed item moved onto the list (a season card took its place)
      // already has its row on the timeline: once is enough.
      bool anytime(TodayEntry e) {
        final timings = ctx.items[e.ref.id]!.at(ctx.mizanDay)!.timings;
        final i = int.parse(e.occurrenceKey.split('|').last);
        return timings[i] is AnytimeTiming;
      }

      final listed = [
        for (final (kind, entries) in [
          (MizanKind.intake, list.intake),
          (MizanKind.habit, list.habits),
          (MizanKind.task, list.tasks),
        ])
          for (final e in entries)
            if (anytime(e)) (kind, e),
      ];
      void explain(MizanKind kind, String name, String words) =>
          _explain(context, look, kind, name, words);

      return Directionality(
        textDirection: s.ar ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          body: AnimatedContainer(
            duration: t.motion(context, t.slow),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topCenter,
                end: AlignmentDirectional.bottomCenter,
                colors: [sky.top, sky.bottom],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: t.space(4),
                  vertical: t.space(3),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Header(look: look, day: ctx.mizanDay),
                    look.gap(3),
                    Expanded(
                      child: Material(
                        color: sky.surface,
                        borderRadius: BorderRadius.circular(t.cardRadius),
                        clipBehavior: Clip.antiAlias,
                        child: DayTimeline(
                          look: look,
                          ctx: ctx,
                          now: now,
                          explain: explain,
                        ),
                      ),
                    ),
                    if (listed.isNotEmpty) ...[
                      look.gap(3),
                      _Tray(
                        look: look,
                        ctx: ctx,
                        open: listed.where((e) => !e.$2.done).length,
                        entries: listed,
                        explain: explain,
                      ),
                    ],
                    if (bottom case final bottom?) ...[
                      look.gap(3),
                      Material(
                        color: sky.surface,
                        borderRadius: BorderRadius.circular(t.radiusLarge),
                        clipBehavior: Clip.antiAlias,
                        child: bottom,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );

  /// A small sheet: the item, and its timing in words.
  void _explain(
    BuildContext context,
    Look look,
    MizanKind kind,
    String name,
    String words,
  ) {
    final t = look.t;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: look.sky.surface,
      showDragHandle: true,
      sheetAnimationStyle: AnimationStyle(
        duration: t.motion(context, t.standard),
        reverseDuration: t.motion(context, t.quick),
      ),
      builder: (_) => Directionality(
        textDirection: look.s.ar ? TextDirection.rtl : TextDirection.ltr,
        child: SafeArea(
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              t.space(5),
              0,
              t.space(5),
              t.space(5),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Mark(kind.shape, look.accent(kind), size: 22),
                    look.gap(3),
                    Expanded(
                      child: look.text(name, t.title, weight: FontWeight.w600),
                    ),
                  ],
                ),
                look.gap(2),
                look.text(words, t.body, color: look.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Back, and the Mizan day's date.
class _Header extends StatelessWidget {
  const _Header({required this.look, required this.day});
  final Look look;
  final CivilDate day;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Material(
      color: look.sky.surface,
      shape: const StadiumBorder(),
      child: Padding(
        padding: EdgeInsetsDirectional.only(end: look.t.space(5)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              color: look.ink,
              tooltip: look.s.back,
              onPressed: () => Navigator.maybePop(context),
            ),
            Flexible(
              child: look.text(
                look.s.date(day),
                look.t.title,
                weight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Today's list as a tray: every anytime item and picked task, which never
/// get rows of their own on the timeline.
class _Tray extends StatelessWidget {
  const _Tray({
    required this.look,
    required this.ctx,
    required this.open,
    required this.entries,
    required this.explain,
  });
  final Look look;
  final DayContext ctx;
  final int open;
  final List<(MizanKind, TodayEntry)> entries;
  final Explain explain;

  @override
  Widget build(BuildContext context) {
    final t = look.t, s = look.s;
    return Material(
      key: trayKey,
      color: look.sky.surface,
      borderRadius: BorderRadius.circular(t.radiusLarge),
      child: Padding(
        padding: EdgeInsetsDirectional.all(t.space(4)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: look.text(
                    s.todaysList,
                    t.body,
                    weight: FontWeight.w600,
                  ),
                ),
                look.text(
                  s.leftOf(open, entries.length),
                  t.label,
                  color: look.muted,
                ),
              ],
            ),
            look.gap(3),
            // A short tray on any screen: it scrolls past a fifth of it.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * .2,
              ),
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: t.space(2),
                  runSpacing: t.space(2),
                  children: [for (final (kind, e) in entries) _chip(kind, e)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(MizanKind kind, TodayEntry e) {
    final t = look.t, s = look.s;
    final item = ctx.items[e.ref.id]!.at(ctx.mizanDay)!;
    final name = s.item(item.id, item.name), accent = look.accent(kind);
    return Material(
      color: accent.withValues(alpha: .1),
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => explain(kind, name, s.anytimeToday),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: t.space(3),
              vertical: t.space(2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (e.done)
                  Icon(Icons.check_circle_rounded, size: 16, color: accent)
                else
                  Mark(kind.shape, accent, size: 16),
                look.gap(2),
                Flexible(
                  child: look.text(
                    name,
                    t.label,
                    weight: FontWeight.w600,
                    color: e.done ? look.muted : look.ink,
                  ),
                ),
                if (e.target case final target?) ...[
                  look.gap(2),
                  look.text(
                    s.progress(e.logged, target, item.unit ?? ''),
                    t.label,
                    color: look.muted,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
