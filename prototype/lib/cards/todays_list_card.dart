import 'package:flutter/material.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../tokens.dart';
import 'card_shell.dart';

/// Every anytime item due today on one card, last before the end card.
/// Collapsed: "2 of 6 left" and the names. Open: Intake / Habits / Tasks,
/// ticked inline; amounts show progress and quick-add chips.
class TodaysListCard extends StatelessWidget {
  const TodaysListCard({
    super.key,
    required this.look,
    required this.ctx,
    required this.list,
    required this.open,
    required this.onToggle,
    required this.onLater,
    required this.onLog,
  });
  final Look look;
  final DayContext ctx;
  final TodaysList list;
  final bool open;
  final VoidCallback onToggle, onLater;
  final void Function(TodayEntry e, EventKind kind, {double? amount}) onLog;

  @override
  Widget build(BuildContext context) {
    final s = look.s;
    final all = [...list.intake, ...list.habits, ...list.tasks];
    return CardShell(
      key: cardKey,
      look: look,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          look.text(s.todaysList, look.t.display, weight: FontWeight.w600),
          look.gap(1),
          look.text(
            s.leftOf(list.openCount, all.length),
            look.t.body,
            color: look.muted,
          ),
          look.gap(5),
          AnimatedSize(
            duration: look.t.motion(context, look.t.standard),
            curve: Curves.easeOutCubic,
            alignment: AlignmentDirectional.topStart,
            child: open
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (title, kind, entries) in [
                        (s.intake, MizanKind.intake, list.intake),
                        (s.habits, MizanKind.habit, list.habits),
                        (s.tasks, MizanKind.task, list.tasks),
                      ])
                        if (entries.isNotEmpty) _section(title, kind, entries),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final e in all)
                        if (!e.done)
                          look.text(_name(e), look.t.body, color: look.muted),
                    ],
                  ),
          ),
        ],
      ),
      footer: Row(
        children: [
          Expanded(
            child: look.outline(
              open ? s.showLess : s.openList,
              onToggle,
              key: primaryKey,
            ),
          ),
          look.gap(2),
          look.quiet(s.notNow, onLater, key: const ValueKey('later')),
        ],
      ),
    );
  }

  Item _item(TodayEntry e) => ctx.items[e.ref.id]!.at(ctx.mizanDay)!;
  String _name(TodayEntry e) => look.s.item(e.ref.id, _item(e).name);

  Widget _section(String title, MizanKind kind, List<TodayEntry> entries) {
    final accent = look.accent(kind);
    return Padding(
      padding: EdgeInsetsDirectional.only(bottom: look.t.space(4)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Mark(kind.shape, accent, size: 16),
              look.gap(2),
              Expanded(
                child: look.text(
                  title,
                  look.t.label,
                  weight: FontWeight.w600,
                  color: look.muted,
                ),
              ),
            ],
          ),
          look.gap(1),
          for (final e in entries)
            _item(e).amountType == AmountType.measure && e.target != null
                ? _measure(e, accent)
                : _tick(e, accent),
        ],
      ),
    );
  }

  Widget _tick(TodayEntry e, Color accent) => InkWell(
    onTap: e.done ? null : () => onLog(e, EventKind.done),
    borderRadius: BorderRadius.circular(look.t.radiusSmall),
    child: Padding(
      padding: EdgeInsetsDirectional.symmetric(vertical: look.t.space(2)),
      child: Row(
        children: [
          Icon(
            e.done ? Icons.check_circle_rounded : Icons.circle_outlined,
            color: accent,
          ),
          look.gap(3),
          Expanded(
            child: look.text(
              _name(e),
              look.t.body,
              color: e.done ? look.muted : look.ink,
            ),
          ),
        ],
      ),
    ),
  );

  /// An amount item: a ring where a tick would be (the tick itself once
  /// the target is met: a full ring reads as an empty circle), then
  /// quick-add chips.
  Widget _measure(TodayEntry e, Color accent) {
    final s = look.s, item = _item(e), unit = item.unit ?? '';
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(vertical: look.t.space(2)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (e.done)
            Icon(Icons.check_circle_rounded, color: accent)
          else
            Builder(
              builder: (context) => TweenAnimationBuilder<double>(
                tween: Tween(end: (e.logged / e.target!).clamp(0.0, 1.0)),
                duration: look.t.motion(context, look.t.standard),
                curve: Curves.easeOutCubic,
                builder: (context, v, _) => Padding(
                  padding: const EdgeInsetsDirectional.all(2),
                  child: SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(
                      value: v,
                      strokeWidth: 2.5,
                      color: accent,
                      backgroundColor: accent.withValues(alpha: .2),
                    ),
                  ),
                ),
              ),
            ),
          look.gap(3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                look.text(
                  _name(e),
                  look.t.body,
                  color: e.done ? look.muted : look.ink,
                ),
                look.text(
                  s.progress(e.logged, e.target!, unit),
                  look.t.label,
                  color: look.muted,
                ),
                look.gap(2),
                Wrap(
                  spacing: look.t.space(2),
                  runSpacing: look.t.space(2),
                  children: [
                    for (final q in item.quickAdds)
                      look.chip(
                        s.plus(s.amount(q, unit)),
                        accent,
                        () => onLog(e, EventKind.amountAdded, amount: q),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
