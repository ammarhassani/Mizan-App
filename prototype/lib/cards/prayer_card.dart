import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../clay/opening.dart';
import '../strings.dart';
import 'card_shell.dart';
import 'critical_card.dart';

/// The prayer is an opening cut in the wall, the live sky inside it and its
/// name set there in Arabic, whatever the language; in English the English
/// name stands beside it. Nothing on the Now screen ranks above it. Prayed
/// (or a swipe up anywhere) closes the opening; there is no Skip or Snooze
/// on an obligatory prayer (Q10).
class PrayerCard extends StatefulWidget {
  const PrayerCard(this.input, {super.key, this.beneath});
  final CardIn input;

  /// A critical dose due now: written beneath the opening, smaller, with its
  /// own slabs. Never hidden behind the prayer, never in its place.
  final CardIn? beneath;

  @override
  State<PrayerCard> createState() => _PrayerCardState();
}

class _PrayerCardState extends State<PrayerCard>
    with SingleTickerProviderStateMixin {
  // Preserve: under the OS reduce-motion setting it is skipped outright, not
  // run at 5% speed.
  late final _close = AnimationController(
    vsync: this,
    duration: widget.input.look.t.reward,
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
      ..duration = input.look.t.reward
      ..forward(from: 0).then((_) {
        if (mounted) input.log(input.doneKind);
      });
  }

  @override
  Widget build(BuildContext context) {
    final CardIn(:card, :look, :s, :claim) = widget.input;
    final t = look.t;
    final p = PrayerId.values.byName(card.ref.id);
    final arabic = const S(Lang.ar).prayer(p, jumuah: card.isJumuah);
    final opening = AnimatedBuilder(
      animation: _close,
      builder: (context, _) => PrayerOpening(
        skyKey: skyKey,
        sky: look.sky,
        wall: look.wall,
        reveal: look.shade,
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
    // Level with the Arabic name: below the crown, centred in the rest.
    final english = Column(
      children: [
        const Spacer(flex: 20),
        Expanded(
          flex: 80,
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: s.ar
                ? null
                : look.text(
                    s.prayer(p, jumuah: card.isJumuah),
                    t.title,
                    weight: FontWeight.w500,
                    display: true,
                  ),
          ),
        ),
      ],
    );
    final lines = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (card.deadline case final end?) ...[
          look.text(s.openUntil(end), t.body, color: look.muted),
          look.gap(2),
        ],
        narrow(
          look.slab(card.acknowledgeOnly ? s.gotIt : s.prayed, () {
            if (claim()) _prayed();
          }, key: primaryKey),
        ),
      ],
    );
    final dose = widget.beneath;
    return Swipe(
      t: t,
      claim: claim,
      fly: false,
      onDone: _prayed,
      child: CustomMultiChildLayout(
        delegate: _Stacked(gap: t.space(4), minOpening: 96),
        children: [
          LayoutId(
            id: _Part.opening,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 3, child: opening),
                look.gap(4),
                Expanded(flex: 2, child: english),
              ],
            ),
          ),
          LayoutId(id: _Part.lines, child: lines),
          if (dose != null)
            LayoutId(
              id: _Part.dose,
              child: SingleChildScrollView(
                child: CriticalCard(dose, compact: true),
              ),
            ),
        ],
      ),
    );
  }
}

enum _Part { opening, lines, dose }

/// Top to bottom: the opening, its lines (Open until, Prayed), the dose
/// beneath. Prayed never leaves the screen and the dose always gets what
/// is left once the opening has its minimum; the opening then grows into
/// whatever space remains, up to a limit.
class _Stacked extends MultiChildLayoutDelegate {
  _Stacked({required this.gap, required this.minOpening});
  final double gap, minOpening;

  @override
  void performLayout(Size size) {
    final w = size.width;
    final lines = layoutChild(
      _Part.lines,
      BoxConstraints(minWidth: w, maxWidth: w, maxHeight: size.height),
    );
    var dose = 0.0;
    if (hasChild(_Part.dose)) {
      final room = size.height - lines.height - minOpening - 2 * gap;
      dose = layoutChild(
        _Part.dose,
        BoxConstraints(minWidth: w, maxWidth: w, maxHeight: math.max(0, room)),
      ).height;
    }
    final opening =
        (size.height - lines.height - gap - (dose > 0 ? dose + gap : 0)).clamp(
          0.0,
          360.0,
        );
    layoutChild(
      _Part.opening,
      BoxConstraints.tightFor(width: w, height: opening),
    );
    positionChild(_Part.opening, Offset.zero);
    positionChild(_Part.lines, Offset(0, opening + gap));
    if (hasChild(_Part.dose)) {
      positionChild(_Part.dose, Offset(0, opening + gap + lines.height + gap));
    }
  }

  @override
  bool shouldRelayout(_Stacked old) =>
      old.gap != gap || old.minOpening != minOpening;
}
