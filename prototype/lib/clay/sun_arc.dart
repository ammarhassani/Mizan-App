import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The sun on its path through one day: drag it, or tap the path, to move
/// [value] (0 to 1, the share of the day gone). The path rises from the
/// horizon at [sunrise] to its height at [noon] and sets at [sunset] (all
/// shares of the day too); below the line is night. Reading direction sets
/// which end the day starts at.
///
/// To a screen reader it is a slider: [valueText] now, and a step either
/// way with [onStep] (+1 later, -1 earlier), as the arrow keys also do.
class SunArc extends StatelessWidget {
  const SunArc({
    super.key,
    required this.value,
    required this.onChanged,
    required this.onStep,
    required this.sunrise,
    required this.noon,
    required this.sunset,
    required this.ink,
    required this.soft,
    required this.focus,
    required this.label,
    required this.valueText,
    required this.laterText,
    required this.earlierText,
    this.height = 56,
  });
  final double value, sunrise, noon, sunset, height;
  final ValueChanged<double> onChanged;
  final ValueChanged<int> onStep;
  final Color ink, soft, focus;
  final String label, valueText, laterText, earlierText;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, box) {
        // The inverse of the painter's x: the disc stays inside the ends.
        void at(Offset p) {
          final f = ((p.dx - _Arc.r) / (box.maxWidth - 2 * _Arc.r)).clamp(
            0.0,
            1.0,
          );
          onChanged(rtl ? 1 - f : f);
        }

        return Semantics(
          slider: true,
          label: label,
          value: valueText,
          increasedValue: laterText,
          decreasedValue: earlierText,
          onIncrease: () => onStep(1),
          onDecrease: () => onStep(-1),
          child: Focus(
            onKeyEvent: (_, e) {
              if (e is KeyUpEvent) return KeyEventResult.ignored;
              final k = e.logicalKey;
              final right = k == LogicalKeyboardKey.arrowRight;
              if (!right && k != LogicalKeyboardKey.arrowLeft) {
                return KeyEventResult.ignored;
              }
              onStep(right != rtl ? 1 : -1);
              return KeyEventResult.handled;
            },
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => at(d.localPosition),
              onHorizontalDragStart: (d) => at(d.localPosition),
              onHorizontalDragUpdate: (d) => at(d.localPosition),
              child: CustomPaint(
                size: Size(box.maxWidth, height),
                painter: _Arc(
                  value: value,
                  sunrise: sunrise,
                  noon: noon,
                  sunset: sunset,
                  ink: ink,
                  soft: soft,
                  rtl: rtl,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Arc extends CustomPainter {
  _Arc({
    required this.value,
    required this.sunrise,
    required this.noon,
    required this.sunset,
    required this.ink,
    required this.soft,
    required this.rtl,
  });
  final double value, sunrise, noon, sunset;
  final Color ink, soft;
  final bool rtl;

  static const r = 7.0;

  /// The sun's height at [f]: cos of its hour angle, less the cos of the
  /// half-day, so it crosses the horizon exactly at sunrise and sunset.
  // ponytail: a symmetric day (noon halfway between sunrise and sunset);
  // close enough to draw, not to compute prayer times from.
  double _alt(double f) {
    final half = (sunset - sunrise) / 2 * 2 * math.pi;
    return math.cos((f - noon) * 2 * math.pi) - math.cos(half);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final horizon = h * .62;
    final peak = _alt(noon), deep = _alt(noon + .5).abs();
    double y(double f) {
      final a = _alt(f);
      return a >= 0
          ? horizon - a / peak * (horizon - r - 2)
          : horizon + a.abs() / deep * (h - horizon - r - 2);
    }

    double x(double f) => (rtl ? 1 - f : f) * (w - 2 * r) + r;
    canvas.drawLine(
      Offset(0, horizon),
      Offset(w, horizon),
      Paint()
        ..color = soft
        ..strokeWidth = 1,
    );
    final day = Path(), night = Path();
    const n = 120;
    for (var i = 0; i <= n; i++) {
      final f = i / n, o = Offset(x(f), y(f));
      final path = _alt(f) >= 0 ? day : night;
      // Start a new run wherever the path crosses the horizon.
      final prev = i == 0 ? null : _alt((i - 1) / n) >= 0;
      if (prev == null || prev != (_alt(f) >= 0)) {
        path.moveTo(o.dx, o.dy);
      } else {
        path.lineTo(o.dx, o.dy);
      }
    }
    canvas
      ..drawPath(
        night,
        Paint()
          ..color = soft
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      )
      ..drawPath(
        day,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    final sun = Offset(x(value), y(value));
    final up = _alt(value) >= 0;
    canvas.drawCircle(
      sun,
      r,
      Paint()
        ..color = ink
        ..style = up ? PaintingStyle.fill : PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_Arc old) =>
      old.value != value ||
      old.ink != ink ||
      old.soft != soft ||
      old.rtl != rtl ||
      old.sunrise != sunrise ||
      old.noon != noon ||
      old.sunset != sunset;
}
