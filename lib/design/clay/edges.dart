import 'package:flutter/widgets.dart';

import 'marks.dart';

/// The crenellated shurafat line on a panel's top: a row of small stepped
/// triangles standing on it, in the panel's own [color]. Never a shadow.
class ShurafatEdge extends StatelessWidget {
  const ShurafatEdge(this.color, {super.key, this.height = 8});
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: CustomPaint(painter: _Shurafat(color)),
  );
}

class _Shurafat extends CustomPainter {
  _Shurafat(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height, base = h * 1.5, gap = h * .5;
    final n = ((size.width + gap) / (base + gap)).floor();
    // Centred, so both ends land the same way in either direction.
    var x = (size.width - (n * base + (n - 1) * gap)) / 2;
    final paint = Paint()..color = color;
    for (var i = 0; i < n; i++, x += base + gap) {
      canvas.drawPath(
        openingPath(Rect.fromLTWH(x, 0, base, h), steps: 2, crown: h),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Shurafat old) => old.color != color;
}

/// A panel recessed into the wall, in [color] (the wall's shade), with the
/// shurafat line along its top: Today's list, the dose beneath a prayer,
/// the completion plaque. Ink only on it: inkSoft is too faint there.
class Recess extends StatelessWidget {
  const Recess(this.color, {super.key, required this.child, this.padding});
  final Color color;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      ShurafatEdge(color),
      ColoredBox(
        color: color,
        child: padding == null
            ? child
            : Padding(padding: padding!, child: child),
      ),
    ],
  );
}

/// A line cut across the wall, [width] thick in [color], with the lit lip
/// below it in [lit] if given: a prayer across the day's list, or now.
class Cut extends StatelessWidget {
  const Cut(this.color, {super.key, this.lit, this.width = 1});
  final Color color;
  final Color? lit;
  final double width;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        height: width,
        width: double.infinity,
        child: ColoredBox(color: color),
      ),
      if (lit case final lit?)
        SizedBox(
          height: 1,
          width: double.infinity,
          child: ColoredBox(color: lit),
        ),
    ],
  );
}

/// A thin Sadu band: two hairlines with a row of diamond "eyes" between,
/// dividing what is now from what comes after.
class SaduBand extends StatelessWidget {
  const SaduBand(this.color, {super.key, this.height = 10});
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(painter: _Sadu(color)),
    ),
  );
}

class _Sadu extends CustomPainter {
  _Sadu(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, r = h / 2 - 2, step = h * 1.6;
    final line = Paint()
      ..color = color
      ..strokeWidth = 1;
    final open = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final fill = Paint()..color = color;
    canvas
      ..drawLine(Offset(0, .5), Offset(w, .5), line)
      ..drawLine(Offset(0, h - .5), Offset(w, h - .5), line);
    final n = (w / step).floor();
    var x = (w - (n - 1) * step) / 2;
    for (var i = 0; i < n; i++, x += step) {
      // Alternate solid and open eyes, as a woven band does.
      canvas.drawPath(eye(Offset(x, h / 2), r, r), i.isEven ? fill : open);
    }
  }

  @override
  bool shouldRepaint(_Sadu old) => old.color != color;
}
