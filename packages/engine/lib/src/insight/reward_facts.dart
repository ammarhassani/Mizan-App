import 'package:collection/collection.dart';

import '../core/civil_date.dart';
import '../core/hijri.dart';
import '../grace/consistency.dart';
import '../grace/state_periods.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../now/day_context.dart';
import '../paths/path_def.dart';
import '../paths/path_progress.dart';
import '../schedule/repeat_eval.dart';

/// A true statement about the user's own progress (spec §6.10); the UI picks
/// the words by [templateId] and fills them from [args].
final class RewardFact {
  final String templateId;
  final Map<String, Object> args;
  const RewardFact(this.templateId, this.args);

  @override
  bool operator ==(Object other) =>
      other is RewardFact &&
      other.templateId == templateId &&
      const DeepCollectionEquality().equals(other.args, args);
  @override
  int get hashCode =>
      Object.hash(templateId, const DeepCollectionEquality().hash(args));
  @override
  String toString() => 'RewardFact($templateId $args)';
}

/// The fact to show for [completion] (already in `ctx.events`), or null.
/// Habits only (red line 4). First applicable: rungDone, stepReached,
/// bestRun, countSinceRamadan, countSinceMonth.
RewardFact? rewardFactFor(
  LogEvent completion, {
  required ItemHistory item,
  required DayContext ctx,
  PathDef? path,
  PathEnrollment? enrollment,
}) {
  if (item.latest.kind != ItemKind.habit ||
      completion.ref != ItemRef.item(item.id) ||
      !const {
        EventKind.done,
        EventKind.partial,
        EventKind.amountAdded,
      }.contains(completion.kind)) {
    return null;
  }
  final day = completion.mizanDay;
  final after = ctx.events;
  if (!after.events.any((e) => e.id == completion.id)) return null;
  final before = EffectiveEvents(
    after.events.where((e) => e.id != completion.id).toList(),
  );

  if (path != null && enrollment != null) {
    PathProgress at(EffectiveEvents ev) => pathProgress(
      path,
      enrollment,
      item: item,
      events: ev,
      clock: ctx.clock,
      today: day,
    );
    final a = at(after), b = at(before);
    if (a.completedRungs > b.completedRungs) {
      return RewardFact('rungDone', {
        'rung': path.rungs[a.completedRungs - 1].id,
      });
    }
    if (a.rungIndex == b.rungIndex && a.stepIndex > b.stepIndex) {
      return RewardFact('stepReached', {
        'step': a.stepIndex,
        'of': path.rungs[a.rungIndex].steps.length,
      });
    }
  }

  final all = {...ctx.items, item.id: item};
  Consistency cons(EffectiveEvents ev) => consistencyFor(
    item,
    day,
    events: ev,
    periods: statePeriodsFrom(ev),
    clock: ctx.clock,
    all: all,
    weekStart: ctx.clock.settings.weekStart,
    quranInExcused: ctx.clock.settings.quranInExcused,
  );
  final run = cons(after).currentRun;
  if (run >= 2 && run > cons(before).longestRun) {
    return RewardFact('bestRun', {'run': run});
  }

  int since(CivilDate from) {
    final credited = creditedDays(item, after, ctx.clock);
    return credited
        .where((d) => d.compareTo(from) >= 0 && d.compareTo(day) <= 0)
        .length;
  }

  final off = ctx.clock.settings.hijriOffsetDays;
  final hijri = ctx.clock.hijriDaytime(day);
  // Ramadan momentum carries into Shawwal and Dhul Qadah only (R72).
  if (hijri.month >= 9 && hijri.month <= 11) {
    final n = since(civilOf(HijriDate(hijri.year, 9, 1), offsetDays: off));
    if (n > 0) return RewardFact('countSinceRamadan', {'n': n});
  }
  final n = since(
    civilOf(HijriDate(hijri.year, hijri.month, 1), offsetDays: off),
  );
  return n > 0 ? RewardFact('countSinceMonth', {'n': n}) : null;
}
