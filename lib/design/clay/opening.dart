import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../sky.dart';
import 'marks.dart';

/// How much of an opening's height its stepped crown takes.
const crownShare = 0.2;

/// The wall's thickness seen inside the opening's lit edges.
const revealDepth = 5.0;

/// The margin the name keeps from each side, as a share of the width, on
/// top of [revealDepth]: it never touches the plaster.
const nameMargin = 0.12;

/// A prayer: an opening cut in the wall, the live [sky] seen through it,
/// and [child] (the name) set in the sky below the crown.
///
/// [close] runs 0 to 1 for the one orchestrated moment: the sky brightens
/// for a beat, then plaster fills the opening from the bottom.
class PrayerOpening extends StatelessWidget {
  const PrayerOpening({
    super.key,
    required this.sky,
    required this.wall,
    required this.reveal,
    required this.lit,
    required this.seam,
    required this.duration,
    this.close = 0,
    this.skyKey,
    this.child,
  });
  final SkyColors sky;

  /// The plaster that fills it, the shaded thickness of the wall seen
  /// inside its lit edges, the light of the beat, the plaster's rising line.
  final Color wall, reveal, lit, seam;

  /// How long the sky takes to drift to a new color.
  final Duration duration;
  final double close;
  final Key? skyKey;
  final Widget? child;

  @override
  Widget build(BuildContext context) => ClipPath(
    clipper: const _Clip(),
    // With a save layer the sky cannot leak at the edge once plastered.
    clipBehavior: Clip.antiAliasWithSaveLayer,
    child: AnimatedContainer(
      key: skyKey,
      duration: duration,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topCenter,
          end: AlignmentDirectional.bottomCenter,
          colors: [sky.top, sky.bottom],
        ),
      ),
      child: CustomPaint(
        foregroundPainter: _Plaster(close, wall, reveal, lit, seam),
        child: Column(
          children: [
            const Spacer(flex: 20),
            Expanded(
              flex: 80,
              child: LayoutBuilder(
                builder: (context, box) => Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: box.maxWidth * nameMargin + revealDepth,
                  ),
                  child: Center(
                    child: FittedBox(fit: BoxFit.scaleDown, child: child),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Path _shape(Size s) =>
    openingPath(Offset.zero & s, crown: s.height * crownShare);

class _Clip extends CustomClipper<Path> {
  const _Clip();
  @override
  Path getClip(Size size) => _shape(size);
  @override
  bool shouldReclip(_Clip old) => false;
}

class _Plaster extends CustomPainter {
  _Plaster(this.close, this.wall, this.reveal, this.lit, this.seam);
  final double close;
  final Color wall, reveal, lit, seam;

  /// The beat: up and back down over the first third.
  double get _beat => close < 1 / 3 ? math.sin(close * 3 * math.pi) : 0;

  /// Then the plaster rises, easing to rest.
  double get _fill {
    final f = ((close - 1 / 3) * 1.5).clamp(0.0, 1.0);
    return Curves.easeInOutCubic.transform(f);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final shape = _shape(size);
    // The wall's thickness, seen inside the edges the light comes from.
    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        shape,
        shape.shift(const Offset(revealDepth, revealDepth)),
      ),
      Paint()..color = reveal,
    );
    if (_beat > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = lit.withValues(alpha: .55 * _beat),
      );
    }
    if (_fill > 0) {
      final top = size.height * (1 - _fill);
      canvas.drawRect(
        Rect.fromLTRB(0, top, size.width, size.height),
        Paint()..color = wall,
      );
      // The rising line of wet plaster; gone once the opening is closed.
      if (_fill < 1) {
        canvas.drawLine(
          Offset(0, top),
          Offset(size.width, top),
          Paint()
            ..color = seam
            ..strokeWidth = 1,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Plaster old) =>
      old.close != close ||
      old.wall != wall ||
      old.reveal != reveal ||
      old.lit != lit ||
      old.seam != seam;
}
