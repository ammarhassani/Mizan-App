import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/day_context_loader.dart';
import '../../app/l10n_ext.dart';
import '../../design/clay/edges.dart';
import '../../design/look.dart';
import '../../design/tokens.dart';

const momentKey = ValueKey('moment');

/// What a completion's moment says: a quiet [head] (Alhamdulillah, Welcome
/// back) and one true [fact]; with neither, a carved tick (spec §6.10).
typedef Moment = ({String? head, String? fact});

/// What a moment answers. A partial amount is a step toward the target,
/// not a completion: it gets the haptic only.
const _completions = {
  EventKind.done,
  EventKind.acknowledged,
  EventKind.taken,
  EventKind.madeUp,
};

/// What credits a habit's day, for the gap before welcome back.
const _credits = {
  EventKind.done,
  EventKind.partial,
  EventKind.amountAdded,
  EventKind.madeUp,
};

/// One haptic per outcome type, the same for every item: any completion,
/// or anything else (a skip, a snooze, an answer, a pick).
void haptic(EventKind kind) =>
    _completions.contains(kind) ||
        kind == EventKind.partial ||
        kind == EventKind.amountAdded
    ? HapticFeedback.mediumImpact()
    : HapticFeedback.selectionClick();

/// The moment for [batch], one action's events (already logged), or null
/// for none. Worship (a worship habit, a season card): "Alhamdulillah" and
/// one true fact; a life habit: the fact, or a tick; intake, tasks and
/// prayers: a tick. A habit's first completion after a gap of a day or more
/// is welcomed back, never with a count of the gap (§6.9, layer 4). Facts
/// are habits' only (red line 3), and a ticked list row is its own tick.
Moment? momentFor(
  BuildContext context,
  List<LogEvent> batch, {
  required DayContext ctx,
  required ContentBundle content,
  required Map<String, PathEnrollment> enrolled,
  bool inList = false,
}) {
  final done = [
    for (final e in batch)
      if (_completions.contains(e.kind)) e,
  ];
  if (done.isEmpty) return null;
  final l = context.l10n, day = ctx.mizanDay;
  final ids = {for (final e in batch) e.id};
  // The view may not have the batch yet: the engine wants it in the log.
  final after = DayContext(
    clock: ctx.clock,
    mizanDay: day,
    items: ctx.items,
    events: EffectiveEvents([
      ...ctx.events.events.where((e) => !ids.contains(e.id)),
      ...batch,
    ]),
    seasons: ctx.seasons,
  );
  var worship = false, habit = false, back = false;
  String? fact;
  for (final e in done) {
    if (e.ref.type == RefType.season) worship = true; // REVIEW 9
    final h = e.ref.type == RefType.item ? ctx.items[e.ref.id] : null;
    final item = h?.at(day);
    if (h == null || item?.kind != ItemKind.habit) continue;
    habit = true;
    worship |= item!.habitClass == HabitClass.worshipVoluntary;
    // Last credited before yesterday: a gap of a day or more.
    final last = ctx.events
        .forRef(e.ref)
        .where((x) => !ids.contains(x.id) && _credits.contains(x.kind))
        .fold<CivilDate?>(
          null,
          (a, x) => a == null || x.mizanDay.compareTo(a) > 0 ? x.mizanDay : a,
        );
    back |= last != null && last.compareTo(day.addDays(-1)) < 0;
    final en = enrolled[h.id], path = content.paths[en?.pathId];
    fact ??= factWords(
      context,
      rewardFactFor(e, item: h, ctx: after, path: path, enrollment: en),
      path,
      content.copy.facts,
    );
  }
  if (inList && !habit) return null;
  final head = back
      ? (worship ? l.welcomeBackWorship : l.welcomeBackLife)
      : worship
      ? l.alhamdulillah
      : null;
  return (head: head, fact: fact);
}

/// [f] in the words of plan 05's fact copy: `{rung}` is the rung's title on
/// [path], every other argument a number in the user's digits. Null with
/// no fact, no words for it, or a rung without a title.
String? factWords(
  BuildContext context,
  RewardFact? f,
  PathDef? path,
  Map<String, Map<String, String>> facts,
) {
  final template = facts[f?.templateId];
  if (f == null || template == null) return null;
  var s = context.pick(template);
  for (final MapEntry(:key, :value) in f.args.entries) {
    final word = key == 'rung'
        ? context.pick(
            path?.rungs.where((r) => r.id == value).firstOrNull?.title ??
                const {},
          )
        : context.n(value);
    if (word.isEmpty) return null;
    s = s.replaceAll('{$key}', word);
  }
  return s;
}

/// The completion moment: in, hold, out within [MizanTokens.reward], on a
/// small recessed plaque. It never takes a touch, so the next item is
/// usable at once. Reduce motion drops the fades, not the words.
class RewardMoment extends StatelessWidget {
  const RewardMoment({super.key, required this.controller, this.moment});
  final AnimationController controller;
  final Moment? moment;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), t = look.t;
    final fade =
        t.motion(context, t.quick).inMicroseconds / t.reward.inMicroseconds;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final m = moment;
        // Its last tick reads 1 while the status still says forward.
        if (m == null || !controller.isAnimating || controller.value >= 1) {
          return const SizedBox.shrink();
        }
        final v = controller.value;
        final o = fade == 0 ? 1.0 : math.min(v / fade, (1 - v) / fade);
        return IgnorePointer(
          child: Align(
            alignment: const AlignmentDirectional(0, -.35),
            child: Opacity(
              opacity: o.clamp(0.0, 1.0),
              // Announced from its first frame, faded in or not.
              alwaysIncludeSemantics: true,
              child: IntrinsicWidth(
                child: Recess(
                  look.shade,
                  key: momentKey,
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: t.space(6),
                    vertical: t.space(4),
                  ),
                  child: Semantics(
                    liveRegion: true,
                    label: m.head == null && m.fact == null
                        ? context.l10n.logged
                        : null,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (m.head case final head?)
                          look.text(
                            head,
                            t.display,
                            weight: FontWeight.w600,
                            align: TextAlign.center,
                            display: true,
                          ),
                        // Ink, not inkSoft: the plaque is shaded.
                        if (m.fact case final fact?)
                          look.text(fact, t.secondary, align: TextAlign.center),
                        if (m.head == null && m.fact == null)
                          look.glyph(Glyph.tick, size: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
