import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../../app/l10n_ext.dart';
import '../../../app/providers.dart';
import '../../../app/ui_providers.dart';
import '../../../design/clay/slab.dart';
import '../../../design/look.dart';
import '../../../design/tokens.dart';
import '../../habits/habit_screen.dart' show pathOf, rungTitle;
import 'card_input.dart';

/// A timed habit: its timing, its real deadline, where it stands on its
/// path ("One juz, step 3 of 4"), and a partial amount if it has a target.
class HabitCard extends ConsumerWidget {
  const HabitCard(this.input, {super.key});
  final CardInput input;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context);
    final CardInput(:item, :ctx, :card) = input;
    final e = ref.watch(enrollmentsProvider).value?[item.id];
    final content = ref.watch(contentProvider).value;
    final def = content == null ? null : pathOf(content, e, item);
    String? step;
    if (e != null && def != null && item.mode != ItemMode.noNumbers) {
      final at = pathProgress(
        def,
        e,
        item: ctx.items[item.id]!,
        events: ctx.events,
        clock: ctx.clock,
        today: ctx.mizanDay,
      );
      final rung = def.rungs[at.rungIndex];
      final of = rung.steps.length;
      final n = (at.stepIndex + 1).clamp(1, of);
      final title = rungTitle(context, def, rung, content!.copy);
      step = title.isEmpty
          ? context.n(context.l10n.factStepReached(n, of))
          : context.l10n.pathStep(title, context.n(n), context.n(of));
    }
    return SwipeCard(
      input: input,
      body: look.body(
        look.mark(MizanKind.habit),
        item.name,
        [
          input.timingPhrase(context),
          step,
          if (card.optional) context.l10n.optional,
        ],
        extra: [PartEntry(input)],
      ),
    );
  }
}

/// Timed, non-critical intake (a protein shake after the gym): swipe = done.
class IntakeCard extends StatelessWidget {
  const IntakeCard(this.input, {super.key});
  final CardInput input;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return SwipeCard(
      input: input,
      body: look.body(
        look.mark(MizanKind.intake),
        input.item.name,
        [
          input.timingPhrase(context),
          if (input.card.optional) context.l10n.optional,
        ],
        extra: [PartEntry(input)],
      ),
    );
  }
}

/// A timed task shows its own time and length, never the engine deadline,
/// which includes grace (Q11).
class TaskCard extends StatelessWidget {
  const TaskCard(this.input, {super.key});
  final CardInput input;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return SwipeCard(
      input: input,
      body: look.body(look.mark(MizanKind.task), input.item.name, [
        input.appointment(context),
      ]),
    );
  }
}

/// Habits after the same prayer (rawatib, tasbih, adhkar): one "After
/// Dhuhr" card listing each, each ticked on its own; Done ticks the rest.
class AfterPrayerCard extends StatelessWidget {
  const AfterPrayerCard(
    this.input, {
    super.key,
    required this.prayer,
    required this.rows,
  });

  /// The card's own actions, over every row not yet ticked.
  final CardInput input;
  final PrayerId prayer;
  final List<({String name, bool ticked, VoidCallback tick})> rows;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return SwipeCard(
      input: input,
      body: look.body(
        look.mark(MizanKind.habit),
        context.afterOn(PrayerStartAnchor(prayer), input.ctx),
        const [],
        extra: [
          look.gap(3),
          for (final r in rows)
            tickRow(look, MizanKind.habit, r.name, r.ticked, r.tick),
        ],
      ),
    );
  }
}

/// The kind's mark on a row, in dp.
const rowMark = 18.0;

/// A row with the kind's mark, the name, a [detail] under it ("1.25 of 3
/// L"), and a carved box for the tick; the tick cut into it once done.
/// Without [onTap] it is not ticked by a tap: no box, the tick once done.
/// To a screen reader it is one node, checked once done (the tick itself is
/// a carving, not read). Ink only: it also sits on shaded panels.
Widget tickRow(
  Look look,
  MizanKind kind,
  String name,
  bool done,
  VoidCallback? onTap, {
  String? detail,
}) {
  final row = Padding(
    padding: EdgeInsetsDirectional.symmetric(vertical: look.t.space(2)),
    child: Row(
      children: [
        look.mark(kind, size: rowMark),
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
        if (onTap != null || done) ...[
          look.gap(3),
          SizedBox.square(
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
        ],
      ],
    ),
  );
  return MergeSemantics(
    child: Semantics(
      checked: done,
      child: onTap == null
          ? row
          : Tap(
              onTap: onTap,
              focus: look.focus,
              radius: look.t.radius,
              builder: (_, _) => row,
            ),
    ),
  );
}

/// "+250 ml": a quick-add amount; under a litre, litres read as millilitres.
String plusAmount(BuildContext context, num q, String unit) {
  final l = context.l10n;
  final (v, u) = unit == 'L' && q < 1 ? ((q * 1000).round(), 'ml') : (q, unit);
  return l.plusAmount(context.qty(v), l.unitName(v, u));
}

/// For an item with a target amount: "Log part" opens "4 of 10 pages" and
/// a slab per quick amount, each logging a `partial`. Nothing for a yes/no
/// item or one kept without numbers.
class PartEntry extends StatefulWidget {
  const PartEntry(this.input, {super.key});
  final CardInput input;

  @override
  State<PartEntry> createState() => _PartEntryState();
}

class _PartEntryState extends State<PartEntry> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final CardInput(:item, :ctx) = widget.input;
    final target = item.target;
    if (item.amountType == AmountType.tick ||
        target == null ||
        item.mode == ItemMode.noNumbers) {
      return const SizedBox.shrink();
    }
    final look = Look.of(context), l = context.l10n;
    final unit = item.unit ?? '';
    if (!_open) {
      return look.link(l.logPart, () => setState(() => _open = true));
    }
    // The day's sum, as the credit rule counts it.
    var logged = 0.0;
    for (final e in ctx.events.forRef(ItemRef.item(item.id))) {
      if (e.mizanDay == ctx.mizanDay &&
          const {
            EventKind.done,
            EventKind.partial,
            EventKind.amountAdded,
          }.contains(e.kind)) {
        logged += e.amount ?? 0;
      }
    }
    final adds = item.quickAdds.isEmpty ? const [1.0] : item.quickAdds;
    return Padding(
      padding: EdgeInsetsDirectional.only(top: look.t.space(2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          look.text(
            l.amountOf(
              context.qty(logged),
              context.qty(target),
              l.unitName(target, unit),
            ),
            look.t.body,
          ),
          look.gap(2),
          Wrap(
            spacing: look.t.space(2),
            runSpacing: look.t.space(2),
            children: [
              for (final q in adds)
                look.slab(
                  plusAmount(context, q, unit),
                  () => widget.input.log(EventKind.partial, amount: q),
                  small: true,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
