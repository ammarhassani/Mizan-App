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
    final w = size.width, h = size.height, mid = Offset(w / 2, h / 2);
    Offset p(double x, double y) => Offset(w * x, h * y);
    Path poly(List<Offset> pts, {bool close = false}) =>
        Path()..addPolygon(pts, close);
    // A fresh paint per stroke width: a shared one would carry its width
    // into the next glyph.
    Paint stroke(double width) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.square
      ..strokeJoin = StrokeJoin.miter;
    final line = stroke((w / 12).clamp(1.5, 4.0));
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
          ..drawPath(eye(mid, w * .4, h * .4), line)
          ..drawPath(eye(mid, w * .14, h * .14), fill);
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
          stroke((w / 9).clamp(2.0, 5.0)),
        );
      case Glyph.back:
        // Points to where reading starts.
        final ltr = dir == TextDirection.ltr;
        final (tip, base) = ltr ? (.28, .72) : (.72, .28);
        canvas.drawPath(
          poly([p(tip, .5), p(base, .2), p(base, .8)], close: true),
          fill,
        );
      case Glyph.tent:
        // A tent pitched on its pole, low and wide, its door open.
        canvas.drawPath(
          poly([
            p(.04, .82),
            p(.5, .26),
            p(.96, .82),
            p(.6, .82),
            p(.5, .58),
            p(.4, .82),
          ], close: true),
          fill,
        );
      case Glyph.balance:
        // The mizan: a beam on a post, a pan hanging from each end.
        canvas
          ..drawLine(p(.5, .16), p(.5, .86), line)
          ..drawLine(p(.14, .26), p(.86, .26), line)
          ..drawLine(p(.32, .86), p(.68, .86), line);
        for (final x in [.24, .76]) {
          canvas.drawPath(
            poly([p(x, .26), p(x - .14, .56), p(x + .14, .56)], close: true),
            fill,
          );
        }
      case Glyph.steps:
        // Three bars rising the way the line reads.
        for (final (i, top) in [.6, .4, .18].indexed) {
          final x = .14 + i * .26;
          final (a, b) = dir == TextDirection.ltr
              ? (x, x + .2)
              : (1 - x - .2, 1 - x);
          canvas.drawRect(Rect.fromLTRB(w * a, h * top, w * b, h * .86), fill);
        }
      case Glyph.sliders:
        // Three rails, a block set on each.
        for (final (y, at) in [(.24, .32), (.5, .66), (.76, .44)]) {
          canvas
            ..drawLine(p(.1, y), p(.9, y), line)
            ..drawRect(
              Rect.fromCenter(center: p(at, y), width: w * .16, height: h * .2),
              fill,
            );
        }
      case Glyph.menu:
        // Three roof beams, shorter toward the reading end: what else
        // there is.
        for (final (i, y) in [.24, .5, .76].indexed) {
          final len = .84 - i * .18;
          final (a, b) = dir == TextDirection.ltr
              ? (.08, .08 + len)
              : (.92 - len, .92);
          canvas.drawRect(
            Rect.fromLTRB(w * a, h * (y - .07), w * b, h * (y + .07)),
            fill,
          );
        }
      case Glyph.plus:
        // Two beams crossed: something to add.
        canvas
          ..drawRect(Rect.fromLTRB(w * .14, h * .43, w * .86, h * .57), fill)
          ..drawRect(Rect.fromLTRB(w * .43, h * .14, w * .57, h * .86), fill);
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.glyph != glyph ||
      old.color != color ||
      old.lit != lit ||
      old.dir != dir;
}

/// A Sadu diamond "eye" centred on [c], [rx] and [ry] from its middle to
/// its points: the intake mark and the woven band's eyes.
Path eye(Offset c, double rx, double ry) => Path()
  ..addPolygon([
    c.translate(0, -ry),
    c.translate(rx, 0),
    c.translate(0, ry),
    c.translate(-rx, 0),
  ], true);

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
