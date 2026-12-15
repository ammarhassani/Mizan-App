import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/day_context_loader.dart';
import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/ui_providers.dart';
import '../../design/clay/carved_squares.dart';
import '../../design/look.dart';
import '../day/plan.dart' show dateWords, weekdayWord;
import '../habits/habit_screen.dart' show pathOf, rungWords;
import '../wall.dart';

ValueKey<String> habitKey(String id) => ValueKey('stats-habit-$id');
ValueKey<String> intakeKey(String id) => ValueKey('stats-intake-$id');
ValueKey<String> axiomKey(String id) => ValueKey('stats-axiom-$id');
const wellbeingAnswersKey = ValueKey('stats-wellbeing');

/// The second layer (spec §6.13): descriptive, compared only with the
/// user's own past. Per habit its rolling consistency, the units that count
/// as carved squares, its longest run (not in Calm mode), its path, last
/// month's and the Ramadans' recaps; intake amounts and consistency, a
/// critical dose as a neutral log; commitment hours; tasks; the wellbeing
/// answers. No score, no percentage; prayers are only in the muhasabah.
class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ponytail: recounts every habit's whole history on each minute tick;
    // watch a day-level provider if that shows in profiles.
    final view = ref.watch(nowViewProvider).value;
    final content = ref.watch(contentProvider).value;
    final enrolled = ref.watch(enrollmentsProvider).value;
    final prefs = ref.watch(notificationPrefsProvider).value;
    if (view == null || content == null || enrolled == null || prefs == null) {
      return const WallScreen(children: []);
    }
    final ctx = view.ctx, today = ctx.mizanDay;
    final look = Look.of(context), t = look.t, l = context.l10n;
    // A habit kept without numbers shows none here either.
    final byKind = <ItemKind, List<ItemHistory>>{};
    for (final h in ctx.items.values) {
      if (!h.latest.archived && h.latest.mode != ItemMode.noNumbers) {
        (byKind[h.latest.kind] ??= []).add(h);
      }
    }
    final answers = [
      for (final e in ctx.events.events)
        if (e.kind == EventKind.wellbeingCheck)
          switch (e.payload['answer']) {
            'helps' => (e.mizanDay, l.wellbeingHelps),
            'pressures' => (e.mizanDay, l.wellbeingPressures),
            _ => null, // "Not now" is no answer
          },
    ].nonNulls.toList();
    final tasks = byKind[ItemKind.task] ?? const [];
    final ts = taskStats(
      tasks,
      today.addDays(-27),
      today,
      ctx.events,
      clock: ctx.clock,
      all: ctx.items,
    );

    Widget heading(String v) => Padding(
      padding: EdgeInsetsDirectional.only(top: t.space(6)),
      child: look.text(v, t.title, weight: FontWeight.w600),
    );
    Widget line(String v) => look.text(v, t.secondary, color: look.muted);

    return WallScreen(
      children: [
        look.text(l.menuStats, t.title, weight: FontWeight.w600),
        if (byKind[ItemKind.habit] case final habits?) ...[
          heading(l.menuHabits),
          for (final h in habits)
            _habit(context, h, ctx, content, enrolled[h.id], prefs.calmMode),
        ],
        if (byKind[ItemKind.intake] case final intakes?) ...[
          heading(l.statsIntake),
          for (final h in intakes) _intake(context, h, ctx),
        ],
        if (byKind[ItemKind.axiom] case final axioms?) ...[
          heading(l.statsCommitments),
          for (final h in axioms) _axiom(context, h, ctx),
        ],
        if (tasks.isNotEmpty) ...[
          heading(l.menuTasks),
          line(l.last4Weeks),
          look.text(l.tasksDone(ts.done, context.n(ts.done)), t.body),
          look.text(
            l.appointmentsKept(
              ts.appointmentsKept,
              context.n(ts.appointmentsKept),
            ),
            t.body,
          ),
          look.text(l.rescheduledCount(context.n(ts.rescheduled)), t.body),
        ],
        if (answers.isNotEmpty) ...[
          heading(l.wellbeingQuestion),
          Column(
            key: wellbeingAnswersKey,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (d, a) in answers)
                look.text(l.labelled(dateWords(l, d, context.n), a), t.body),
            ],
          ),
        ],
      ],
    );
  }

  /// A block of lines under [title], keyed for the tests.
  Widget _block(BuildContext context, Key key, String title, List<Widget> c) {
    final look = Look.of(context);
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [look.gap(4), look.text(title, look.t.body), ...c],
    );
  }

  Widget _habit(
    BuildContext context,
    ItemHistory h,
    DayContext ctx,
    ContentBundle content,
    PathEnrollment? e,
    bool calm,
  ) {
    final look = Look.of(context), t = look.t, l = context.l10n;
    final today = ctx.mizanDay, s = ctx.clock.settings;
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
    final units = consistencyUnits(
      h,
      today,
      events: ctx.events,
      periods: periods,
      clock: ctx.clock,
      all: ctx.items,
      weekStart: s.weekStart,
      quranInExcused: s.quranInExcused,
    );
    // The units that count, as in "of the last 28": one a day a state
    // hides (Excused) is not among them, so it leaves no gap.
    final cells = [
      for (final u in units)
        if (u.eligible) u.ok,
    ];
    final unit = switch (naturalUnitOf(h.latest.repeat)) {
      NaturalUnit.day => 'day',
      NaturalUnit.week => 'week',
      _ => 'month',
    };
    String span(int k) => l.unitSpan(unit, k, context.n(k));
    final def = pathOf(content, e, h.latest);

    // Last Hijri month, the latest Ramadan begun and the one before it.
    final now = ctx.clock.hijriDaytime(today);
    final ramadan = now.month >= 9 ? now.year : now.year - 1;
    final recaps = {
      now.month == 1 ? (now.year - 1, 12) : (now.year, now.month - 1),
      (ramadan, 9),
      (ramadan - 1, 9),
    };
    Widget quiet(String v) => look.text(v, t.secondary, color: look.muted);

    return _block(context, habitKey(h.id), h.latest.name, [
      if (c.of > 0)
        look.text(
          l.consistencyLine(context.n(c.done), span(c.of)),
          t.secondary,
        ),
      if (cells.isNotEmpty) ...[
        look.gap(1),
        CarvedSquares(
          cells.sublist(math.max(0, cells.length - kConsistencyWindow)),
          fill: look.ink,
          recess: look.shade,
        ),
        look.gap(1),
      ],
      // Runs are private, and Calm mode keeps them out of sight; a run of
      // none would read as one broken (red line 6).
      if (!calm && c.longestRun > 0) quiet(l.runLongest(span(c.longestRun))),
      if (def != null && e != null)
        for (final w in rungWords(context, def, e, h, ctx, content.copy))
          quiet(w),
      for (final (y, m) in recaps)
        // Days kept only, never "of" how many: a denominator would let
        // the days a state hides (Excused) be counted back (R32).
        if (hijriMonthRecap(units, y, m, clock: ctx.clock).done case final done
            when done > 0)
          quiet(
            l.labelled(
              l.hijriMonthYear(l.hijriMonth('m$m'), context.n(y)),
              span(done),
            ),
          ),
    ]);
  }

  Widget _intake(BuildContext context, ItemHistory h, DayContext ctx) {
    final look = Look.of(context), t = look.t, l = context.l10n;
    final today = ctx.mizanDay, item = h.latest;
    Widget quiet(String v) => look.text(v, t.secondary, color: look.muted);
    final week = today.addDays(-6);

    if (item.critical) {
      // A neutral log of the last 7 days' answers: no count, no run.
      return _block(context, intakeKey(h.id), item.name, [
        for (final e in ctx.events.forRef(ItemRef.item(h.id)).toList().reversed)
          if (e.mizanDay.compareTo(week) >= 0)
            if (switch (e.kind) {
                  EventKind.taken => l.taken,
                  EventKind.doseSkipped || EventKind.skipped => l.skipped,
                  EventKind.notSure => l.notSure,
                  _ => null,
                }
                case final answer?)
              quiet(
                l.labelled(
                  '${weekdayWord(l, e.mizanDay)} '
                  '${context.hm(tz.TZDateTime.from(e.occurredAtUtc, ctx.clock.loc.zone))}',
                  answer,
                ),
              ),
      ]);
    }

    final start = item.startDate;
    CivilDate from(CivilDate d) => d.compareTo(start) < 0 ? start : d;
    // Days it was due, today only once met (never judged before).
    final days = [
      for (final s in intakeStats(
        h,
        from(today.addDays(-27)),
        today,
        ctx.events,
      ))
        if (isDueOn(
              h,
              s.day,
              clock: ctx.clock,
              events: ctx.events,
              all: ctx.items,
              weekStart: ctx.clock.settings.weekStart,
            ) &&
            (s.day != today || s.met))
          s,
    ];
    final met = days.where((s) => s.met).length;
    final unit = item.unit;
    return _block(context, intakeKey(h.id), item.name, [
      if (days.isNotEmpty)
        look.text(
          l.consistencyLine(
            context.n(met),
            l.unitSpan('day', days.length, context.n(days.length)),
          ),
          t.secondary,
        ),
      if (unit != null)
        for (final s in intakeStats(h, from(week), today, ctx.events).reversed)
          quiet(
            l.labelled(
              weekdayWord(l, s.day),
              '${context.qty(s.amount)} ${l.unitName(s.amount, unit)}',
            ),
          ),
    ]);
  }

  Widget _axiom(BuildContext context, ItemHistory h, DayContext ctx) {
    final look = Look.of(context), t = look.t, l = context.l10n;
    final today = ctx.mizanDay;
    final week = weekStartOf(today, ctx.clock.settings.weekStart);
    String hours(CivilDate from, CivilDate to) {
      final n =
          (axiomTime(
                    h,
                    from,
                    to,
                    clock: ctx.clock,
                    events: ctx.events,
                  ).inMinutes /
                  60)
              .round();
      return l.hoursSpan(n, context.n(n));
    }

    final changed = [
      for (
        var d = today.addDays(-27);
        d.compareTo(today) <= 0;
        d = d.addDays(1)
      )
        if (axiomExceptionOn(h.id, d, ctx.events) != null) d,
    ].length;
    return _block(context, axiomKey(h.id), h.latest.name, [
      look.text(l.labelled(l.thisWeek, hours(week, today)), t.secondary),
      look.text(
        l.labelled(l.lastWeek, hours(week.addDays(-7), week.addDays(-1))),
        t.secondary,
      ),
      look.text(
        l.daysChanged(changed, context.n(changed)),
        t.secondary,
        color: look.muted,
      ),
    ]);
  }
}
