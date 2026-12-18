import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../design/clay/slab.dart';
import '../../design/look.dart';
import '../../design/tokens.dart';

const menuKey = ValueKey('menu');
const addKey = ValueKey('add');

/// The time; "Travelling, staying" or "Sick" while one is on (never
/// Excused); and the commitment running now in its own name: "Work until
/// 16:00", and under it, on a line of its own, "Paused for Dhuhr". While
/// excused a break names no prayer: "On a break until 12:08". At the
/// reading end, the + mark (add an item) and the menu mark.
class StatusLine extends StatelessWidget {
  const StatusLine({
    super.key,
    required this.now,
    required this.banner,
    required this.ctx,
    required this.onAdd,
    required this.onMenu,
    this.onBannerHold,
  });
  final DateTime now;
  final AxiomBanner? banner;
  final DayContext ctx;
  final VoidCallback onAdd, onMenu;

  /// A long press on the commitment's line: its changes.
  final VoidCallback? onBannerHold;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), t = look.t, l = context.l10n;
    final b = banner;
    final ps = statePeriodsFrom(ctx.events);
    final excused =
        b?.pausedFor != null && excusedOn(ctx.mizanDay, ps, ctx.clock);
    // While excused never a prayer's name, whatever the banner holds (red
    // line 10): its break's end, else nothing.
    final pause = switch (b) {
      AxiomBanner(pausedFor: final p?) when !excused => l.pausedFor(
        context.prayerName(p),
      ),
      AxiomBanner(pausedFor: _?, breakUntil: final u?) => l.onBreakUntil(
        context.hm(u),
      ),
      _ => null,
    };
    // Sick or Travelling, one quiet line; Excused never (red line 10).
    final travel = activeState(StateType.travelling, now, ps);
    final states = [
      if (activeState(StateType.sick, now, ps) != null) l.stateSick,
      if (travel != null)
        travel.travelMode == TravelMode.road
            ? l.stateRoadLine
            : l.stateStayingLine,
    ];
    Widget mark(Key key, Glyph g, String label, VoidCallback onTap) =>
        Semantics(
          label: label,
          child: Tap(
            key: key,
            onTap: onTap,
            focus: look.focus,
            radius: t.radius,
            builder: (_, down) => SizedBox.square(
              dimension: kMinTap,
              child: Center(
                child: look.glyph(
                  g,
                  size: 22,
                  color: down ? look.muted : look.ink,
                ),
              ),
            ),
          ),
        );
    final lines = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        look.text(context.hm(now), t.label, weight: FontWeight.w600),
        if (states.isNotEmpty)
          look.text(context.joinList(states), t.label, color: look.muted),
        if (b != null)
          look.text(
            l.axiomUntil(
              ctx.items[b.axiomId]?.latest.name ?? '',
              context.hm(b.until),
            ),
            t.label,
          ),
        if (pause != null) look.text(pause, t.label, color: look.muted),
      ],
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: b == null
              ? lines
              // The hold takes the whole status text, never under kMinTap:
              // the marks beside it keep the row that high already.
              : Semantics(
                  onLongPressHint: l.holdForChanges,
                  child: GestureDetector(
                    onLongPress: onBannerHold,
                    behavior: HitTestBehavior.opaque,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: kMinTap),
                      child: lines,
                    ),
                  ),
                ),
        ),
        mark(addKey, Glyph.plus, l.add, onAdd),
        mark(menuKey, Glyph.menu, l.menu, onMenu),
      ],
    );
  }
}
