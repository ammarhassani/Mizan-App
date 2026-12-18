import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/day_context_loader.dart';
import '../../app/l10n_ext.dart';
import '../../app/now_controller.dart';
import '../../app/providers.dart';
import '../../app/ui_providers.dart';
import '../../design/look.dart';
import '../editor/item_editor.dart';
import '../editor/repeat_step.dart' show weekdayCodes;
import '../editor/stop_link.dart';
import '../wall.dart';

const graduateKey = ValueKey('graduate');
const stepUpKey = ValueKey('stepUp');
const declineStepUpKey = ValueKey('declineStepUp');
ValueKey<String> modeKey(ItemMode m) => ValueKey('mode-${m.name}');

/// The path id of a custom habit's generated path (spec §6.8).
const kCustomPath = 'custom';

/// How long a declined step-up offer stays away.
const kStepUpQuietDays = 14;

/// [e]'s path: bundled content, or for a custom habit the path generated
/// from its unit, enrollment floor and cadence.
// ponytail: regenerated from the habit as it stands, so an edit to its
// repeat reshapes the ladder; store the generated path if that matters.
PathDef? pathOf(ContentBundle content, PathEnrollment? e, Item item) =>
    e == null
    ? null
    : content.paths[e.pathId] ??
          (e.pathId == kCustomPath
              ? generateCustomPath(
                  id: kCustomPath,
                  unit: item.unit ?? 'days',
                  floor: e.floor,
                  cadence: naturalUnitOf(item.repeat),
                )
              : null);

/// A custom habit's floor: its count a week or month for a yes/no habit,
/// else its amount, else 1.
double customFloor(Item i) => switch (i.repeat) {
  TimesPerRepeat(:final count) when i.amountType == AmountType.tick =>
    count.toDouble(),
  _ => i.target ?? 1,
};

/// [i] at [floor] (R9): a preset habit (its own preset, or the one of the
/// path [pathId]) rebuilt through `toItem(floor:)` with its name, time and
/// preset kept; a custom one's count a week or month, or its amount. Null
/// when the floor cannot be written on it.
Item? atFloor(Item i, double floor, PresetPack pack, {String? pathId}) {
  final path = pathId ?? i.details['pathId'];
  final p =
      pack.habits.where((p) => p.id == i.details['presetId']).firstOrNull ??
      pack.habits
          .where((p) => p.pathId != null && p.pathId == path)
          .firstOrNull;
  if (p != null) {
    if (!p.floors.contains(floor)) return null;
    return buildItem(
      EditorDraft.of(i)
        ..presetId = p.id
        ..setFloor(pack, floor),
    );
  }
  return switch (i.repeat) {
    TimesPerRepeat(:final period) when i.amountType == AmountType.tick =>
      floor > (period == RepeatPeriod.week ? 7 : 28)
          ? null
          : i.copyWith(repeat: TimesPerRepeat(floor.round(), period)),
    _ => i.target == null ? null : i.copyWith(target: floor),
  };
}

/// A floor in words, from the habit at that floor (R9): on a frequency path
/// the count in its own repeat ("3 times a week", "on Monday"), else the
/// day's amount in [unit] ("2 pages").
String floorWords(BuildContext context, Item i, double floor, String unit) {
  final l = context.l10n;
  return switch (i.repeat) {
    TimesPerRepeat(:final count, :final period) => l.timesPer(
      period.name,
      count,
      context.n(count),
    ),
    WeekdaysRepeat(:final weekdays) => l.onWeekdays(
      context.joinList([
        for (final w in weekdays.toList()..sort())
          l.weekday(weekdayCodes[w - 1]),
      ]),
    ),
    MonthlyHijriRepeat(:final days) => l.onHijriDays(
      days.length,
      context.joinList([for (final d in days.toList()..sort()) context.n(d)]),
    ),
    _ => '${context.qty(floor)} ${l.unitName(floor, unit)}',
  };
}

/// The if-then plan (spec §6.7): "After Fajr, I will read 1 page", or the
/// plan alone for a habit with nothing to come after; [items] name a
/// commitment or an item it comes after.
String planWords(
  BuildContext context,
  PathDef def,
  Item i,
  double floor,
  Map<String, ItemHistory> items,
) {
  final l = context.l10n;
  final what = l.habitPlan(def.id, floorWords(context, i, floor, def.unit));
  final after = [
    for (final t in i.timings)
      if (t case AfterEventTiming(:final anchor)) anchor,
  ];
  return switch (after) {
    [] => what,
    // One anchor as the shared helper words it ("After sunrise").
    [final a] => l.ifThen(context.afterAnchor(a, items), what),
    _ => l.ifThen(
      l.afterAnchor(
        context.joinList([for (final a in after) context.anchorName(a, items)]),
      ),
      what,
    ),
  };
}

