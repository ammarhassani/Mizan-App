import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../design/clay/slab.dart';
import '../../design/look.dart';
import '../../design/tokens.dart';
import '../state/state_screen.dart' show activeState;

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
    // Sick or Travelling, one quiet line; Excused never (red line 10).
    final travel = activeState(ps, StateType.travelling, now);
    final states = [
      if (activeState(ps, StateType.sick, now) != null) l.stateSick,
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
              dimension: 44,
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              look.text(context.hm(now), t.label, weight: FontWeight.w600),
              if (states.isNotEmpty)
                look.text(context.joinList(states), t.label, color: look.muted),
              if (b != null)
                Semantics(
                  onLongPressHint: l.holdForChanges,
                  child: GestureDetector(
                    onLongPress: onBannerHold,
                    behavior: HitTestBehavior.opaque,
                    child: look.text(
                      l.axiomUntil(
                        ctx.items[b.axiomId]?.latest.name ?? '',
                        context.hm(b.until),
                      ),
                      t.label,
                    ),
                  ),
                ),
              if (b?.pausedFor case final p?)
                look.text(
                  excused && b!.breakUntil != null
                      ? l.onBreakUntil(context.hm(b.breakUntil!))
                      : l.pausedFor(context.prayerName(p)),
                  t.label,
                  color: look.muted,
                ),
            ],
          ),
        ),
        mark(addKey, Glyph.plus, l.add, onAdd),
        mark(menuKey, Glyph.menu, l.menu, onMenu),
      ],
    );
  }
}
