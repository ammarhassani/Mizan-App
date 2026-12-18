import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/day_context_loader.dart';
import '../../app/l10n_ext.dart';
import '../../design/clay/edges.dart';
import '../../design/look.dart';
import '../../design/tokens.dart';
import '../habits/habit_screen.dart' show pathOf, rungTitle;

const momentKey = ValueKey('moment');

/// What a completion's moment says: a quiet [head] (Alhamdulillah, Welcome
/// back) and one true [fact]; with neither, a carved tick (spec §6.10).
typedef Moment = ({String? head, String? fact});

/// What a moment answers. An amount is a step toward the target: only the
/// one that reaches it is a completion (R15).
const _completions = {
  EventKind.done,
  EventKind.acknowledged,
  EventKind.taken,
  EventKind.madeUp,
};
const _amounts = {EventKind.partial, EventKind.amountAdded};

/// Season cards that inform rather than ask for worship: a plain tick
/// (R14). The engine's own fresh-start card has no definition.
// ponytail: by id; a flag in the season content once there are more.
const _informational = {'new_moon', 'monthly_recap', 'fresh_start'};

/// One haptic per outcome type, the same for every item: any completion,
/// or anything else (a skip, a snooze, an answer, a pick).
void haptic(EventKind kind) =>
    _completions.contains(kind) || _amounts.contains(kind)
    ? HapticFeedback.mediumImpact()
    : HapticFeedback.selectionClick();

/// The moment for [batch], one action's events (already logged) at [now],
/// or null for none. Worship (a worship habit, a season card asking for
/// worship): "Alhamdulillah" and one true fact; a life habit: the fact, or
/// a tick; intake, tasks, prayers and informational season cards: a tick.
/// A quick-add that brings an item to its target is its completion (R15).
/// A habit's first completion after a gap is welcomed back, never with a
/// count of the gap (§6.9, layer 4). Facts are habits' only (red line 3),
/// and a list row ticked or answered by a tap is its own tick.
Moment? momentFor(
  BuildContext context,
  List<LogEvent> batch, {
  required tz.TZDateTime now,
  required DayContext ctx,
  required ContentBundle content,
  required Map<String, PathEnrollment> enrolled,
  bool inList = false,
}) {
  final l = context.l10n, day = ctx.mizanDay;
  final ids = {for (final e in batch) e.id};
  // The view may not have the batch yet: the engine wants it in the log.
  final before = EffectiveEvents([
    for (final e in ctx.events.events)
      if (!ids.contains(e.id)) e,
  ]);
  DayContext on(EffectiveEvents events) => DayContext(
    clock: ctx.clock,
    mizanDay: day,
    items: ctx.items,
    events: events,
    seasons: ctx.seasons,
  );
  final after = on(EffectiveEvents([...before.events, ...batch]));
  // Today's list on [c]: entry occurrence keys, and whether each is done.
  Map<String, bool> listOn(DayContext c) {
    final l = buildNowQueue(now, c).todaysList;
    return {
      for (final e in [...l.intake, ...l.habits, ...l.tasks])
        e.occurrenceKey: e.done,
    };
  }

  // On a card's occurrence (not on the list): a habit credited by the
  // batch, or an amount that crosses the item's target.
  bool crossed(LogEvent e) {
    final h = ctx.items[e.ref.id], item = h?.at(day), key = e.occurrenceKey;
    if (h == null || item == null || key == null) return false;
    if (item.kind == ItemKind.habit) {
      return !creditedOn(h, day, before, ctx.clock) &&
          creditedOn(h, day, after.events, ctx.clock);
    }
    double sum(EffectiveEvents ev) => ev
        .forOccurrence(key)
        .where((x) => _amounts.contains(x.kind) || x.kind == EventKind.done)
        .fold(0, (a, x) => a + (x.amount ?? 0));
    final target = item.target;
    return target != null &&
        sum(before) < target &&
        sum(after.events) >= target;
  }

  final amounts = batch.where((e) => _amounts.contains(e.kind)).toList();
  final reached = <String>{};
  if (amounts.isNotEmpty) {
    // On the list, the engine's own done (R15); on a card, [crossed].
    final was = listOn(on(before)), then = listOn(after);
    for (final e in amounts) {
      final key = e.occurrenceKey;
      if (key == null) continue;
      if (then.containsKey(key)
          ? then[key]! && !(was[key] ?? false)
          : crossed(e)) {
        reached.add(key);
      }
    }
  }
  final done = [
    for (final e in batch)
      if (_completions.contains(e.kind) || reached.contains(e.occurrenceKey)) e,
  ];
  if (done.isEmpty) return null;
  var worship = false, habit = false, back = false;
  String? fact;
  for (final e in done) {
    if (e.ref.type == RefType.season &&
        e.kind != EventKind.acknowledged &&
        !_informational.contains(e.ref.id)) {
      worship = true; // REVIEW 9
    }
    final h = e.ref.type == RefType.item ? ctx.items[e.ref.id] : null;
    final item = h?.at(day);
    if (h == null || item?.kind != ItemKind.habit) continue;
    habit = true;
    worship |= item!.habitClass == HabitClass.worshipVoluntary;
    back |= _gap(h, ctx, before);
    // The path as on that day's revision (a custom one is generated).
    final en = enrolled[h.id], path = pathOf(content, en, item);
    fact ??= factWords(
      context,
      rewardFactFor(e, item: h, ctx: after, path: path, enrollment: en),
      path,
      content.copy,
    );
  }
  if (inList && !habit && reached.isEmpty) return null;
  final head = back
      ? (worship ? l.welcomeBackWorship : l.welcomeBackLife)
      : worship
      ? l.alhamdulillah
      : null;
  return (head: head, fact: fact);
}

