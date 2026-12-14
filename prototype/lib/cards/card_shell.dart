import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../clay/marks.dart';
import '../clay/slab.dart';
import '../fixture.dart';
import '../sky.dart';
import '../strings.dart';
import '../tokens.dart';

export '../clay/marks.dart' show Mark;

const primaryKey = ValueKey('primary');
const cardKey = ValueKey('card');

/// The sky inside the prayer opening.
const skyKey = ValueKey('sky');

/// A critical dose written beneath an open prayer.
const beneathKey = ValueKey('beneath');

/// Everything an item needs to write itself on the wall: the palette for
/// this brightness, the type roles, the words.
class Look {
  const Look(this.t, this.sky, this.s, this.brightness);
  final MizanTokens t;
  final SkyColors sky;
  final S s;
  final Brightness brightness;

  MizanPalette get pal => t.palette(brightness);
  Color get wall => pal.wall;
  Color get shade => pal.wallShade;
  Color get ink => pal.ink;
  Color get muted => pal.inkSoft;
  Color get accent => pal.accent;
  Color get focus => pal.focus;

  /// The lip of a cut where the light catches it. Derived, not a seventh
  /// token: by day the palest plaster there is (onAccent, the near-white of
  /// a sunlit edge); at night a lamp barely reaches it, so only the shade.
  Color get lit =>
      brightness == Brightness.light ? pal.onAccent : pal.wallShade;

  static final _arabic = RegExp(r'[؀-ۿ]');

  /// [step] for [sample]: Arabic gets its own face and taller lines, even
  /// inside the English UI (a user's Arabic item name). [display] sets it in
  /// the display face (Reem Kufi), for prayer names and the one title.
  TextStyle style(
    TypeStep step,
    String sample, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    bool display = false,
  }) {
    final arabic = s.ar || _arabic.hasMatch(sample);
    return TextStyle(
      fontFamily: display
          ? t.displayFont
          : arabic
          ? t.arabicFont
          : t.latinFont,
      fontFamilyFallback: [t.arabicFont, t.latinFont],
      fontSize: step.size,
      height: arabic ? step.arabicHeight : step.latinHeight,
      fontWeight: weight,
      // The display face is one variable file: weight is its axis.
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      fontFeatures: const [FontFeature.tabularFigures()],
      color: color ?? ink,
      decoration: TextDecoration.none,
    );
  }

  Text text(
    String v,
    TypeStep step, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    TextAlign? align,
    bool display = false,
    int? maxLines,
  }) => Text(
    v,
    style: style(step, v, weight: weight, color: color, display: display),
    textAlign: align,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
  );

  Widget gap(int step) => SizedBox.square(dimension: t.space(step));

  /// [g] cut into the wall.
  Widget glyph(Glyph g, {double size = 28, Color? color}) =>
      Mark(g, color ?? ink, lit: lit, size: size);

  /// [kind]'s mark.
  Widget mark(MizanKind kind, {double size = 28, Color? color}) =>
      glyph(kind.glyph, size: size, color: color);

  /// Mark, the title in the display face, a stronger [lead] line if any,
  /// then quiet lines: every item but prayer's, written on the wall.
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
      gap(3),
      text(title, t.hero, weight: FontWeight.w600, display: true),
      if (lead != null) ...[
        gap(2),
        text(lead, t.title, weight: FontWeight.w500),
      ],
      for (final l in lines.nonNulls) ...[
        gap(1),
        text(l, t.body, color: muted),
      ],
      ...extra,
    ],
  );

  /// A carved slab. [accent] is the one primary action on screen; on a
  /// shaded panel the slab stands out by its wall-colored face. Every slab
  /// is outlined in inkSoft: at night the accent face alone is under 3:1
  /// on the wall, its outline is not.
  Widget slab(
    String label,
    VoidCallback onTap, {
    Key? key,
    bool accent = false,
    bool small = false,
    bool fit = false,
    bool? sunk,
  }) {
    final words = Text(
      label,
      textAlign: TextAlign.center,
      maxLines: fit ? 1 : null,
      softWrap: !fit,
      style: style(
        small ? t.secondary : t.body,
        label,
        weight: sunk ?? false ? FontWeight.w700 : FontWeight.w600,
        color: accent ? pal.onAccent : ink,
      ),
    );
    return Slab(
      key: key,
      onTap: onTap,
      fill: accent ? pal.accent : wall,
      pressedFill: accent ? pal.accent : shade,
      // A chosen choice is sunk and outlined in ink: at night the sunk face
      // is lighter than a raised one, so depth alone would not tell.
      edge: sunk ?? false ? ink : muted,
      focus: pal.focus,
      radius: t.radius,
      minHeight: small ? 44 : 52,
      sunk: sunk,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: t.space(small ? 1 : 4),
        vertical: t.space(2),
      ),
      // [fit]: one line that shrinks to the slab, never a word broken.
      child: fit ? FittedBox(fit: BoxFit.scaleDown, child: words) : words,
    );
  }

  /// A quiet link: underlined words, a full-height touch target.
  Widget link(String label, VoidCallback onTap, {Key? key, TypeStep? step}) =>
      Tap(
        key: key,
        onTap: onTap,
        focus: pal.focus,
        radius: t.radius,
        builder: (context, down) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            child: Text(
              label,
              style:
                  style(
                    step ?? t.secondary,
                    label,
                    weight: FontWeight.w500,
                    color: down ? muted : ink,
                  ).copyWith(
                    decoration: TextDecoration.underline,
                    decorationColor: muted,
                  ),
            ),
          ),
        ),
      );
}

