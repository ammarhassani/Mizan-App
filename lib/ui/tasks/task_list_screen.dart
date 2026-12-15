import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../app/now_controller.dart';
import '../../app/ui_providers.dart';
import '../../design/look.dart';
import '../../design/tokens.dart';
import '../day/plan.dart' show weekdayWord;
import '../editor/item_editor.dart';
import '../now/cards/item_cards.dart';
import '../now/todays_list.dart';
import '../wall.dart';

const newTaskKey = ValueKey('newTask');
ValueKey<String> pickKey(String id) => ValueKey('pick-$id');
ValueKey<String> unpickKey(String id) => ValueKey('unpick-$id');
ValueKey<String> timedKey(String id) => ValueKey('timed-$id');
ValueKey<String> editTaskKey(String id) => ValueKey('editTask-$id');

/// Tasks: what is for today (the picks, at most three, and whatever is due),
/// what is still open (rolling forward quietly, oldest first) and the timed
/// ones in the next seven days. Done is written with the occurrence key the
/// Now queue holds for it. Each task's Edit opens its editor (where it can
/// be stopped).
class TaskListScreen extends ConsumerStatefulWidget {
  const TaskListScreen({super.key});

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  /// A fourth pick was refused: say so, quietly.
  var _full = false;

  /// Occurrences answered from here: one answer each, until a write fails.
  final _sent = <String>{};

  Future<bool> _write(EventKind kind, String id, {String? key}) async {
    try {
      final a = await ref.read(logActionsProvider.future);
      await a.log(kind, ref: ItemRef.item(id), occurrenceKey: key);
      return true;
    } catch (err) {
      debugPrint('Mizan: logging $kind failed: $err');
      if (key != null) _sent.remove(key); // the row can answer again
      return false;
    }
  }

  void _done(String id, String key) {
    if (_sent.add(key)) _write(EventKind.done, id, key: key);
  }

  /// Picks written but not yet seen back: a quick second tap counts them.
  final _pending = <String>{};

  Future<void> _pick(String id, Set<String> picked) async {
    if (_pending.contains(id)) return;
    if (picked.length + _pending.difference(picked).length >=
        kTaskPicksPerDay) {
      setState(() => _full = true);
      return;
    }
    setState(() => _full = false);
    _pending.add(id);
    // Kept until the picks seen back include it (build), or the write fails.
    if (!await _write(EventKind.taskPicked, id)) _pending.remove(id);
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), t = look.t, l = context.l10n;
    final view = ref.watch(nowViewProvider).value;
    final head = look.text(l.menuTasks, t.title, weight: FontWeight.w600);
    final add = look.slab(
      l.newTask,
      () => showItemEditor(context, kind: ItemKind.task),
      key: newTaskKey,
      accent: true,
    );
    if (view == null) {
      return WallScreen(children: [head, look.gap(6), add]);
    }
    final ctx = view.ctx, day = ctx.mizanDay;
    final entries = view.queue.todaysList.tasks;
    final picked = pickedToday(ctx);
    _pending.removeAll(picked);
    final listed = {for (final e in entries) e.ref.id};
    bool isDone(String id) => ctx.events
        .forRef(ItemRef.item(id))
        .any((e) => e.kind == EventKind.done);
    final open =
        [
          for (final h in ctx.items.values)
            if (isUntimedTask(h, day) &&
                !listed.contains(h.id) &&
                !isDone(h.id))
              h.at(day)!,
        ]..sort((a, b) {
          final c = a.startDate.compareTo(b.startDate);
          return c != 0 ? c : a.name.compareTo(b.name);
        });
    final soon = _comingUp(ctx, view.now);
    final cards = {for (final c in view.queue.cards) c.occurrenceKey};
    final inset = rowMark + t.space(3);

    Widget section(String title) => Padding(
      padding: EdgeInsetsDirectional.only(top: t.space(5), bottom: t.space(1)),
      child: look.text(title, t.secondary, weight: FontWeight.w600),
    );
    // Under a task's row, past its mark: [links], then Edit.
    Widget under(String id, [List<Widget> links = const []]) => Padding(
      padding: EdgeInsetsDirectional.only(start: inset),
      child: Wrap(
        spacing: t.space(4),
        children: [
          ...links,
          look.link(
            l.edit,
            () => showItemEditor(context, itemId: id),
            key: editTaskKey(id),
          ),
        ],
      ),
    );