/// [r]'s title; a custom path's from the bundled copy, counted in days.
String rungTitle(BuildContext context, PathDef def, RungDef r, CopyPack copy) {
  final t = context.pick(r.title);
  if (t.isNotEmpty || def.id != kCustomPath) return t;
  final l = context.l10n;
  return context
      .pick(copy.customRung)
      .replaceAll('{target}', context.qty(r.target))
      .replaceAll('{unit}', l.unitName(r.target, 'days'))
      .replaceAll('{period}', l.aMonth);
}

/// Where [e] stands on [def] (spec §6.8): the rung and its step; then early
/// in the rung the progress made, near its end what remains, for an amount
/// at the floor in force ("At 10 verses a night, about 9 nights to go").
List<String> rungWords(
  BuildContext context,
  PathDef def,
  PathEnrollment e,
  ItemHistory h,
  DayContext ctx,
  CopyPack copy,
) {
  final l = context.l10n;
  final p = pathProgress(
    def,
    e,
    item: h,
    events: ctx.events,
    clock: ctx.clock,
    today: ctx.mizanDay,
  );
  if (p.complete) return [l.pathDone];
  final r = def.rungs[p.rungIndex];
  final of = r.steps.length, n = (p.stepIndex + 1).clamp(1, of);
  final title = rungTitle(context, def, r, copy);
  final v = p.rungValue, early = v < r.target / 2;
  String? frame;
  if (r.measure == RungMeasure.frequency) {
    final k = (early ? v : r.target - v).round();
    final w = l.timesCount(k, context.n(k));
    if (k > 0) frame = early ? l.rungSoFar(w) : l.rungToGo(w);
  } else if (early) {
    if (v > 0) {
      frame = l.rungSoFar('${context.qty(v)} ${l.unitName(v, def.unit)}');
    }
  } else {
    final floor = currentFloor(e, ctx.events);
    final days = ((r.target - v) / floor).ceil();
    frame = l.paceLeft(
      h.latest.tags.contains(kTagNight) ? 'night' : 'day',
      days,
      context.n(days),
      '${context.qty(floor)} ${l.unitName(floor, def.unit)}',
    );
  }
  return [
    title.isEmpty
        ? context.n(l.factStepReached(n, of))
        : l.pathStep(title, context.n(n), context.n(of)),
    ?frame,
  ];
}

/// [item] as [h]'s revision from [today], or from its latest revision's day
/// when that is later.
Future<void> revise(WidgetRef ref, ItemHistory h, Item item, CivilDate today) {
  final since = h.revisions.last.effectiveFrom;
  return ref
      .read(itemRepositoryProvider)
      .update(item, today.compareTo(since) < 0 ? since : today);
}

/// [h] kept at [floor] on [def] from today (R45): rebuilt as [item] in a
/// revision from today; enrolled at [floor] when it had no enrollment, else
/// a `stepUpAccepted` with [floor] when the floor in force changes. The
/// enrollment's own floor stays: earlier bare completions keep their size,
/// so progress never moves back (spec §6.8).
Future<void> keepAtFloor(
  WidgetRef ref, {
  required ItemHistory h,
  required Item item,
  required PathDef def,
  required PathEnrollment? e,
  required double floor,
  required DayContext ctx,
}) async {
  final today = ctx.mizanDay;
  if (item != h.latest) await revise(ref, h, item, today);
  if (e == null) {
    await ref
        .read(enrollmentRepositoryProvider)
        .enroll(
          PathEnrollment(
            itemId: h.id,
            pathId: def.id,
            contentVersion: def.version,
            floor: floor,
            startedOn: today,
          ),
        );
  } else if (currentFloor(e, ctx.events) != floor) {
    await (await ref.read(
      logActionsProvider.future,
    )).log(EventKind.stepUpAccepted, ref: ItemRef.item(h.id), amount: floor);
  }
}

/// One habit (spec §6.7–§6.10): rolling consistency with its reserves, the
/// runs (not in Calm mode), where it stands on its path, a quiet step-up
/// offer, the graduation offer when earned, its mode, and Stop. "Just mark
/// done, no numbers" hides every count.
class HabitScreen extends ConsumerStatefulWidget {
  const HabitScreen(this.itemId, {super.key});
  final String itemId;

  @override
  ConsumerState<HabitScreen> createState() => _HabitScreenState();
}

class _HabitScreenState extends ConsumerState<HabitScreen> {
  var _busy = false;

