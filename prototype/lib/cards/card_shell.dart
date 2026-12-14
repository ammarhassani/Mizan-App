import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../fixture.dart';
import '../sky.dart';
import '../strings.dart';
import '../tokens.dart';

const primaryKey = ValueKey('primary');
const cardKey = ValueKey('card');

/// Everything a card needs to draw itself. Text only ever sits on
/// [SkyColors.surface], in [ink] or [muted].
class Look {
  const Look(this.t, this.sky, this.s, this.brightness);
  final MizanTokens t;
  final SkyColors sky;
  final S s;
  final Brightness brightness;

  Color accent(MizanKind k) => t.palette(brightness).kinds[k]!;
  Color get ink => sky.onSurface;
  Color get muted => sky.onSurfaceMuted;

  static final _arabic = RegExp(r'[؀-ۿ]');

  /// [step] for [sample]: Arabic gets its own face and taller lines, even
  /// inside the English UI (a user's Arabic item name).
  TextStyle style(
    TypeStep step,
    String sample, {
    FontWeight weight = FontWeight.w400,
    Color? color,
  }) {
    final arabic = s.ar || _arabic.hasMatch(sample);
    return TextStyle(
      fontFamily: arabic ? t.arabicFont : t.latinFont,
      fontFamilyFallback: [t.arabicFont, t.latinFont],
      fontSize: step.size,
      height: arabic ? step.arabicHeight : step.latinHeight,
      fontWeight: weight,
      color: color ?? ink,
    );
  }

  Text text(
    String v,
    TypeStep step, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    TextAlign? align,
  }) => Text(
    v,
    style: style(step, v, weight: weight, color: color),
    textAlign: align,
  );

  Widget gap(int step) => SizedBox.square(dimension: t.space(step));

  /// Mark, title, a stronger [lead] line if any, then quiet lines: the body
  /// of every card but prayer's.
  Widget body(
    Widget mark,
    String title,
    List<String?> lines, {
    String? lead,
    List<Widget> extra = const [],
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      mark,
      gap(5),
      text(title, t.display, weight: FontWeight.w600),
      if (lead != null) ...[
        gap(2),
        text(lead, t.title, weight: FontWeight.w600),
      ],
      for (final l in lines.nonNulls) ...[
        gap(2),
        text(l, t.body, color: muted),
      ],
      ...extra,
    ],
  );

  ButtonStyle _button(String label, Color fg, {Color? bg, BorderSide? side}) =>
      ButtonStyle(
        foregroundColor: WidgetStatePropertyAll(fg),
        backgroundColor: bg == null ? null : WidgetStatePropertyAll(bg),
        overlayColor: WidgetStatePropertyAll(fg.withValues(alpha: 0.08)),
        textStyle: WidgetStatePropertyAll(
          style(t.body, label, weight: FontWeight.w600),
        ),
        minimumSize: const WidgetStatePropertyAll(Size(48, 52)),
        padding: WidgetStatePropertyAll(
          EdgeInsetsDirectional.symmetric(
            horizontal: t.space(4),
            vertical: t.space(2),
          ),
        ),
        side: side == null ? null : WidgetStatePropertyAll(side),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(t.radiusMedium),
          ),
        ),
      );

  /// The one strong button on a card.
  Widget solid(String label, Color bg, VoidCallback onTap, {Key? key}) =>
      FilledButton(
        key: key,
        onPressed: onTap,
        style: _button(label, sky.surface, bg: bg),
        child: Text(label, textAlign: TextAlign.center),
      );

  /// A real choice that is not the main one (Skipped, Not sure).
  Widget outline(String label, VoidCallback onTap, {Key? key}) =>
      OutlinedButton(
        key: key,
        onPressed: onTap,
        style: _button(
          label,
          ink,
          side: BorderSide(color: muted.withValues(alpha: 0.5)),
        ),
        child: Text(label, textAlign: TextAlign.center),
      );

  /// A quick-add amount, tinted by its kind.
  Widget chip(String label, Color accent, VoidCallback onTap) => TextButton(
    onPressed: onTap,
    style: _button(label, ink, bg: accent.withValues(alpha: .12)).copyWith(
      textStyle: WidgetStatePropertyAll(
        style(t.label, label, weight: FontWeight.w600),
      ),
      minimumSize: const WidgetStatePropertyAll(Size(48, 40)),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
    ),
    child: Text(label),
  );

  /// Quiet text actions beside the swipe.
  Widget quiet(String label, VoidCallback onTap, {Key? key}) => TextButton(
    key: key,
    onPressed: onTap,
    style: _button(label, muted).copyWith(
      textStyle: WidgetStatePropertyAll(
        style(t.label, label, weight: FontWeight.w600),
      ),
      minimumSize: const WidgetStatePropertyAll(Size(48, 48)),
      padding: WidgetStatePropertyAll(
        EdgeInsetsDirectional.symmetric(horizontal: t.space(3)),
      ),
    ),
    child: Text(label, textAlign: TextAlign.center),
  );
}

