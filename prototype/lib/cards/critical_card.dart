import 'package:flutter/material.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../tokens.dart';
import 'card_shell.dart';

/// Critical intake (medicine): explicit Taken / Skipped / Not sure, the
/// dose, and when it was last taken. No swipe here at all (Review Focus 4):
/// a dose is never logged by a gesture that can happen by accident.
///
/// Unanswered past the follow-up ([kCriticalFollowUp]) it turns passive
/// (spec §6.6): "Missed dose?" with the dose's time, the three answers
/// equal and quiet. It asks; it never decides for you.
class CriticalCard extends StatelessWidget {
  const CriticalCard(this.input, {super.key});
  final CardIn input;

  @override
  Widget build(BuildContext context) {
    final CardIn(:look, :s, :ctx, :item, :act, :card, :now) = input;
    final due = ownStart(card, ctx)!;
    final passive = !now.isBefore(card.start!.add(kCriticalFollowUp));
    final accent = look.accent(MizanKind.intake);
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
    final body = passive
        ? look.body(
            Mark(MizanKind.intake.shape, look.muted),
            s.missedDose(due),
            lead: s.doseTime(due),
            [
              amount == null ? input.name : s.join(input.name, amount),
              lastLine,
            ],
          )
        : look.body(Mark(MizanKind.intake.shape, accent), input.name, [
            switch ((amount, time)) {
              (final d?, final t?) => s.doseAt(d, t),
              (final d?, null) => d,
              (null, final t) => t,
            },
            lastLine,
          ]);
    void taken() => act(EventKind.taken);
    void skipped() => act(EventKind.doseSkipped);
    void notSure() => act(EventKind.notSure);
    return CardShell(
      key: cardKey,
      look: look,
      body: body,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (passive) ...[
            look.outline(s.taken, taken, key: primaryKey),
            look.gap(2),
            look.outline(s.skipped, skipped),
            look.gap(2),
            look.outline(s.notSure, notSure),
          ] else ...[
            look.solid(s.taken, accent, taken, key: primaryKey),
            look.gap(2),
            Row(
              children: [
                Expanded(child: look.outline(s.skipped, skipped)),
                look.gap(2),
                Expanded(child: look.outline(s.notSure, notSure)),
              ],
            ),
          ],
          look.quiet(s.seeWholeDay, input.seeDay),
        ],
      ),
    );
  }
}
