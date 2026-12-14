import 'dart:math' as math;

import 'package:flutter/material.dart' show Theme;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../../app/l10n_ext.dart';
import '../../../design/clay/opening.dart';
import '../../../design/look.dart';
import '../../../design/sky.dart';
import '../../../design/tokens.dart';
import '../../../l10n/app_localizations.dart';
import 'card_input.dart';
import 'critical_card.dart';

/// The prayer is an opening cut in the wall, the live sky inside it and its
/// name set there in Arabic, whatever the language; in English the English
/// name stands beside it. Nothing on the Now screen ranks above it: Prayed
/// is the one accent. Prayed (or a swipe up on the prayer) closes the
/// opening; there is no Skip, Snooze or "Not yet" on an obligatory prayer.
class PrayerCard extends StatefulWidget {
  const PrayerCard(
    this.input, {
    super.key,
    this.beneath = const [],
    this.combine,
  });
  final CardInput input;

  /// Critical doses due now, written beneath the opening, smaller, each
  /// with its own answers: never hidden behind the prayer, never in its
  /// place, and outside its swipe.
  final List<CardInput> beneath;

  /// A traveller staying: "Prayed Asr with it", under Prayed.
  final Widget? combine;

  @override
  State<PrayerCard> createState() => _PrayerCardState();
}

final _arabic = lookupAppLocalizations(const Locale('ar'));