  /// One write at a time: a second tap waits for nothing.
  Future<void> _run(Future<void> Function() write) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await write();
    } catch (e) {
      debugPrint('Mizan: changing ${widget.itemId} failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ponytail: rebuilt on every minute tick, recounting consistency;
    // watch a day-level provider if that shows in profiles.
    final view = ref.watch(nowViewProvider).value;
    final content = ref.watch(contentProvider).value;
    final enrolled = ref.watch(enrollmentsProvider).value;
    final prefs = ref.watch(notificationPrefsProvider).value;
    final declines = ref.watch(stepUpDeclinesProvider).value;
    final novel = ref.watch(noveltyOpenProvider).value;
    final h = view?.ctx.items[widget.itemId];
    if (view == null ||
        content == null ||
        enrolled == null ||
        prefs == null ||
        declines == null ||
        novel == null ||
        h == null ||
        h.latest.kind != ItemKind.habit) {
      return const WallScreen(children: []);
    }
    final ctx = view.ctx, today = ctx.mizanDay, item = h.latest;
    final look = Look.of(context), t = look.t, l = context.l10n;
    final s = ctx.clock.settings;
    final periods = statePeriodsFrom(ctx.events);
    final c = consistencyFor(
      h,
      today,
      events: ctx.events,
      periods: periods,
      clock: ctx.clock,
      all: ctx.items,
      weekStart: s.weekStart,
      quranInExcused: s.quranInExcused,
    );
    final unit = switch (naturalUnitOf(item.repeat)) {
      NaturalUnit.day => 'day',
      NaturalUnit.week => 'week',
      _ => 'month',
    };
    String span(int k) => l.unitSpan(unit, k, context.n(k));

    final e = enrolled[h.id];
    final def = pathOf(content, e, item);
    // The quiet offer: eligible, not declined in the last 14 days, within
    // the Sunnah ceilings, and a floor the habit can take; a size is a
    // number, so none while kept without numbers. Never applied without the
    // tap (red line 8).
    final numbers = item.mode != ItemMode.noNumbers;
    Item? up;
    double? next;
    if (def != null && e != null && numbers) {
      next = def.floors
          .where((f) => f > currentFloor(e, ctx.events))
          .where(def.ceilings.allows)
          .firstOrNull;
      final no = declines[h.id];
      if (next != null &&
          novel &&
          (no == null || no.daysUntil(today) >= kStepUpQuietDays) &&
          stepUpEligible(def, e, c, today, events: ctx.events)) {
        up = atFloor(item, next, content.presets, pathId: def.id);
      }
    }
    final graduate =
        item.mode != ItemMode.graduated &&
        c.done >= kGraduationDone &&
        graduationEligible(
          h,
          c,
          today,
          onTimeOfLast28: onTimeUnits(
            h,
            today,
            events: ctx.events,
            periods: periods,
            clock: ctx.clock,
            all: ctx.items,
            weekStart: s.weekStart,
            quranInExcused: s.quranInExcused,
          ),
        );

    Widget line(String v, {bool quiet = false}) => look.text(
      v,
      quiet ? t.secondary : t.body,
      color: quiet ? look.muted : null,
    );

    return WallScreen(
      children: [
        look.text(item.name, t.title, weight: FontWeight.w600),
        if (item.mode == ItemMode.graduated) ...[
          look.gap(1),
          line(l.graduatedNote, quiet: true),
        ],
        if (numbers) ...[
          look.gap(5),
          line(l.consistencyLine(context.n(c.done), span(c.of))),
          look.gap(1),
          line(
            l.reservesLeft(c.reservesLeft, context.n(c.reservesLeft)),
            quiet: true,
          ),
          // Runs are private, and Calm mode keeps them out of sight; a run
          // of none would read as one broken (red line 6).
          if (!prefs.calmMode) ...[
            if (c.currentRun > 0)
              line(l.runNow(span(c.currentRun)), quiet: true),
            if (c.longestRun > 0)
              line(l.runLongest(span(c.longestRun)), quiet: true),
          ],
          if (def != null && e != null) ...[
            look.gap(5),
            for (final w in rungWords(context, def, e, h, ctx, content.copy))
              line(w),
          ],
        ],
        if (up != null) ...[
          look.gap(5),
          line(l.readyFor(floorWords(context, up, next!, def!.unit))),
          look.gap(2),
          look.slab(
            l.stepUpYes,
            () => _run(
              () => keepAtFloor(
                ref,
                h: h,
                item: up!,
                def: def,
                e: e,
                floor: next!,
                ctx: ctx,
              ),
            ),
            key: stepUpKey,
            small: true,
          ),
          look.link(
            l.notNow,
            () => _run(
              () => ref
                  .read(settingsRepositoryProvider)
                  .declineStepUp(h.id, today),
            ),
            key: declineStepUpKey,
          ),
        ],
        if (graduate) ...[
          look.gap(5),
          line(l.graduateWhy),
          look.gap(2),
          look.slab(
            l.graduate,
            () => _run(
              () => revise(
                ref,
                h,
                item.copyWith(mode: ItemMode.graduated),
                today,
              ),
            ),
            key: graduateKey,
            small: true,
          ),
        ],
        look.gap(5),
        line(l.habitModeTitle, quiet: true),
        look.gap(2),
        look.choices(
          [
            (ItemMode.normal, l.modeNormal),
            (ItemMode.noNumbers, l.modeNoNumbers),
            (ItemMode.paused, l.modePaused),
          ],
          (m) => m == item.mode,
          (m) {
            if (m != item.mode) {
              _run(() => revise(ref, h, item.copyWith(mode: m), today));
            }
          },
          keyOf: modeKey,
        ),
        look.gap(5),
        StopLink(
          onStop: () async {
            await stopItem(ref, h, today);
            if (context.mounted) Navigator.pop(context);
          },
        ),
      ],
    );
  }
}
