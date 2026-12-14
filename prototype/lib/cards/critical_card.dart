import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../clay/edges.dart';
import '../tokens.dart';
import 'card_shell.dart';

/// Critical intake (medicine): explicit Taken / Skipped / Not sure, the
/// dose, and when it was last taken. No swipe here at all (Review Focus 4):
/// a dose is never logged by a gesture that can happen by accident.
///
/// Unanswered past the follow-up ([kCriticalFollowUp]) it turns passive
/// (spec §6.6): "Did you take the 08:00 dose?", the three answers equal and
/// quiet. It asks; it never decides for you.
///
/// [compact] is the dose beneath an open prayer: smaller, on a recessed
/// panel under the opening, its own slabs in one row.
class CriticalCard extends StatelessWidget {
  const CriticalCard(this.input, {super.key, this.compact = false});
  final CardIn input;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final CardIn(:look, :s, :ctx, :item, :act, :card, :now) = input;
    final t = look.t;
    final due = ownStart(card, ctx)!;
    final passive = !now.isBefore(card.start!.add(kCriticalFollowUp));
    final dose = item.details['dose'] as num?;
    final amount = dose == null
        ? null
        : s.amount(dose.toDouble(), item.details['doseUnit'] as String? ?? '');
    final time = input.timingPhrase;
    final last = ctx.events
        .forRef(ItemRef.item(item.id))
        .where((e) => e.kind == EventKind.taken)
        .fold<LogEvent?>(
          null,
          (a, e) =>
              a == null || e.occurredAtUtc.isAfter(a.occurredAtUtc) ? e : a,
        );
    final lastLine = last == null
        ? null
        : s.lastTaken(
            tz.TZDateTime.from(last.occurredAtUtc, ctx.clock.loc.zone),
            last.mizanDay.daysUntil(ctx.mizanDay),
          );
    final question = passive ? s.missedDose(due) : null;
    final lines = [
      passive
          ? amount
          : switch ((amount, time)) {
              (final d?, final t?) => s.doseAt(d, t),
              (final d?, null) => d,
              (null, final t) => t,
            },
      lastLine,
    ];
    void taken() => act(EventKind.taken);
    void skipped() => act(EventKind.doseSkipped);
    void notSure() => act(EventKind.notSure);
    // Passive, the three answers are equal: no accent, nothing pressed on.
    final no = passive ? s.notTaken : s.skipped;

    if (compact) {
      return Column(
        key: beneathKey,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ShurafatEdge(look.shade),
          ColoredBox(
            color: look.shade,
            child: Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                t.space(4),
                t.space(2),
                t.space(4),
                t.space(3),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      look.mark(MizanKind.intake, size: 20),
                      look.gap(2),
                      Expanded(
                        child: look.text(
                          input.name,
                          t.title,
                          weight: FontWeight.w600,
                          display: true,
                        ),
                      ),
                    ],
                  ),
                  // Ink only on the shaded panel: inkSoft is too faint here.
                  // The question names the dose by its time; the amount is
                  // on the full card.
                  look.text(question ?? lines.first ?? '', t.secondary),
                  if (lastLine != null) look.text(lastLine, t.secondary),
                  look.gap(2),
                  _even([
                    look.slab(s.taken, taken, accent: !passive, small: true),
                    look.slab(no, skipped, small: true),
                    look.slab(s.notSure, notSure, small: true),
                  ], look.gap(2)),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return CardShell(
      key: cardKey,
      look: look,
      body: look.body(
        look.mark(MizanKind.intake),
        input.name,
        lines,
        lead: question,
      ),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (passive) ...[
            look.slab(s.taken, taken, key: primaryKey),
            look.gap(2),
            look.slab(no, skipped),
            look.gap(2),
            look.slab(s.notSure, notSure),
          ] else ...[
            look.slab(s.taken, taken, key: primaryKey, accent: true),
            look.gap(2),
            _even([
              look.slab(no, skipped),
              look.slab(s.notSure, notSure),
            ], look.gap(2)),
          ],
        ],
      ),
    );
  }
}

/// [slabs] side by side, equal in width and height.
Widget _even(List<Widget> slabs, Widget gap) => IntrinsicHeight(
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, w) in slabs.indexed) ...[
        if (i > 0) gap,
        Expanded(child: w),
      ],
    ],
  ),
);
