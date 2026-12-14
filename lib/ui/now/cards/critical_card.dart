import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../app/l10n_ext.dart';
import '../../../design/clay/edges.dart' show ShurafatEdge;
import '../../../design/clay/slab.dart';
import '../../../design/look.dart';
import '../../../design/tokens.dart';
import 'card_input.dart';

/// Critical intake (medicine): explicit Taken / Skipped / Not sure, the
/// dose, and when it was last taken. No swipe at all: a dose is never
/// logged by a gesture that can happen by accident. No game element, ever
/// (red line 4).
///
/// Unanswered [kCriticalFollowUp] past its own time it turns passive (spec
/// §6.6): "Did you take the 08:00 dose?", the three answers equal and
/// quiet. It asks; it never decides for you.
class CriticalCard extends StatelessWidget {
  const CriticalCard(this.input, {super.key});
  final CardInput input;

  @override
  Widget build(BuildContext context) {
    final d = _Dose(context, input), look = Look.of(context);
    final l = context.l10n;
    return CardShell(
      key: cardKey,
      body: look.body(look.mark(MizanKind.intake), input.item.name, [
        d.line,
        d.last,
      ], lead: d.question),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Passive, one row of three equals: nothing pressed on, and it
          // fits at 2x text on a small phone.
          if (d.passive)
            even([
              look.slab(l.taken, d.taken, key: primaryKey, fit: true),
              look.slab(d.no, d.skipped, fit: true),
              look.slab(l.notSure, d.notSure, fit: true),
            ], look.gap(2))
          else ...[
            look.slab(l.taken, d.taken, key: primaryKey, accent: true),
            look.gap(2),
            even([
              look.slab(d.no, d.skipped),
              look.slab(l.notSure, d.notSure),
            ], look.gap(2)),
          ],
        ],
      ),
    );
  }
}

/// A dose due while a prayer is open, written beneath the opening on a
/// recessed panel with a shurafat edge: its name and its own time ("Metformin,
/// 20:00": two doses never look alike), the question or the amount, when it
/// was last taken, and its three answers. The prayer is the one accent:
/// these slabs are plain, Taken still first.
Widget beneath(BuildContext context, CardInput input) {
  final d = _Dose(context, input), look = Look.of(context), t = look.t;
  final l = context.l10n;
  final side = t.space(4);
  const edge = 8.0;
  Widget line(String v) => Padding(
    padding: EdgeInsetsDirectional.symmetric(horizontal: side),
    child: look.text(v, t.secondary),
  );
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ShurafatEdge(look.shade, height: edge),
      ColoredBox(
        color: look.shade,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              key: beneathKey,
              padding: EdgeInsetsDirectional.fromSTEB(
                side,
                t.space(1),
                side,
                0,
              ),
              child: Row(
                children: [
                  look.mark(MizanKind.intake, size: 20),
                  look.gap(2),
                  Expanded(
                    child: look.text(
                      context.joinList([
                        input.item.name,
                        context.hm(input.due!),
                      ]),
                      t.body,
                      weight: FontWeight.w600,
                      display: true,
                    ),
                  ),
                ],
              ),
            ),
            if (d.question ?? d.amount case final q?) line(q),
            if (d.last case final last?) line(last),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                side,
                t.space(1),
                side,
                t.space(3),
              ),
              child: even([
                look.slab(l.taken, d.taken, small: true, fit: true),
                look.slab(d.no, d.skipped, small: true, fit: true),
                look.slab(l.notSure, d.notSure, small: true, fit: true),
              ], look.gap(2)),
            ),
          ],
        ),
      ),
    ],
  );
}

/// What a dose card says and does, on its own or beneath a prayer.
class _Dose {
  _Dose(BuildContext context, this.input) {
    final l = context.l10n;
    final CardInput(:ctx, :item, :now) = input;
    final due = input.due!;
    // From the dose's own time, not the reminder lead (plan 03 carry).
    passive = !now.isBefore(due.add(kCriticalFollowUp));
    final dose = item.details['dose'] as num?;
    final unit = item.details['doseUnit'] as String?;
    amount = dose == null
        ? null
        : unit == null
        ? context.qty(dose)
        : '${context.qty(dose)} ${l.unitName(dose, unit)}';
    final time = input.timingPhrase(context);
    final taken = ctx.events
        .forRef(ItemRef.item(item.id))
        .where((e) => e.kind == EventKind.taken)
        .fold<LogEvent?>(
          null,
          (a, e) =>
              a == null || e.occurredAtUtc.isAfter(a.occurredAtUtc) ? e : a,
        );
    if (taken != null) {
      final t = tz.TZDateTime.from(taken.occurredAtUtc, ctx.clock.loc.zone);
      final hm = context.hm(t);
      last = switch (taken.mizanDay.daysUntil(ctx.mizanDay)) {
        0 => l.lastTakenToday(hm),
        1 => l.lastTakenYesterday(hm),
        _ => l.lastTakenOn(context.n('${t.day}/${t.month}'), hm),
      };
    }
    question = passive ? l.doseQuestion(context.hm(due)) : null;
    line = passive
        ? amount
        : switch ((amount, time)) {
            (final d?, final t?) => l.doseAt(d, t),
            (final d?, null) => d,
            (null, final t) => t,
          };
    // Passive, the three answers are equal: no accent, nothing pressed on.
    no = passive ? l.notTaken : l.skipped;
  }

  final CardInput input;
  late final bool passive;
  String? last;
  late final String? question, line, amount;
  late final String no;

  void taken() => input.act(EventKind.taken);
  void skipped() => input.act(EventKind.doseSkipped);
  void notSure() => input.act(EventKind.notSure);
}
