import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../design/clay/edges.dart';
import '../../design/clay/slab.dart';
import '../../design/look.dart';
import '../../design/tokens.dart';
import 'cards/card_input.dart';
import 'cards/item_cards.dart';

/// "Add a task for today".
const addTaskKey = ValueKey('addTask');

/// Logs [kind] for [ref]: [key] is its occurrence, null for a pick.
typedef ListLog =
    Future<void> Function(
      ItemRef ref,
      String? key,
      EventKind kind, {
      double? amount,
    });

/// Every anytime item due today, the last card before the end: "2 of 6
/// left" over what is left by name; open, Intake / Habits / Tasks on a
/// recess with a shurafat edge, ticked inline. Amounts read "1.25 of 3 L"
/// with quick-add slabs; a critical dose has its three answers, never a
/// one-tap tick and never a game element (red line 4).
class TodaysListPanel extends StatefulWidget {
  const TodaysListPanel({
    super.key,
    required this.list,
    required this.ctx,
    required this.open,
    required this.onToggle,
    required this.onLater,
    required this.log,
  });
  final TodaysList list;
  final DayContext ctx;
  final bool open;
  final VoidCallback onToggle, onLater;
  final ListLog log;

  @override
  State<TodaysListPanel> createState() => _TodaysListPanelState();
}

class _TodaysListPanelState extends State<TodaysListPanel> {
  var _adding = false;

  /// Rows answered from here: one answer per row, until a write fails.
  final _sent = <String>{};

  DayContext get _ctx => widget.ctx;
  Item _item(TodayEntry e) => _ctx.items[e.ref.id]!.at(_ctx.mizanDay)!;

  Future<void> _once(TodayEntry e, EventKind kind) async {
    if (!_sent.add(e.occurrenceKey)) return;
    try {
      await widget.log(e.ref, e.occurrenceKey, kind);
    } catch (err) {
      debugPrint('Mizan: logging $kind failed: $err');
      _sent.remove(e.occurrenceKey); // the row can answer again
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), t = look.t, l = context.l10n;
    final list = widget.list;
    final all = [...list.intake, ...list.habits, ...list.tasks];
    final sections = [
      (l.listIntake, MizanKind.intake, list.intake),
      (l.listHabits, MizanKind.habit, list.habits),
      (l.listTasks, MizanKind.task, list.tasks),
    ];
    return CardShell(
      key: cardKey,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          look.text(
            l.todaysList,
            t.hero,
            weight: FontWeight.w600,
            display: true,
          ),
          look.text(
            l.listLeftOf(context.n(list.openCount), context.n(all.length)),
            t.body,
            color: look.muted,
          ),
          look.gap(4),
          // ponytail: no size animation; the wall's IntrinsicHeight
          // measures the end size, so a growing panel would overflow.
          Recess(
            look.shade,
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: t.space(4),
              vertical: t.space(3),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: widget.open
                  ? [
                      for (final (title, kind, entries) in sections)
                        if (entries.isNotEmpty) ...[
                          look.text(
                            title,
                            t.secondary,
                            weight: FontWeight.w600,
                          ),
                          for (final e in entries) _row(look, kind, e),
                          look.gap(3),
                        ],
                      _adder(look),
                    ]
                  : [
                      for (final (_, kind, entries) in sections)
                        for (final e in entries)
                          if (!e.done && e.answer == null)
                            tickRow(look, kind, _item(e).name, false, null),
                    ],
            ),
          ),
        ],
      ),
      footer: Row(
        children: [
          Expanded(
            flex: 3,
            child: look.slab(
              widget.open ? l.showLess : l.openList,
              widget.onToggle,
              key: primaryKey,
            ),
          ),
          look.gap(4),
          Expanded(flex: 2, child: look.link(l.notNow, widget.onLater)),
        ],
      ),
    );
  }

  Widget _row(Look look, MizanKind kind, TodayEntry e) {
    final item = _item(e), l = context.l10n, t = look.t;
    final target = e.target;
    if (item.critical) {
      // An answer is final here, as on the dose card: Skipped or Not sure
      // never offers Taken again, so a dose is never logged twice.
      final answer = e.answer;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tickRow(
            look,
            kind,
            item.name,
            e.done,
            null,
            detail: switch (answer) {
              EventKind.doseSkipped => l.skipped,
              EventKind.notSure => l.notSure,
              _ => null,
            },
          ),
          if (!e.done && answer == null)
            Padding(
              padding: EdgeInsetsDirectional.only(bottom: t.space(2)),
              child: even([
                for (final (label, k) in [
                  (l.taken, EventKind.taken),
                  (l.skipped, EventKind.doseSkipped),
                  (l.notSure, EventKind.notSure),
                ])
                  look.slab(label, () => _once(e, k), small: true, fit: true),
              ], look.gap(2)),
            ),
        ],
      );
    }
    if (item.amountType != AmountType.measure || target == null) {
      return tickRow(
        look,
        kind,
        item.name,
        e.done,
        e.done ? null : () => _once(e, EventKind.done),
      );
    }
    final unit = item.unit ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        tickRow(
          look,
          kind,
          item.name,
          e.done,
          null,
          detail: l.amountOf(
            context.qty(e.logged),
            context.qty(target),
            l.unitName(target, unit),
          ),
        ),
        if (!e.done)
          Padding(
            // Under the name, past the mark.
            padding: EdgeInsetsDirectional.only(
              start: rowMark + t.space(3),
              bottom: t.space(2),
            ),
            child: Wrap(
              spacing: t.space(2),
              runSpacing: t.space(2),
              children: [
                for (final q
                    in item.quickAdds.isEmpty ? const [1.0] : item.quickAdds)
                  look.slab(
                    plusAmount(context, q, unit),
                    () => widget.log(
                      e.ref,
                      e.occurrenceKey,
                      EventKind.amountAdded,
                      amount: q,
                    ),
                    small: true,
                  ),
              ],
            ),
          ),
      ],
    );
  }

  /// "Add a task for today": the open tasks to pick, up to
  /// [kTaskPicksPerDay]; past that, a quiet "Three for today".
  Widget _adder(Look look) {
    final l = context.l10n, day = _ctx.mizanDay, t = look.t;
    final picked = pickedToday(_ctx);
    final listed = {for (final e in widget.list.tasks) e.ref.id};
    final open = [
      for (final h in _ctx.items.values)
        if (isUntimedTask(h, day) &&
            !picked.contains(h.id) &&
            !listed.contains(h.id) &&
            !taskDone(_ctx, h))
          h.at(day)!,
    ]..sort((a, b) => a.name.compareTo(b.name));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        look.link(
          l.addTaskToday,
          () => setState(() => _adding = !_adding),
          key: addTaskKey,
        ),
        if (_adding)
          Padding(
            padding: EdgeInsetsDirectional.only(start: t.space(3)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // A refusal, never an error: ink, as everything here.
                if (picked.length >= kTaskPicksPerDay)
                  look.text(l.threeForToday, t.secondary)
                else if (open.isEmpty)
                  look.text(l.noOpenTasks, t.secondary)
                else
                  for (final i in open)
                    look.link(i.name, () {
                      setState(() => _adding = false);
                      widget.log(
                        ItemRef.item(i.id),
                        null,
                        EventKind.taskPicked,
                      );
                    }),
              ],
            ),
          ),
      ],
    );
  }
}

