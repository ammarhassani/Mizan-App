import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart' show Theme;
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

  @override
  void dispose() {
    _close.dispose();
    super.dispose();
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
        child: Text(
          arabic,
          style: look.style(
            t.prayerName,
            arabic,
            weight: FontWeight.w500,
            color: look.sky.onSky,
            display: true,
          ),
        ),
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
    final doses = [for (final d in widget.beneath) beneath(context, d)];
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
    // Clipped: a line with no room is set aside out of view.
    return ClipRect(
      child: Swipe(
        claim: claim,
        fly: false,
        onDone: _prayed,
        builder: (context, lift) => CustomMultiChildLayout(
          delegate: _Stacked(
            gap: t.space(4),
            lines: [for (final d in doses) d.lines.length],
          ),
          children: [
            LayoutId(
              id: _Part.opening,
              child: lift(row, key: cardKey),
            ),
            if (note != null) LayoutId(id: _Part.note, child: lift(note)),
            LayoutId(
              id: _Part.prayed,
              child: lift(
                widget.combine == null
                    ? prayed
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [prayed, widget.combine!],
                      ),
              ),
            ),
            for (final (i, d) in doses.indexed) ...[
              LayoutId(id: (_Part.panel, i), child: d.panel),
              LayoutId(id: (_Part.head, i), child: d.head),
              for (final (j, l) in d.lines.indexed)
                LayoutId(id: (_Part.line, i, j), child: l),
              LayoutId(id: (_Part.foot, i), child: d.foot),
            ],
          ],
        ),
      ),
    );
  }
}

enum _Part { opening, note, prayed, panel, head, line, foot }

/// Top to bottom: the opening, its note (Open until, 2 rak'ahs), Prayed,
/// then each dose beneath (its name, its lines, its answers).
///
/// What must stay on screen comes first: Prayed, and every dose's name and
/// answers. What is left goes to the opening up to [_minOpening], then to
/// the note and the doses' lines in that order, each whole or not at all
/// (a line with no room is set aside out of view), then to the opening
/// again up to [_maxOpening].
// ponytail: checked to 2x Arabic text on a 360×640 phone with a work banner;
// past that what must stay overflows the bottom. Scroll the whole card if a
// larger case matters.
class _Stacked extends MultiChildLayoutDelegate {
  _Stacked({required this.gap, required this.lines});
  final double gap;

  /// How many lines each dose beneath has.
  final List<int> lines;

  static const _minOpening = 96.0, _maxOpening = 360.0;

  @override
  void performLayout(Size size) {
    final full = BoxConstraints(
      minWidth: size.width,
      maxWidth: size.width,
      maxHeight: size.height,
    );
    final half = gap / 2;
    double lay(Object id) => layoutChild(id, full).height;
    final prayed = lay(_Part.prayed);
    final heads = [for (var i = 0; i < lines.length; i++) lay((_Part.head, i))];
    final feet = [for (var i = 0; i < lines.length; i++) lay((_Part.foot, i))];
    // Optional, in the order they get room; the note brings its gap.
    final optional = {
      if (hasChild(_Part.note)) _Part.note: lay(_Part.note) + half,
      for (final (i, n) in lines.indexed)
        for (var j = 0; j < n; j++) (_Part.line, i, j): lay((_Part.line, i, j)),
    };
    final must =
        gap +
        prayed +
        [
          for (var i = 0; i < lines.length; i++) half + heads[i] + feet[i],
        ].fold(0.0, (a, b) => a + b);
    final left = size.height - must;
    final base = left.clamp(0.0, _minOpening);
    var spare = left - base;
    final shown = <Object>{};
    for (final MapEntry(key: id, value: h) in optional.entries) {
      if (h > spare) break;
      shown.add(id);
      spare -= h;
    }
    final opening = (base + spare).clamp(0.0, _maxOpening);
    layoutChild(
      _Part.opening,
      BoxConstraints.tightFor(width: size.width, height: opening),
    );
    positionChild(_Part.opening, Offset.zero);
    var y = opening + gap;
    // Set aside below the clip, out of view.
    void place(Object id, double h) {
      final on = shown.contains(id);
      positionChild(id, Offset(0, on ? y : size.height + 1));
      if (on) y += h;
    }

    if (optional[_Part.note] case final h?) place(_Part.note, h);
    positionChild(_Part.prayed, Offset(0, y));
    y += prayed;
    for (final (i, n) in lines.indexed) {
      y += half;
      final top = y;
      positionChild((_Part.head, i), Offset(0, y));
      y += heads[i];
      for (var j = 0; j < n; j++) {
        place((_Part.line, i, j), optional[(_Part.line, i, j)]!);
      }
      positionChild((_Part.foot, i), Offset(0, y));
      y += feet[i];
      // One panel behind the dose's parts, painted first.
      layoutChild((
        _Part.panel,
        i,
      ), BoxConstraints.tightFor(width: size.width, height: y - top));
      positionChild((_Part.panel, i), Offset(0, top));
    }
  }

  @override
  bool shouldRelayout(_Stacked old) =>
      old.gap != gap || !listEquals(old.lines, lines);
}
