import 'package:flutter/widgets.dart';

import '../tokens.dart';

/// A [Glyph] cut into the plaster: drawn in [color] with, below each cut, a
/// 1 px lip in [lit] where the light catches it. Never an icon font.
class Mark extends StatelessWidget {
  const Mark(this.glyph, this.color, {super.key, this.lit, this.size = 28});
  final Glyph glyph;
  final Color color;
  final Color? lit;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _MarkPainter(
        glyph,
        color,
        lit,
        Directionality.maybeOf(context) ?? TextDirection.ltr,
      ),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.glyph, this.color, this.lit, this.dir);
  final Glyph glyph;
  final Color color;
  final Color? lit;
  final TextDirection dir;

  @override
  void paint(Canvas canvas, Size size) {
    if (lit case final lit?) {
      canvas
        ..save()
        ..translate(0, 1);
      _draw(canvas, size, lit);
      canvas.restore();
    }
    _draw(canvas, size, color);
  }

  void _draw(Canvas canvas, Size size, Color c) {
    final w = size.width, h = size.height;
    Offset p(double x, double y) => Offset(w * x, h * y);
    Path poly(List<Offset> pts, {bool close = false}) {
      final path = Path()..addPolygon(pts, close);
      return path;
    }

    final line = Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = (w / 12).clamp(1.5, 4.0)
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    final fill = Paint()..color = c;
    switch (glyph) {
      case Glyph.opening:
        // Cut right through: a dark hole, as wide as the big opening is
        // for its height (a narrower one reads as a tower).
        canvas.drawPath(
          openingPath(
            Rect.fromLTRB(w * .2, h * .1, w * .8, h * .92),
            crown: h * .26,
          ),
          fill,
        );
      case Glyph.beam:
        // A palm-trunk roof beam, its two pegs below.
        canvas
          ..drawRect(Rect.fromLTRB(w * .06, h * .36, w * .94, h * .54), fill)
          ..drawRect(Rect.fromLTRB(w * .22, h * .54, w * .32, h * .7), fill)
          ..drawRect(Rect.fromLTRB(w * .68, h * .54, w * .78, h * .7), fill);
      case Glyph.diamond:
        // The Sadu "eye": a diamond with a diamond inside.
        canvas
          ..drawPath(
            poly([p(.5, .1), p(.9, .5), p(.5, .9), p(.1, .5)], close: true),
            line,
          )
          ..drawPath(
            poly([p(.5, .36), p(.64, .5), p(.5, .64), p(.36, .5)], close: true),
            fill,
          );
      case Glyph.frond:
        // A palm frond: three chevrons up its stem.
        canvas.drawLine(p(.5, .2), p(.5, .92), line);
        for (final y in [.14, .38, .62]) {
          canvas.drawPath(poly([p(.2, y + .2), p(.5, y), p(.8, y + .2)]), line);
        }
      case Glyph.pennant:
        canvas
          ..drawLine(p(.28, .1), p(.28, .9), line)
          ..drawPath(
            poly([p(.28, .1), p(.84, .3), p(.28, .5)], close: true),
            fill,
          );
      case Glyph.tick:
        canvas.drawPath(
          poly([p(.16, .52), p(.4, .76), p(.86, .24)]),
          line..strokeWidth = (w / 9).clamp(2.0, 5.0),
        );
      case Glyph.back:
        // Points to where reading starts.
        final ltr = dir == TextDirection.ltr;
        final (tip, base) = ltr ? (.28, .72) : (.72, .28);
        canvas.drawPath(
          poly([p(tip, .5), p(base, .2), p(base, .8)], close: true),
          fill,
        );
      case Glyph.knobs:
        canvas.drawPath(
          poly([p(.5, .22), p(.78, .5), p(.5, .78), p(.22, .5)], close: true),
          line,
        );
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.glyph != glyph ||
      old.color != color ||
      old.lit != lit ||
      old.dir != dir;
}

/// A Najdi opening on [r]: a tall rectangle under a stepped triangle,
/// [steps] steps a side, [crown] tall (a third of the width by default).
Path openingPath(Rect r, {int steps = 3, double? crown}) {
  final c = crown ?? r.width / 3;
  final top = r.top + c;
  final dx = r.width / 2 / (steps + 1), dy = c / steps;
  final left = <Offset>[Offset(r.left, top)];
  for (var i = 1; i <= steps; i++) {
    left
      ..add(Offset(r.left + dx * i, top - dy * (i - 1)))
      ..add(Offset(r.left + dx * i, top - dy * i));
  }
  final right = [
    for (final o in left.reversed) Offset(r.right - (o.dx - r.left), o.dy),
  ];
  return Path()..addPolygon([
    Offset(r.left, r.bottom),
    ...left,
    ...right,
    Offset(r.right, r.bottom),
  ], true);
}
