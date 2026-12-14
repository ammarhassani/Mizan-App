import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../clay/edges.dart' show ShurafatEdge;
import '../clay/slab.dart';
import '../tokens.dart';
import 'card_shell.dart';

/// Critical intake (medicine): explicit Taken / Skipped / Not sure, the
/// dose, and when it was last taken. No swipe here at all (Review Focus 4):
/// a dose is never logged by a gesture that can happen by accident.
///
/// Unanswered past the follow-up ([kCriticalFollowUp]) it turns passive
/// (spec §6.6): "Did you take the 08:00 dose?", the three answers equal and
/// quiet. It asks; it never decides for you.
class CriticalCard extends StatelessWidget {
  const CriticalCard(this.input, {super.key});
  final CardIn input;

  @override
  Widget build(BuildContext context) {
    final d = _Dose(input), look = input.look, s = input.s;
    return CardShell(
      key: cardKey,
      look: look,
      body: look.body(look.mark(MizanKind.intake), input.name, [
        d.line,
        d.last,
      ], lead: d.question),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (d.passive) ...[
            look.slab(s.taken, d.taken, key: primaryKey),
            look.gap(2),
            look.slab(d.no, d.skipped),
            look.gap(2),
            look.slab(s.notSure, d.notSure),
          ] else ...[
            look.slab(s.taken, d.taken, key: primaryKey, accent: true),
            look.gap(2),
            even([
              look.slab(d.no, d.skipped),
              look.slab(s.notSure, d.notSure),
            ], look.gap(2)),
          ],
        ],
      ),
    );
  }
}

/// A dose due while a prayer is open, written beneath the opening on a
/// recessed [panel] (one piece, so no seams), in parts the prayer lays out
/// on it: [head] (its name) and [foot] (its answers) always show; each of
/// [lines] (the question, last taken) shows whole if there is room. The
/// prayer is the one accent: these slabs are plain, Taken still first.
({Widget panel, Widget head, List<Widget> lines, Widget foot}) beneath(
  CardIn input,
) {
  final d = _Dose(input), look = input.look, s = input.s, t = look.t;
  final side = t.space(4);
  const edge = 8.0;
  Widget line(String v) => Padding(
    padding: EdgeInsetsDirectional.symmetric(horizontal: side),
    child: look.text(v, t.secondary),
  );
  return (
    panel: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ShurafatEdge(look.shade, height: edge),
        Expanded(child: ColoredBox(color: look.shade)),
      ],
    ),
    head: Padding(
      key: beneathKey,
      padding: EdgeInsetsDirectional.fromSTEB(side, edge + t.space(1), side, 0),
      child: Row(
        children: [
          look.mark(MizanKind.intake, size: 20),
          look.gap(2),
          Expanded(
            child: look.text(
              input.name,
              t.body,
              weight: FontWeight.w600,
              display: true,
            ),
          ),
        ],
      ),
    ),
    // The question names the dose by its time; the amount is on the full
    // card.
    lines: [
      if (d.question ?? d.line case final q?) line(q),
      if (d.last case final last?) line(last),
    ],
    foot: Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        side,
        t.space(1),
        side,
        t.space(3),
      ),
      child: even([
        look.slab(s.taken, d.taken, small: true, fit: true),
        look.slab(d.no, d.skipped, small: true, fit: true),
        look.slab(s.notSure, d.notSure, small: true, fit: true),
      ], look.gap(2)),
    ),
  );
}

/// What a dose card says and does, on its own or beneath a prayer.
class _Dose {
  _Dose(this.input) {
    final CardIn(:s, :ctx, :item, :card, :now) = input;
    final due = ownStart(card, ctx)!;
    passive = !now.isBefore(card.start!.add(kCriticalFollowUp));
    final dose = item.details['dose'] as num?;
    final amount = dose == null
        ? null
        : s.amount(dose.toDouble(), item.details['doseUnit'] as String? ?? '');
    final time = input.timingPhrase;
    final taken = ctx.events
        .forRef(ItemRef.item(item.id))
        .where((e) => e.kind == EventKind.taken)
        .fold<LogEvent?>(
          null,
          (a, e) =>
              a == null || e.occurredAtUtc.isAfter(a.occurredAtUtc) ? e : a,
        );
    last = taken == null
        ? null
        : s.lastTaken(
            tz.TZDateTime.from(taken.occurredAtUtc, ctx.clock.loc.zone),
            taken.mizanDay.daysUntil(ctx.mizanDay),
          );
    question = passive ? s.missedDose(due) : null;
    line = passive
        ? amount
        : switch ((amount, time)) {
            (final d?, final t?) => s.doseAt(d, t),
            (final d?, null) => d,
            (null, final t) => t,
          };
    // Passive, the three answers are equal: no accent, nothing pressed on.
    no = passive ? s.notTaken : s.skipped;
  }

  final CardIn input;
  late final bool passive;
  late final String? question, line, last;
  late final String no;

  void taken() => input.act(EventKind.taken);
  void skipped() => input.act(EventKind.doseSkipped);
  void notSure() => input.act(EventKind.notSure);
}