/// What a timed card shows and can do: one occurrence from the engine.
class CardIn {
  const CardIn(
    this.card,
    this.ctx,
    this.look,
    this.log,
    this.seeDay,
    this.claim, {
    required this.now,
  });
  final NowCard card;
  final DayContext ctx;
  final Look look;
  final tz.TZDateTime now;

  /// Logs [kind] against this card's occurrence, unguarded: use [act].
  final void Function(EventKind kind) log;
  final VoidCallback seeDay;

  /// Takes this card's one action; false if one is already under way (a
  /// Skip tapped while the card flies off must not log a second kind).
  final bool Function() claim;

  void act(EventKind kind) {
    if (claim()) log(kind);
  }

  /// Prayers kept as anchors only are acknowledged, not logged as prayed.
  EventKind get doneKind =>
      card.acknowledgeOnly ? EventKind.acknowledged : EventKind.done;

  S get s => look.s;
  Item get item => ctx.items[card.ref.id]!.at(ctx.mizanDay)!;
  String get name => s.item(item.id, item.name);
  Timing get timing =>
      item.timings[int.parse(card.occurrenceKey.split('|').last)];
  tz.TZDateTime get dayEnd => ctx.clock.prayerDay(ctx.mizanDay).nextFajr;

  String _anchor(AnchorRef a) {
    String named(String id) => s.item(id, ctx.items[id]?.latest.name ?? id);
    return switch (a) {
      PrayerStartAnchor(:final prayer) => s.prayer(prayer),
      AxiomEndAnchor(:final axiomId) => named(axiomId),
      ItemDoneAnchor(:final itemId) => named(itemId),
      _ => '',
    };
  }

  String _clock(ClockRef c) => s.hm(DateTime(2000, 1, 1, c.hour, c.minute));

  /// "After Asr, until 17:06": the item's own timing, then its real deadline
  /// when it falls before the day ends.
  String? get timingPhrase {
    final when = switch (timing) {
      AfterEventTiming(:final anchor) => s.after(_anchor(anchor)),
      WindowTiming(start: final ClockRef a, end: final ClockRef b) =>
        '${_clock(a)}–${_clock(b)}',
      FixedTiming(at: final ClockRef a) => _clock(a),
      _ => null,
    };
    final end = card.deadline;
    if (end == null || !end.isBefore(dayEnd)) return when;
    return when == null ? s.until(end) : s.join(when, s.until(end));
  }

  /// A task's own appointment time, never the deadline (which adds grace).
  String? get appointment => switch (timing) {
    FixedTiming(at: final ClockRef a, :final duration) =>
      duration == null
          ? _clock(a)
          : s.forMinutes(_clock(a), duration.inMinutes),
    _ => timingPhrase,
  };
}

/// What [c] is called, on its card and in the Next line.
String cardTitle(NowCard c, DayContext ctx, S s) => switch (c.ref.type) {
  RefType.prayer => s.prayer(
    PrayerId.values.byName(c.ref.id),
    jumuah: c.isJumuah,
  ),
  RefType.season => s.title(
    fixtureSeasons.cards.firstWhere((d) => d.id == c.ref.id).title,
  ),
  _ => s.item(c.ref.id, ctx.items[c.ref.id]!.latest.name),
};

