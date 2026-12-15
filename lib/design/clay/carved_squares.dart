import 'package:flutter/widgets.dart';

/// A heatmap of carved squares: one per unit in [cells], oldest first, seven
/// to a row from where reading starts. A done unit is filled in [fill]; any
/// other is a square cut into the wall, [recess] inside an [edge]. Never
/// red, and never a gap: the caller passes only the units that count.
class CarvedSquares extends StatelessWidget {
  const CarvedSquares(
    this.cells, {
    super.key,
    required this.fill,
    required this.recess,
    required this.edge,
    this.size = 20,
    this.gap = 4,
  });
  final List<bool> cells;
  final Color fill, recess, edge;
  final double size, gap;

  @override
  Widget build(BuildContext context) {
    double span(int n) => n == 0 ? 0 : n * size + (n - 1) * gap;
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(
          span(cells.length < 7 ? cells.length : 7),
          span((cells.length / 7).ceil()),
        ),
        painter: _Squares(
          cells,
          fill,
          recess,
          edge,
          size,
          gap,
          Directionality.maybeOf(context) ?? TextDirection.ltr,
        ),
      ),
    );
  }
}

class _Squares extends CustomPainter {
  _Squares(
    this.cells,
    this.fill,
    this.recess,
    this.edge,
    this.size,
    this.gap,
    this.dir,
  );
  final List<bool> cells;
  final Color fill, recess, edge;
  final double size, gap;
  final TextDirection dir;

  @override
  void paint(Canvas canvas, Size area) {
    for (final (i, done) in cells.indexed) {
      final x = (i % 7) * (size + gap);
      final r = Rect.fromLTWH(
        dir == TextDirection.ltr ? x : area.width - x - size,
        (i ~/ 7) * (size + gap),
        size,
        size,
      );
      if (done) {
        canvas.drawRect(r, Paint()..color = fill);
      } else {
        canvas
          ..drawRect(r, Paint()..color = recess)
          ..drawRect(
            r.deflate(.5),
            Paint()
              ..color = edge
              ..style = PaintingStyle.stroke,
          );
      }
    }
  }

  @override
  bool shouldRepaint(_Squares old) =>
      old.cells != cells ||
      old.fill != fill ||
      old.recess != recess ||
      old.edge != edge ||
      old.dir != dir;
}