/// What a timed card shows and can do: one occurrence from the engine.
class CardIn {
  const CardIn(
    this.card,
    this.ctx,
    this.look,
    this.log,
    this.claim, {
    required this.now,
  });
  final NowCard card;
  final DayContext ctx;
  final Look look;
  final tz.TZDateTime now;

  /// Logs [kind] against this card's occurrence, unguarded: use [act].
  final void Function(EventKind kind) log;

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

/// Where every item but prayer is written: its body (which scrolls only
/// when it must, at very large text) and right under it the actions, which
/// never leave the screen. No frame: the wall is the page.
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
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Flexible(child: SingleChildScrollView(child: body)),
      look.gap(5),
      footer,
    ],
  );
}

/// One slab at three fifths of the width, on the reading-start side: the
/// grid the prayer opening sets.
Widget narrow(Widget slab) => Row(
  children: [
    Expanded(flex: 3, child: slab),
    const Spacer(flex: 2),
  ],
);

/// An item done by swiping up anywhere on it, or with its visible Done
/// slab: habit, timed intake, task, season. Skip and Snooze are quiet links,
/// a different gesture from done (§6.2).
class SwipeCard extends StatelessWidget {
  const SwipeCard({super.key, required this.input, required this.body});
  final CardIn input;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final CardIn(:look, :s, :act, :doneKind) = input;
    return Swipe(
      t: look.t,
      claim: input.claim,
      onDone: () => input.log(doneKind),
      builder: (context, lift) => lift(
        key: cardKey,
        CardShell(
          look: look,
          body: body,
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              narrow(look.slab(s.done, () => act(doneKind), key: primaryKey)),
              look.gap(1),
              Wrap(
                spacing: look.t.space(5),
                children: [
                  look.link(s.skipToday, () => act(EventKind.skipped)),
                  look.link(s.snooze, () => act(EventKind.snoozed)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Swipe up = done: the item lifts with the finger and flies off; a short
/// drag settles back; a downward drag resists. With [fly] off (a prayer: an
/// opening cannot leave its wall) it settles back and [onDone] plays the
/// prayer's own moment.
///
/// [builder] wraps each part that lifts in `lift`: those parts take the
/// drag and move together, and anything left unwrapped (the dose beneath a
/// prayer) neither starts a swipe nor moves with one.
class Swipe extends StatefulWidget {
  const Swipe({
    super.key,
    required this.t,
    required this.claim,
    required this.onDone,
    required this.builder,
    this.fly = true,
  });
  final MizanTokens t;

  /// Called as the item commits; false keeps it (another action won).
  final bool Function() claim;
  final VoidCallback onDone;
  final Widget Function(BuildContext context, Lift lift) builder;
  final bool fly;

  @override
  State<Swipe> createState() => _SwipeState();
}

/// Makes [part] one of the swipe's lifting parts.
typedef Lift = Widget Function(Widget part, {Key? key});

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
    final go = d.velocity.pixelsPerSecond.dy < -700 || _raw < -_h / 4;
    if (go && widget.claim()) {
      // Committed, the item takes no more touches: one action per item.
      setState(() => _flying = true);
      if (!widget.fly) {
        _dy.animateTo(
          0,
          duration: t.motion(context, t.quick),
          curve: Curves.easeOut,
        );
        widget.onDone();
        return;
      }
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

  Widget _lift(Widget part, {Key? key}) => IgnorePointer(
    ignoring: _flying,
    child: GestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      onVerticalDragStart: (_) {
        _dy.stop();
        _raw = _dy.value;
      },
      onVerticalDragUpdate: (d) {
        _raw += d.delta.dy;
        // A prayer gives a little and no more: the wall holds it.
        final up = widget.fly ? _raw : _raw / 3;
        _dy.value = _raw < 0 ? up : _raw / 4;
      },
      onVerticalDragEnd: _end,
      child: AnimatedBuilder(
        animation: _dy,
        child: part,
        builder: (context, child) =>
            Transform.translate(offset: Offset(0, _dy.value), child: child),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      _h = box.maxHeight;
      return widget.builder(context, _lift);
    },
  );
}