    return WallScreen(
      children: [
        head,
        if (entries.isNotEmpty) ...[
          section(l.tasksForToday),
          for (final e in entries)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                tickRow(
                  look,
                  MizanKind.task,
                  ctx.items[e.ref.id]!.at(day)!.name,
                  e.done,
                  e.done ? null : () => _done(e.ref.id, e.occurrenceKey),
                  detail: ctx.items[e.ref.id]!.at(day)!.deadline == day
                      ? l.dueToday
                      : null,
                ),
                under(e.ref.id, [
                  if (!e.done && picked.contains(e.ref.id))
                    look.link(
                      l.notToday,
                      () => _write(EventKind.taskUnpicked, e.ref.id),
                      key: unpickKey(e.ref.id),
                    ),
                ]),
              ],
            ),
        ],
        if (open.isNotEmpty) ...[
          section(l.tasksStillOpen),
          for (final i in open)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                tickRow(
                  look,
                  MizanKind.task,
                  i.name,
                  false,
                  // The key the engine gives an untimed task today.
                  () => _done(i.id, occurrenceKey(ItemRef.item(i.id), day, 0)),
                ),
                under(i.id, [
                  look.link(
                    l.pickForToday,
                    () => _pick(i.id, picked),
                    key: pickKey(i.id),
                  ),
                ]),
              ],
            ),
          if (_full) look.text(l.threeForToday, t.secondary, color: look.muted),
        ],
        if (soon.isNotEmpty) ...[
          section(l.tasksComingUp),
          for (final (o, name) in soon) ...[
            tickRow(
              look,
              MizanKind.task,
              name,
              false,
              cards.contains(o.key) ? () => _done(o.ref.id, o.key) : null,
              detail: _when(ctx, o),
            ).keyed(timedKey(o.ref.id)),
            under(o.ref.id),
          ],
        ],
        if (entries.isEmpty && open.isEmpty && soon.isEmpty) ...[
          look.gap(3),
          look.text(l.tasksNone, t.body, color: look.muted),
        ],
        look.gap(6),
        add,
      ],
    );
  }

  /// "Monday at 16:30": the task's own time, not its reminder's earlier one.
  String _when(DayContext ctx, Occurrence o) {
    final lead = o.timing is FixedTiming
        ? ctx.items[o.ref.id]!.latest.reminderLead ?? Duration.zero
        : Duration.zero;
    final t = o.start!.add(lead);
    return context.l10n.taskWhen(
      weekdayWord(context.l10n, ctx.clock.mizanDayOf(t)),
      context.hm(t),
    );
  }

  /// Each timed task's next unanswered occurrence in the coming seven days,
  /// soonest first.
  List<(Occurrence, String)> _comingUp(DayContext ctx, DateTime now) {
    final timed = [
      for (final h in ctx.items.values)
        if (h.latest.kind == ItemKind.task &&
            !h.latest.archived &&
            h.latest.timings.firstOrNull is! AnytimeTiming)
          h,
    ];
    final next = <String, Occurrence>{};
    for (var d = 0; d < 7; d++) {
      for (final o in expandOccurrences(
        ctx.mizanDay.addDays(d),
        items: timed,
        clock: ctx.clock,
        events: ctx.events,
        weekStart: ctx.clock.settings.weekStart,
      )) {
        final answered = ctx.events
            .forOccurrence(o.key)
            .any(
              (e) => e.kind == EventKind.done || e.kind == EventKind.skipped,
            );
        if (o.start != null && !answered) next.putIfAbsent(o.ref.id, () => o);
      }
    }
    return [for (final o in next.values) (o, ctx.items[o.ref.id]!.latest.name)]
      ..sort((a, b) => a.$1.start!.compareTo(b.$1.start!));
  }
}

extension on Widget {
  Widget keyed(Key k) => KeyedSubtree(key: k, child: this);
}
