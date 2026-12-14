import 'package:flutter/material.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../tokens.dart';
import 'card_shell.dart';

/// Critical intake (medicine): explicit Taken / Skipped / Not sure, the
/// dose, and when it was last taken. No swipe here at all (Review Focus 4):
/// a dose is never logged by a gesture that can happen by accident.
class CriticalCard extends StatelessWidget {
  const CriticalCard(this.input, {super.key});
  final CardIn input;

  @override
  Widget build(BuildContext context) {
    final CardIn(:look, :s, :ctx, :item, :log) = input;
    final accent = look.accent(MizanKind.intake);
    final dose = item.details['dose'] as num?;
    final unit = item.details['doseUnit'] as String? ?? '';
    final time = input.timingPhrase;
    final last = ctx.events
        .forRef(ItemRef.item(item.id))
        .where((e) => e.kind == EventKind.taken)
        .fold<LogEvent?>(
          null,
          (a, e) =>
              a == null || e.occurredAtUtc.isAfter(a.occurredAtUtc) ? e : a,
        );
    return CardShell(
      key: cardKey,
      look: look,
      body: look.body(Mark(MizanKind.intake.shape, accent), input.name, [
        switch ((dose, time)) {
          (final d?, final t?) => s.doseAt(s.amount(d.toDouble(), unit), t),
          (final d?, null) => s.amount(d.toDouble(), unit),
          (null, final t) => t,
        },
        if (last != null)
          s.lastTaken(
            tz.TZDateTime.from(last.occurredAtUtc, ctx.clock.loc.zone),
            last.mizanDay.daysUntil(ctx.mizanDay),
          ),
      ]),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          look.solid(
            s.taken,
            accent,
            () => log(EventKind.taken),
            key: primaryKey,
          ),
          look.gap(2),
          Row(
            children: [
              Expanded(
                child: look.outline(
                  s.skipped,
                  () => log(EventKind.doseSkipped),
                ),
              ),
              look.gap(2),
              Expanded(
                child: look.outline(s.notSure, () => log(EventKind.notSure)),
              ),
            ],
          ),
          look.quiet(s.seeWholeDay, input.seeDay),
        ],
      ),
    );
  }
}
