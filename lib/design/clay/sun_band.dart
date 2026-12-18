import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../look.dart';
import '../sky.dart';
import 'slab.dart';
import 'sun_arc.dart';

/// A prayer's named tick on the band (tests tap it).
Key tickKey(PrayerId p) => ValueKey<Object>(('tick', p));

/// One Mizan day across the width, Fajr to the next Fajr, as on a
/// muwaqqit's instrument: the sun's path engraved in the wall, each half
/// hour's sky filled in beneath it, every prayer cut across it as a tick
/// with its name from [names] under it (none for a prayer not in [names]:
/// a bare tick), the [quiet] times as small quiet ticks, and the sun at
/// [now] (none without). Tapping a name, or the band near a named tick,
/// calls [onTick].
class SunBand extends StatelessWidget {
  const SunBand({
    super.key,
    required this.look,
    required this.day,
    required this.names,
    required this.onTick,
    this.quiet = const [],
    this.now,
  });
  final Look look;
  final PrayerDay day;
  final Map<PrayerId, String> names;
  final List<DateTime> quiet;
  final DateTime? now;
  final ValueChanged<PrayerId> onTick;

  /// The path's own height, and the sun's radius.
  static const _h = 84.0, _r = 6.0;

  @override
  Widget build(BuildContext context) {
    final t = look.t, pd = day;
    final start = pd.start[PrayerId.fajr]!;
    final len = pd.nextFajr.difference(start).inSeconds;
    double f(DateTime x) =>
        (x.difference(start).inSeconds / len).clamp(0.0, 1.0);
    // The sky of each half hour, as an opening would show it then.
    final sky = [
      for (var i = 0; i <= 48; i++)
        () {
          final c = skyAt(
            start.add(Duration(seconds: len * i ~/ 48)),
            pd,
            brightness: look.brightness,
            tokens: t,
          );
          return Color.lerp(c.top, c.bottom, .5)!;
        }(),
    ];
    final named = [
      for (final p in PrayerId.values)
        if (names[p] case final name?) (p, name),
    ];
    final dir = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    TextStyle style(String v) =>
        look.style(t.label, v, weight: FontWeight.w600);

    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        // From the reading start: the sun stays inside both ends.
        double along(double share) => share * (w - 2 * _r) + _r;
        // Names under the band, each centred on its tick; one that would
        // touch the one before drops a row.
        final ends = <double>[];
        final labels = [
          for (final (p, name) in named)
            () {
              final tp = TextPainter(
                text: TextSpan(text: name, style: style(name)),
                textDirection: dir,
                textScaler: scaler,
                maxLines: 1,
              )..layout();
              final size = tp.size;
              tp.dispose();
              final at = f(pd.start[p]!);
              final x = (along(at) - size.width / 2).clamp(
                0.0,
                math.max(0.0, w - size.width),
              );
              var row = ends.indexWhere((end) => end + t.space(2) <= x);
              if (row < 0) {
                row = ends.length;
                ends.add(0);
              }
              ends[row] = x + size.width;
              return (p, name, x, row, size, at);
            }(),
        ];
        final rowH = labels.fold(0.0, (a, l) => math.max(a, l.$5.height));
        final foot = _h + t.space(2);
        double top(int row) => foot + row * (rowH + t.space(1));

        void nearest(Offset o) {
          if (labels.isEmpty) return;
          final x = dir == TextDirection.rtl ? w - o.dx : o.dx;
          final share = ((x - _r) / (w - 2 * _r)).clamp(0.0, 1.0);
          final l = labels.reduce(
            (a, b) => (a.$6 - share).abs() <= (b.$6 - share).abs() ? a : b,
          );
          onTick(l.$1);
        }

        return SizedBox(
          height: top(ends.length),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            // A finger's shortcut: screen readers have each named tick.
            excludeFromSemantics: true,
            onTapUp: (d) => nearest(d.localPosition),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _Band(
                      sun: SunPath(
                        f(pd.sunrise),
                        f(pd.start[PrayerId.dhuhr]!),
                        f(pd.start[PrayerId.maghrib]!),
                      ),
                      rtl: dir == TextDirection.rtl,
                      r: _r,
                      h: _h,
                      sky: sky,
                      ticks: [for (final p in PrayerId.values) f(pd.start[p]!)],
                      quiet: [for (final e in quiet) f(e)],
                      leaders: [
                        for (final (_, _, _, row, _, share) in labels)
                          (share, top(row)),
                      ],
                      now: now == null ? null : f(now!),
                      ink: look.ink,
                      soft: look.muted,
                      wall: look.wall,
                      lit: look.lit,
                    ),
                  ),
                ),
                for (final (p, name, x, row, size, _) in labels)
                  PositionedDirectional(
                    start: x - t.space(1),
                    top: top(row),
                    width: size.width + t.space(2),
                    height: rowH,
                    child: Tap(
                      key: tickKey(p),
                      onTap: () => onTick(p),
                      focus: look.focus,
                      radius: t.radius,
                      // On the wall's plaster: a leader passing under a
                      // name (Isha's under Maghrib's) never crosses it.
                      builder: (_, down) => ColoredBox(
                        color: look.wall,
                        child: Center(
                          child: Text(
                            name,
                            maxLines: 1,
                            softWrap: false,
                            style: style(
                              name,
                            ).copyWith(color: down ? look.muted : look.ink),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Band extends CustomPainter {
  _Band({
    required this.sun,
    required this.rtl,
    required this.r,
    required this.h,
    required this.sky,
    required this.ticks,
    required this.quiet,
    required this.leaders,
    required this.now,
    required this.ink,
    required this.soft,
    required this.wall,
    required this.lit,
  });
  final SunPath sun;
  final bool rtl;
  final double r, h;
  final double? now;
  final List<Color> sky;
  final List<double> ticks, quiet;

  /// Each name's tick and the top of the row it sits in.
  final List<(double, double)> leaders;
  final Color ink, soft, wall, lit;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    double x(double f) {
      final along = f * (w - 2 * r) + r;
      return rtl ? w - along : along;
    }

    double y(double f) =>
        sun.y(f, top: r + 3, horizon: h * .55, bottom: h - r - 3);
    Offset at(double f) => Offset(x(f), y(f));
    Paint stroke(Color c, double width) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    const n = 144;
    final pts = [for (var i = 0; i <= n; i++) at(i / n)];
    final path = Path()..addPolygon(pts, false);
    // The sky beneath the path, down to the band's foot, half hour by half
    // hour.
    final stops = [
      for (var i = 0; i < sky.length; i++) x(i / (sky.length - 1)) / w,
    ];
    canvas.drawPath(
      Path()..addPolygon([
        ...pts,
        Offset(pts.last.dx, h),
        Offset(pts.first.dx, h),
      ], true),
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(w, 0),
          rtl ? sky.reversed.toList() : sky,
          rtl ? stops.reversed.toList() : stops,
        ),
    );
    // Engraved: the lit lip a pixel below, the cut itself above it.
    canvas
      ..drawPath(path.shift(const Offset(0, 1)), stroke(lit, 1.5))
      ..drawPath(path, stroke(ink, 1.5));
    // A name's leader, from the band's foot down to it.
    for (final (f, top) in leaders) {
      canvas.drawLine(Offset(x(f), h + 2), Offset(x(f), top), stroke(soft, 1));
    }
    // Ticks cut across the path, haloed in the wall so they read on any
    // sky; the quiet ones shorter and softer.
    void tick(double f, double half, Color c, double width) {
      final o = at(f);
      final a = o.translate(0, -half), b = o.translate(0, half);
      canvas
        ..drawLine(a, b, stroke(wall, width + 2.5))
        ..drawLine(a, b, stroke(c, width));
    }

    for (final f in ticks) {
      tick(f, 8, ink, 1.5);
    }
    for (final f in quiet) {
      tick(f, 4, soft, 1);
    }
    // The sun: whole by day, a ring below the horizon.
    if (now case final now?) {
      final o = at(now);
      canvas
        ..drawCircle(o, r + 2.5, Paint()..color = wall)
        ..drawCircle(
          o,
          r,
          sun.alt(now) >= 0 ? (Paint()..color = ink) : stroke(ink, 2),
        );
    }
  }

  @override
  bool shouldRepaint(_Band old) =>
      old.sun != sun ||
      old.now != now ||
      old.rtl != rtl ||
      old.r != r ||
      old.h != h ||
      old.ink != ink ||
      old.soft != soft ||
      old.wall != wall ||
      old.lit != lit ||
      !listEquals(old.sky, sky) ||
      !listEquals(old.ticks, ticks) ||
      !listEquals(old.quiet, quiet) ||
      !listEquals(old.leaders, leaders);
}
