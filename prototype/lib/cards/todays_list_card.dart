import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../clay/edges.dart';
import '../clay/slab.dart';
import '../tokens.dart';
import 'card_shell.dart';

/// Every anytime item due today, last before the end: a recessed panel with
/// a shurafat edge. Closed: what is left, by name. Open: Intake / Habits /
/// Tasks, ticked inline; amounts read "1.25 of 3 L" with quick-add slabs.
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
    final s = look.s, t = look.t;
    final all = [...list.intake, ...list.habits, ...list.tasks];
    return CardShell(
      key: cardKey,
      look: look,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          look.text(
            s.todaysList,
            t.hero,
            weight: FontWeight.w600,
            display: true,
          ),
          look.text(
            s.leftOf(list.openCount, all.length),
            t.body,
            color: look.muted,
          ),
          look.gap(4),
          Recess(
            look.shade,
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: t.space(4),
              vertical: t.space(3),
            ),
            child: AnimatedSize(
              duration: t.motion(context, t.standard),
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
                          if (entries.isNotEmpty)
                            _section(title, kind, entries),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (kind, entries) in [
                          (MizanKind.intake, list.intake),
                          (MizanKind.habit, list.habits),
                          (MizanKind.task, list.tasks),
                        ])
                          for (final e in entries)
                            if (!e.done) _row(kind, e, tap: false),
                      ],
                    ),
            ),
          ),
        ],
      ),
      footer: Row(
        children: [
          Expanded(
            flex: 3,
            child: look.slab(
              open ? s.showLess : s.openList,
              onToggle,
              key: primaryKey,
            ),
          ),
          look.gap(4),
          Expanded(
            flex: 2,
            child: look.link(s.notNow, onLater, key: const ValueKey('later')),
          ),
        ],
      ),
    );
  }

  Item _item(TodayEntry e) => ctx.items[e.ref.id]!.at(ctx.mizanDay)!;
  String _name(TodayEntry e) => look.s.item(e.ref.id, _item(e).name);

  Widget _section(String title, MizanKind kind, List<TodayEntry> entries) =>
      Padding(
        padding: EdgeInsetsDirectional.only(bottom: look.t.space(3)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            look.text(title, look.t.label, weight: FontWeight.w600),
            for (final e in entries)
              _item(e).amountType == AmountType.measure && e.target != null
                  ? _measure(kind, e)
                  : _row(kind, e, tap: !e.done),
          ],
        ),
      );

  Widget _row(MizanKind kind, TodayEntry e, {required bool tap}) => listRow(
    look,
    kind,
    _name(e),
    done: e.done,
    onTap: tap ? () => onLog(e, EventKind.done) : null,
  );

  Widget _measure(MizanKind kind, TodayEntry e) {
    final s = look.s, item = _item(e), unit = item.unit ?? '';
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(vertical: look.t.space(2)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          look.mark(kind, size: 18),
          look.gap(3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                look.text(_name(e), look.t.body),
                look.text(
                  s.progress(e.logged, e.target!, unit),
                  look.t.secondary,
                ),
                if (!e.done) ...[
                  look.gap(2),
                  Wrap(
                    spacing: look.t.space(2),
                    runSpacing: look.t.space(2),
                    children: [
                      for (final q in item.quickAdds)
                        look.slab(
                          s.plus(s.amount(q, unit)),
                          () => onLog(e, EventKind.amountAdded, amount: q),
                          small: true,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (e.done) _tick(look, true),
        ],
      ),
    );
  }
}

/// A row on a recessed list: the kind's mark, the name, a [detail] such as
/// "1.25 of 3 L", and a carved tick once done. With [onTap] it is ticked
/// by a tap, and an empty carved box waits for the tick. Ink only: the
/// panel is shaded.
Widget listRow(
  Look look,
  MizanKind kind,
  String name, {
  bool done = false,
  String? detail,
  VoidCallback? onTap,
}) {
  final row = Padding(
    padding: EdgeInsetsDirectional.symmetric(vertical: look.t.space(2)),
    child: Row(
      children: [
        look.mark(kind, size: 18),
        look.gap(3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              look.text(name, look.t.body),
              if (detail != null) look.text(detail, look.t.secondary),
            ],
          ),
        ),
        if (onTap != null || done) _tick(look, done),
      ],
    ),
  );
  return onTap == null
      ? row
      : Tap(
          onTap: onTap,
          focus: look.accent,
          radius: look.t.radius,
          builder: (_, _) => row,
        );
}

/// A recess cut for the tick; the tick cut into it once done.
Widget _tick(Look look, bool done) => Padding(
  padding: EdgeInsetsDirectional.only(start: look.t.space(3)),
  child: SizedBox.square(
    dimension: 24,
    child: done
        ? look.glyph(Glyph.tick, size: 24)
        : DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(color: look.ink, width: 1.5),
              borderRadius: BorderRadius.circular(look.t.radius),
            ),
          ),
  ),
);
