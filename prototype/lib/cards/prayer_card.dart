import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../strings.dart';
import '../tokens.dart';
import 'card_shell.dart';

/// The prayer stands in a mihrab arch, named in Arabic first whatever the
/// language: nothing on the Now screen ranks above it. Swipe = prayed; no
/// Skip or Snooze on an obligatory prayer (Q10).
class PrayerCard extends StatelessWidget {
  const PrayerCard(this.input, {super.key});
  final CardIn input;

  @override
  Widget build(BuildContext context) {
    final CardIn(:card, :look, :s) = input;
    final p = PrayerId.values.byName(card.ref.id);
    final accent = look.accent(MizanKind.prayer);
    final arabic = const S(Lang.ar).prayer(p, jumuah: card.isJumuah);
    return SwipeCard(
      input: input,
      accent: accent,
      hint: s.swipePrayed,
      skippable: false,
      body: CustomPaint(
        painter: _Niche(accent),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: look.t.space(4),
            vertical: look.t.space(8),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              look.text(
                arabic,
                // One step above display: the only hero on the Now screen.
                TypeStep(
                  look.t.display.size * 1.5,
                  look.t.display.latinHeight,
                  look.t.display.arabicHeight,
                ),
                weight: FontWeight.w600,
                color: accent,
                align: TextAlign.center,
              ),
              if (!s.ar)
                look.text(
                  s.prayer(p, jumuah: card.isJumuah),
                  look.t.title,
                  weight: FontWeight.w600,
                  align: TextAlign.center,
                ),
              if (card.deadline case final end?) ...[
                look.gap(3),
                look.text(
                  s.windowEnds(end),
                  look.t.body,
                  color: look.muted,
                  align: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Niche extends CustomPainter {
  _Niche(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final span = math.min(size.width * .82, 280.0);
    final arch = archPath(
      Rect.fromLTWH((size.width - span) / 2, 0, span, size.height),
    );
    canvas
      ..drawPath(arch, Paint()..color = color.withValues(alpha: .05))
      ..drawPath(
        arch,
        Paint()
          ..color = color.withValues(alpha: .5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
  }

  @override
  bool shouldRepaint(_Niche old) => old.color != color;
}
