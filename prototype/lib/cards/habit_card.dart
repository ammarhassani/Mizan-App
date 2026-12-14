import 'package:flutter/material.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../fixture.dart';
import '../strings.dart';
import '../tokens.dart';
import 'card_shell.dart';

/// A timed habit: its timing, its real deadline and where it stands on its
/// path ("One juz, step 3 of 4").
class HabitCard extends StatelessWidget {
  const HabitCard(this.input, {super.key});
  final CardIn input;

  @override
  Widget build(BuildContext context) {
    final CardIn(:look, :s, :ctx, :item) = input;
    final accent = look.accent(MizanKind.habit);
    final p = pathOf(item.id, ctx);
    return SwipeCard(
      input: input,
      accent: accent,
      body: look.body(Mark(MizanKind.habit.shape, accent), input.name, [
        input.timingPhrase,
        if (p case (final def, _, final at))
          s.pathStep(
            s.title(def.rungs[at.rungIndex].title),
            (at.stepIndex + 1).clamp(1, def.rungs[at.rungIndex].steps.length),
            def.rungs[at.rungIndex].steps.length,
          ),
      ]),
    );
  }
}

/// [itemId]'s path, enrollment and progress today, if it is on a path.
(PathDef, PathEnrollment, PathProgress)? pathOf(String itemId, DayContext ctx) {
  final e = fixtureEnrollments[itemId];
  final def = fixturePaths[e?.pathId];
  if (e == null || def == null) return null;
  return (
    def,
    e,
    pathProgress(
      def,
      e,
      item: ctx.items[itemId]!,
      events: ctx.events,
      clock: ctx.clock,
      today: ctx.mizanDay,
    ),
  );
}

/// The words for the fact the engine gives for [completion] of a habit.
String? factFor(LogEvent completion, DayContext ctx, S s) {
  final h = ctx.items[completion.ref.id]!;
  final p = pathOf(h.id, ctx);
  final f = rewardFactFor(
    completion,
    item: h,
    ctx: ctx,
    path: p?.$1,
    enrollment: p?.$2,
  );
  final rung = switch ((f, p)) {
    (RewardFact(templateId: 'rungDone', :final args), (final def, _, _)) =>
      def.rungs.firstWhere((r) => r.id == args['rung']).title,
    (_, (final def, _, final at)) => def.rungs[at.rungIndex].title,
    _ => const <String, String>{},
  };
  return s.fact(f, item: s.item(h.id, h.latest.name), rung: s.title(rung));
}
