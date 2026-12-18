import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/ui_providers.dart';
import '../../design/look.dart';
import '../now/cards/card_input.dart' show refTitle;
import '../wall.dart';

const blessingsKey = ValueKey('muhasabah-blessings');
const returnKey = ValueKey('muhasabah-return');
const prayersKey = ValueKey('muhasabah-prayers');
const nextStepKey = ValueKey('muhasabah-next-step');

/// The evening muhasabah (spec §6.13): Umar's words, today's blessings to
/// thank for, what is open to return to, each prayer's rolling consistency
/// within its window (private), and one small step for tomorrow. Never a
/// total, never "accepted"; a day a state hides (Excused) leaves no mark.
class MuhasabahScreen extends ConsumerWidget {
  const MuhasabahScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(nowViewProvider).value;
    final content = ref.watch(contentProvider).value;
    if (view == null || content == null) return const WallScreen(children: []);
    final ctx = view.ctx, today = ctx.mizanDay;
    final look = Look.of(context), t = look.t, l = context.l10n;
    final review = dayReview(ctx, view.now);
    String name(ItemRef r, {bool jumuah = false}) =>
        refTitle(context, r, ctx, content.seasons, jumuah: jumuah);
    // A dose is never something to return to: no dose advice (red line 4).
    final open = [
      for (final c in review.open)
        if (c.level != Ladder.criticalIntake) c,
    ];
    final periods = statePeriodsFrom(ctx.events);
    // Friday's Dhuhr prayed is named Jumu'ah, as the Now queue decides it
    // (not on the road, nor when the user keeps Dhuhr). The return list
    // keeps the names the review gives.
    final jumuah =
        ctx.clock.prayerDay(today).isFriday &&
        !ctx.clock.settings.jumuahAsDhuhr &&
        !onTheRoad(view.now, periods);
    // Private, and only prayers that are logged and have days to count.
    final prayers = [
      if (ctx.clock.settings.logPrayers)
        for (final p in PrayerId.values)
          if (prayerConsistency(
                p,
                today,
                events: ctx.events,
                periods: periods,
                clock: ctx.clock,
              )
              case final c when c.of > 0)
            (p, c),
    ];
    final step = open
        .where((c) => ctx.items[c.ref.id]?.at(today)?.kind == ItemKind.habit)
        .firstOrNull;

    Widget section(Key key, String title, List<Widget> lines) => Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [look.gap(6), look.text(title, t.title), look.gap(2), ...lines],
    );
    Widget line(String v, {bool quiet = false}) => look.text(
      v,
      quiet ? t.secondary : t.body,
      color: quiet ? look.muted : null,
    );

    return WallScreen(
      children: [
        look.text(l.menuMuhasabah, t.title, weight: FontWeight.w600),
        look.gap(4),
        line(l.muhasabahQuote),
        look.gap(1),
        line(l.muhasabahQuoteBy, quiet: true),
        if (review.done.isNotEmpty)
          section(blessingsKey, l.muhasabahBlessings, [
            for (final r in review.done)
              line(
                name(r, jumuah: jumuah && r == ItemRef.prayer(PrayerId.dhuhr)),
              ),
          ]),
        if (open.isNotEmpty)
          section(returnKey, l.muhasabahReturn, [
            for (final c in open) line(name(c.ref, jumuah: c.isJumuah)),
          ]),
        if (prayers.isNotEmpty)
          section(prayersKey, l.muhasabahPrayers, [
            line(l.muhasabahPrivate, quiet: true),
            look.gap(1),
            for (final (p, c) in prayers)
              line(
                l.labelled(
                  context.prayerName(p),
                  l.consistencyLine(
                    context.n(c.withinWindow),
                    l.unitSpan('day', c.of, context.n(c.of)),
                  ),
                ),
              ),
          ]),
        if (step != null)
          section(nextStepKey, l.muhasabahNextStep, [
            line(name(step.ref)),
            ?_when(context, ctx, step),
          ]),
      ],
    );
  }

  /// [c]'s habit timing for tomorrow: its anchor ("After Asr"), else its
  /// clock time.
  Widget? _when(BuildContext context, DayContext ctx, NowCard c) {
    final l = context.l10n, look = Look.of(context);
    String clock(ClockRef r) =>
        context.hm(DateTime(2000, 1, 1, r.hour, r.minute));
    final words = switch (ctx.items[c.ref.id]!
        .at(ctx.mizanDay)!
        .timings[c.index]) {
      AfterEventTiming(:final anchor) => context.afterOn(
        anchor,
        ctx,
        day: ctx.mizanDay.addDays(1),
      ),
      WindowTiming(start: final ClockRef a, end: final ClockRef b) =>
        l.timeSpan(clock(a), clock(b)),
      FixedTiming(at: final ClockRef a) => clock(a),
      _ => null,
    };
    return words == null
        ? null
        : look.text(words, look.t.secondary, color: look.muted);
  }
}