/// [h] was due on a day after its last credit and before today, and not
/// credited then (R13): its first credit after that is welcomed back. Not
/// once already credited today, and never for a day a state period
/// (Excused, Sick, Travelling) covers. An "n a week" or "n a month" habit is due
/// every day until its count is met, so for it only a period that closed
/// short is a gap, never a rest day.
// ponytail: walks day by day from the last credit, stopping at the first
// missed due day; one isDueOn per day (per period end for "n a week").
bool _gap(ItemHistory h, DayContext ctx, EffectiveEvents before) {
  final day = ctx.mizanDay, clock = ctx.clock;
  final credited = creditedDays(h, before, clock);
  if (credited.contains(day)) return false;
  CivilDate? last;
  for (final d in credited) {
    if (d.compareTo(day) < 0 && (last == null || d.compareTo(last) > 0)) {
      last = d;
    }
  }
  if (last == null) return false;
  final ws = clock.settings.weekStart;
  final periods = statePeriodsFrom(before);
  for (var d = last.addDays(1); d.compareTo(day) < 0; d = d.addDays(1)) {
    final next = d.addDays(1);
    // A day a state period covers is never a missed day (R17, red line 10).
    if (h.at(d) case final item?
        when coverageForItem(
              item,
              d,
              periods,
              clock,
              quranInExcused: clock.settings.quranInExcused,
            ) !=
            Coverage.none) {
      continue;
    }
    if (h.at(d)?.repeat case TimesPerRepeat(:final period)
        when period == RepeatPeriod.week
            ? weekStartOf(next, ws) != next
            : next.day != 1) {
      continue; // not a period's last day
    }
    if (isDueOn(
      h,
      d,
      clock: clock,
      events: before,
      all: ctx.items,
      weekStart: ws,
    )) {
      return true;
    }
  }
  return false;
}

/// [f] in the words of plan 05's fact copy: `{rung}` is the rung's title on
/// [path] (a custom path's from [copy]), every other argument a number in
/// the user's digits. Null with no fact, no words for it, or a rung without
/// a title.
String? factWords(
  BuildContext context,
  RewardFact? f,
  PathDef? path,
  CopyPack copy,
) {
  final template = copy.facts[f?.templateId];
  if (f == null || template == null) return null;
  var s = context.pick(template);
  for (final MapEntry(:key, :value) in f.args.entries) {
    final rung = key == 'rung'
        ? path?.rungs.where((r) => r.id == value).firstOrNull
        : null;
    final word = key != 'rung'
        ? context.n(value)
        : rung == null
        ? ''
        : rungTitle(context, path!, rung, copy);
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
        // Its last tick reads 1 while the status still says forward. Under
        // reduce motion it stands half way, not animating.
        final v = controller.value;
        if (m == null || v >= 1 || (!controller.isAnimating && v <= 0)) {
          return const SizedBox.shrink();
        }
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