/// When [c] is due by its own timing: the engine starts a fixed item early
/// by its reminder lead.
tz.TZDateTime? ownStart(NowCard c, DayContext ctx) {
  final start = c.start;
  if (start == null || c.ref.type != RefType.item) return start;
  final item = ctx.items[c.ref.id]!.at(ctx.mizanDay)!;
  final timing = item.timings[int.parse(c.occurrenceKey.split('|').last)];
  return timing is FixedTiming
      ? start.add(item.reminderLead ?? Duration.zero)
      : start;
}

/// The paper every card is made of: a body that scrolls only when it must
/// (very large text) above a footer that never leaves the screen.
class CardShell extends StatelessWidget {
  const CardShell({
    super.key,
    required this.look,
    required this.body,
    required this.footer,
  });
  final Look look;
  final Widget body, footer;

  @override
  Widget build(BuildContext context) {
    final t = look.t, glass = t.cardStyle == CardStyle.glass;
    final radius = BorderRadius.circular(t.cardRadius);
    final paper = Material(
      color: glass
          ? look.sky.surface.withValues(alpha: glassAlpha)
          : look.sky.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: t.cardStyle == CardStyle.outline
            ? BorderSide(color: look.muted, width: 1.5)
            : BorderSide.none,
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          t.space(5),
          t.space(6),
          t.space(5),
          t.space(3),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: box.maxHeight),
                    child: body,
                  ),
                ),
              ),
            ),
            look.gap(3),
            footer,
          ],
        ),
      ),
    );
    return glass
        ? ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
              child: paper,
            ),
          )
        : paper;
  }
}

/// A card done by swiping up: prayer, habit, timed intake, task, season.
/// Skip and Snooze are buttons, a different gesture from done (§6.2).
class SwipeCard extends StatelessWidget {
  const SwipeCard({
    super.key,
    required this.input,
    required this.accent,
    required this.body,
    this.hint,
    this.skippable = true,
  });
  final CardIn input;
  final Color accent;
  final Widget body;
  final String? hint;

  /// False for an obligatory prayer: no Skip or Snooze (Q10).
  final bool skippable;