class _PrayerCardState extends State<PrayerCard>
    with SingleTickerProviderStateMixin {
  // Preserve: under the OS reduce-motion setting it is skipped outright, not
  // run at 5% speed.
  late final _close = AnimationController(
    vsync: this,
    animationBehavior: AnimationBehavior.preserve,
  );
  final _scroll = ScrollController();

  /// The card is taller than its room and scrolls: then a drag scrolls, and
  /// only the Prayed slab logs the prayer.
  var _scrolls = false;

  @override
  void dispose() {
    _close.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _measure() {
    if (!mounted || !_scroll.hasClients) return;
    final s = _scroll.position.maxScrollExtent > 0;
    if (s != _scrolls) setState(() => _scrolls = s);
  }

  /// The one orchestrated moment: the sky brightens for a beat, plaster
  /// fills the opening, then the prayer is logged and the next item is
  /// written in. With reduce motion, logged at once (a crossfade follows).
  void _prayed() {
    final input = widget.input;
    if (MediaQuery.disableAnimationsOf(context)) {
      input.log(input.doneKind);
      return;
    }
    _close
      ..duration = context.tokens.reward
      ..forward(from: 0).then((_) {
        if (mounted) input.log(input.doneKind);
      });
  }

  @override
  Widget build(BuildContext context) {
    final CardInput(:card, :ctx, :now, :claim) = widget.input;
    final t = context.tokens, l = context.l10n;
    final look = Look.of(
      context,
      sky: skyAt(
        now,
        ctx.clock.prayerDay(ctx.mizanDay),
        brightness: Theme.of(context).brightness,
        tokens: t,
      ),
    );
    final p = PrayerId.values.byName(card.ref.id);
    final arabic = prayerWord(_arabic, p, jumuah: card.isJumuah);
    final nameStyle = look.style(
      t.prayerName,
      arabic,
      weight: FontWeight.w500,
      color: look.sky.onSky,
      display: true,
    );
    final opening = AnimatedBuilder(
      animation: _close,
      builder: (context, _) => PrayerOpening(
        skyKey: skyKey,
        sky: look.sky,
        wall: look.wall,
        reveal: look.shade,
        // The beat is daylight in either theme: the palest plaster there is.
        lit: t.light.onAccent,
        seam: look.muted,
        duration: t.motion(context, t.slow),
        close: _close.value,
        child: Text(arabic, style: nameStyle),
      ),
    );
    // In English the name stands level with the Arabic one, below the
    // crown, and shrinks rather than break mid-word. In Arabic nothing
    // stands beside it, so the opening takes the width.
    final english = context.prayerName(p, jumuah: card.isJumuah);
    final row = look.arabic
        ? opening
        : Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 3, child: opening),
              look.gap(4),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    const Spacer(flex: 20),
                    Expanded(
                      flex: 80,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                          english,
                          maxLines: 1,
                          softWrap: false,
                          style: look.style(
                            t.title,
                            english,
                            weight: FontWeight.w500,
                            display: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
    // Until its chosen end (window().end, the card's deadline) the prayer
    // is open until then; after it, still owed, the card turns neutral:
    // never "late" (red line 5).
    final lines = [
      if (card.deadline case final end?)
        now.isBefore(end) ? l.openUntil(context.hm(end)) : l.prayItNow,
      if (card.shortened) l.twoRakahs(context.n(2)),
    ];
    final note = lines.isEmpty
        ? null
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final l in lines) look.text(l, t.body, color: look.muted),
            ],
          );
    final prayed = narrow(
      look.slab(
        l.prayed,
        () {
          if (claim()) _prayed();
        },
        key: primaryKey,
        accent: true,
      ),
    );
    final gap = t.space(4), half = SizedBox(height: gap / 2);
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
    return LayoutBuilder(
      builder: (context, box) {
        // Never below its floor: the name at the size the opening's width
        // allows. Past that the card scrolls rather than shrink (REVIEW 13).
        final floor = _floor(
          arabic,
          nameStyle,
          MediaQuery.textScalerOf(context),
          look.arabic ? box.maxWidth : (box.maxWidth - gap) * 3 / 5,
        );
        return Swipe(
          claim: claim,
          fly: false,
          enabled: !_scrolls,
          onDone: _prayed,
          builder: (context, lift) => SingleChildScrollView(
            controller: _scroll,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Spare room goes to the opening, up to [_maxOpening].
                    Flexible(
                      child: _Floor(
                        floor,
                        math.max(floor, _maxOpening),
                        child: lift(row, key: cardKey),
                      ),
                    ),
                    SizedBox(height: gap),
                    if (note != null) ...[lift(note), half],
                    lift(
                      widget.combine == null
                          ? prayed
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [prayed, widget.combine!],
                            ),
                    ),
                    // Outside the swipe: a dose is never logged by it.
                    for (final d in widget.beneath) ...[
                      half,
                      beneath(context, d),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The opening never grows past this.
const _maxOpening = 360.0;

/// The opening's floor: the Arabic [name] as large as the opening's [width]
/// lets it be (never past its own scaled size), in the band below the
/// crown. The opening never gives it up.
double _floor(String name, TextStyle style, TextScaler scaler, double width) {
  final tp = TextPainter(
    text: TextSpan(text: name, style: style),
    textDirection: TextDirection.rtl,
    textScaler: scaler,
  )..layout();
  final room = width * (1 - 2 * nameMargin) - 2 * revealDepth;
  final h = tp.height * math.min(1.0, room / tp.width) / (1 - crownShare);
  tp.dispose();
  return h.ceilToDouble();
}

/// Holds the opening between [min] and [max]; to an intrinsic-height
/// measure it is [min] tall, so the opening (which lays its name out by
/// its size) is never asked.
class _Floor extends SingleChildRenderObjectWidget {
  const _Floor(this.min, this.max, {super.child});
  final double min, max;

  BoxConstraints get _c => BoxConstraints(minHeight: min, maxHeight: max);

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFloor(_c);

  @override
  void updateRenderObject(BuildContext context, _RenderFloor r) =>
      r.additionalConstraints = _c;
}

class _RenderFloor extends RenderConstrainedBox {
  _RenderFloor(BoxConstraints c) : super(additionalConstraints: c);

  @override
  double computeMinIntrinsicHeight(double width) =>
      additionalConstraints.minHeight;
  @override
  double computeMaxIntrinsicHeight(double width) =>
      additionalConstraints.minHeight;
  @override
  double computeMinIntrinsicWidth(double height) => 0;
  @override
  double computeMaxIntrinsicWidth(double height) => 0;
}