/// An untimed live task on [day], as the engine counts picks.
bool isUntimedTask(ItemHistory? h, CivilDate day) => switch (h?.at(day)) {
  final i? =>
    i.kind == ItemKind.task &&
        i.timings.firstOrNull is AnytimeTiming &&
        isLiveOn(h!, day),
  null => false,
};

/// Whether untimed task [h] is done for now: a once task by any `done`; a
/// recurring one by a `done` on or after the last day it came due, so it
/// comes back on its next (M2).
// ponytail: looks back a year at most for the last due day; a rarer
// repeat counts every done since its start.
bool taskDone(DayContext ctx, ItemHistory h) {
  final today = ctx.mizanDay, item = h.at(today);
  var since = item?.startDate ?? today;
  if (item != null && item.repeat is! OnceRepeat) {
    for (var d = today, i = 0; i < 366; d = d.addDays(-1), i++) {
      if (d.compareTo(item.startDate) < 0) break;
      if (isDueOn(
        h,
        d,
        clock: ctx.clock,
        events: ctx.events,
        all: ctx.items,
        weekStart: ctx.clock.settings.weekStart,
      )) {
        since = d;
        break;
      }
    }
  }
  return ctx.events
      .forRef(ItemRef.item(h.id))
      .any(
        (e) =>
            e.kind == EventKind.done &&
            (item?.repeat is OnceRepeat || e.mizanDay.compareTo(since) >= 0),
      );
}

/// The ids of the tasks picked for today: picks less unpicks, untimed live
/// tasks only. The engine honours the first [kTaskPicksPerDay].
Set<String> pickedToday(DayContext ctx) {
  final day = ctx.mizanDay, picked = <String>{};
  for (final e in ctx.events.onDay(day)) {
    if (e.kind == EventKind.taskPicked) picked.add(e.ref.id);
    if (e.kind == EventKind.taskUnpicked) picked.remove(e.ref.id);
  }
  return picked..retainWhere((id) => isUntimedTask(ctx.items[id], day));
}