  @override
  Widget build(BuildContext context) {
    final CardIn(:look, :s, :act, :doneKind) = input;
    final label = hint ?? s.swipeDone;
    return Swipe(
      t: look.t,
      claim: input.claim,
      onDone: () => input.log(doneKind),
      child: CardShell(
        look: look,
        body: body,
        footer: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Screen readers can't swipe: double-tap does it for them.
            Semantics(
              button: true,
              label: label,
              onTap: () => act(doneKind),
              excludeSemantics: true,
              child: MouseRegion(
                key: primaryKey,
                cursor: SystemMouseCursors.grab,
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    vertical: look.t.space(1),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.keyboard_arrow_up_rounded, color: accent),
                      look.text(
                        label,
                        look.t.label,
                        color: look.muted,
                        align: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            look.gap(1),
            Wrap(
              alignment: WrapAlignment.center,
              children: [
                if (skippable) ...[
                  look.quiet(s.skipToday, () => act(EventKind.skipped)),
                  look.quiet(s.snooze, () => act(EventKind.snoozed)),
                ],
                look.quiet(s.seeWholeDay, input.seeDay),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Swipe up = done: the card lifts with the finger and flies off; a short
/// drag settles back; a downward drag resists.
class Swipe extends StatefulWidget {
  const Swipe({
    super.key,
    required this.t,
    required this.claim,
    required this.onDone,
    required this.child,
  });
  final MizanTokens t;

  /// Called as the card starts to fly; false keeps it (another action won).
  final bool Function() claim;
  final VoidCallback onDone;
  final Widget child;

  @override
  State<Swipe> createState() => _SwipeState();
}

class _SwipeState extends State<Swipe> with SingleTickerProviderStateMixin {
  late final _dy = AnimationController.unbounded(vsync: this);
  var _raw = 0.0, _h = 1.0, _flying = false;

  @override
  void dispose() {
    _dy.dispose();
    super.dispose();
  }

  void _end(DragEndDetails d) {
    final t = widget.t;
    final go = d.velocity.pixelsPerSecond.dy < -700 || _dy.value < -_h / 4;
    if (go && widget.claim()) {
      // In flight the card takes no more touches: one action per card.
      setState(() => _flying = true);
      _dy
          .animateTo(
            -_h * 1.2,
            duration: t.motion(context, t.standard),
            curve: Curves.easeIn,
          )
          .then((_) {
            if (mounted) widget.onDone();
          });
    } else {
      _dy.animateTo(
        0,
        duration: t.motion(context, t.quick),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      _h = box.maxHeight;
      return IgnorePointer(
        ignoring: _flying,
        child: GestureDetector(
          key: cardKey,
          onVerticalDragStart: (_) {
            _dy.stop();
            _raw = _dy.value;
          },
          onVerticalDragUpdate: (d) {
            _raw += d.delta.dy;
            _dy.value = _raw < 0 ? _raw : _raw / 4;
          },
          onVerticalDragEnd: _end,
          child: AnimatedBuilder(
            animation: _dy,
            child: widget.child,
            builder: (context, child) {
              final lift = (-_dy.value / _h).clamp(0.0, 1.0);
              return Transform.translate(
                offset: Offset(0, _dy.value),
                child: Transform.scale(scale: 1 + 0.04 * lift, child: child),
              );
            },
          ),
        ),
      );
    },
  );
}

/// A kind's silhouette (the tokens' [KindShape]) so kind never rests on
/// color alone; null draws the crescent of a season card.
class Mark extends StatelessWidget {
  const Mark(this.shape, this.color, {super.key, this.size = 28});
  final KindShape? shape;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _MarkPainter(shape, color),
    ),
  );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.shape, this.color);
  final KindShape? shape;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w / 12
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    switch (shape) {
      case KindShape.arch:
        canvas.drawPath(
          archPath(Rect.fromLTWH(w * .2, h * .1, w * .6, h * .82)),
          line,
        );
      case KindShape.bar:
        canvas.drawRRect(
          RRect.fromLTRBR(0, h * .4, w, h * .6, Radius.circular(h)),
          fill,
        );
      case KindShape.capsule:
        // A two-tone capsule at a tilt: one half filled.
        canvas
          ..save()
          ..translate(w / 2, h / 2)
          ..rotate(-math.pi / 4);
        final pill = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: w * .38, height: h * .9),
          Radius.circular(w),
        );
        canvas
          ..save()
          ..clipRect(Rect.fromLTRB(-w, 0, w, h))
          ..drawRRect(pill, fill)
          ..restore()
          ..drawRRect(pill, line)
          ..restore();
      case KindShape.leaf:
        canvas
          ..drawPath(
            Path()
              ..moveTo(w * .15, h * .85)
              ..quadraticBezierTo(w * .1, h * .12, w * .85, h * .15)
              ..quadraticBezierTo(w * .88, h * .9, w * .15, h * .85)
              ..close(),
            line,
          )
          ..drawLine(Offset(w * .15, h * .85), Offset(w * .55, h * .45), line);
      case KindShape.flag:
        // A pennant on its pole: something marked to do.
        canvas
          ..drawLine(Offset(w * .26, h * .9), Offset(w * .26, h * .1), line)
          ..drawPath(
            Path()
              ..moveTo(w * .26, h * .12)
              ..lineTo(w * .84, h * .32)
              ..lineTo(w * .26, h * .52)
              ..close(),
            fill,
          );
      case null:
        canvas.drawPath(
          Path.combine(
            PathOperation.difference,
            Path()..addOval(
              Rect.fromCircle(center: Offset(w * .5, h * .5), radius: w * .4),
            ),
            Path()..addOval(
              Rect.fromCircle(center: Offset(w * .66, h * .4), radius: w * .34),
            ),
          ),
          fill,
        );
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) =>
      old.shape != shape || old.color != color;
}

/// A pointed (equilateral) arch standing on [r]'s bottom, open at its base.
Path archPath(Rect r) {
  final span = r.width, rise = span * math.sqrt(3) / 2;
  final spring = math.min(r.top + rise, r.bottom);
  return Path()
    ..moveTo(r.left, r.bottom)
    ..lineTo(r.left, spring)
    ..arcToPoint(
      Offset(r.center.dx, spring - rise),
      radius: Radius.circular(span),
    )
    ..arcToPoint(Offset(r.right, spring), radius: Radius.circular(span))
    ..lineTo(r.right, r.bottom);
}
