import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../../app/l10n_ext.dart';
import '../../../design/look.dart';
import '../../../design/tokens.dart';

const primaryKey = ValueKey('primary');
const cardKey = ValueKey('card');

/// The sky inside the prayer opening.
const skyKey = ValueKey('sky');

/// A critical dose written beneath an open prayer.
const beneathKey = ValueKey('beneath');

/// What a card shows and can do: one occurrence from the engine (the
/// prototype's `CardIn`, without globals). Words come from `context.l10n`,
/// paths and seasons from `contentProvider`.
class CardInput {
  const CardInput({
    required this.card,
    required this.ctx,
    required this.now,
    required this.log,
    required this.claim,
  });
  final NowCard card;
  final DayContext ctx;
  final tz.TZDateTime now;

  /// Logs [kind] against this card's occurrence (and any merged with it),
  /// unguarded: answers go through [act].
  final Future<void> Function(
    EventKind kind, {
    double? amount,
    Map<String, Object?> payload,
  })
  log;

  /// Takes this card's one action; false if one is already under way (a
  /// Skip tapped while the card flies off must not log a second kind).
  final bool Function() claim;

  void act(EventKind kind) {
    if (claim()) log(kind);
  }

  /// Prayers kept as anchors only are acknowledged, not logged as prayed.
  EventKind get doneKind =>
      card.acknowledgeOnly ? EventKind.acknowledged : EventKind.done;

  Item get item => ctx.items[card.ref.id]!.at(ctx.mizanDay)!;
  Timing get timing => item.timings[card.index];
  tz.TZDateTime get dayEnd => ctx.clock.prayerDay(ctx.mizanDay).nextFajr;

  /// When it is due by its own timing: a fixed one's own time, not the
  /// reminder lead it shows from.
  tz.TZDateTime? get due => card.dueAt ?? card.start;

  /// "After Asr, until 17:06": the item's own timing, then its real
  /// deadline when that falls before the day ends.
  String? timingPhrase(BuildContext context) {
    final l = context.l10n;
    String named(AnchorRef a) => switch (a) {
      PrayerStartAnchor(:final prayer) => context.prayerName(prayer),
      AxiomEndAnchor(axiomId: final id) ||
      ItemDoneAnchor(itemId: final id) => ctx.items[id]?.latest.name ?? '',
      _ => '',
    };
    String clock(ClockRef c) =>
        context.hm(DateTime(2000, 1, 1, c.hour, c.minute));
    final when = switch (timing) {
      AfterEventTiming(:final anchor) => l.afterAnchor(named(anchor)),
      WindowTiming(start: final ClockRef a, end: final ClockRef b) =>
        l.timeSpan(clock(a), clock(b)),
      FixedTiming(at: final ClockRef a) => clock(a),
      _ => null,
    };
    final end = card.deadline;
    if (end == null || !end.isBefore(dayEnd)) return when;
    final until = l.untilTime(context.hm(end));
    return when == null ? until : context.joinList([when, until]);
  }

  /// A task's own appointment, never its deadline (which adds grace, Q11).
  String? appointment(BuildContext context) {
    if (timing case FixedTiming(at: final ClockRef a, :final duration)) {
      final at = context.hm(DateTime(2000, 1, 1, a.hour, a.minute));
      return duration == null
          ? at
          : context.l10n.forMinutes(
              duration.inMinutes,
              at,
              context.n(duration.inMinutes),
            );
    }
    return timingPhrase(context);
  }
}

/// What [c] is called, on its card and in the Then line.
String cardTitle(
  BuildContext context,
  NowCard c,
  DayContext ctx,
  SeasonPack seasons,
) => switch (c.ref.type) {
  RefType.prayer => context.prayerName(
    PrayerId.values.byName(c.ref.id),
    jumuah: c.isJumuah,
  ),
  RefType.season => switch (seasons.cards.where((d) => d.id == c.ref.id)) {
    final defs when defs.isNotEmpty => context.pick(defs.first.title),
    _ => context.l10n.freshStart, // the engine's own card
  },
  _ => ctx.items[c.ref.id]!.latest.name,
};

/// Where every item but prayer is written: its body and right under it the
/// actions. No frame: the wall is the page, and the wall scrolls when the
/// words outgrow it (REVIEW 13).
class CardShell extends StatelessWidget {
  const CardShell({super.key, required this.body, required this.footer});
  final Widget body, footer;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Flexible(child: body),
      Look.of(context).gap(5),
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
  final CardInput input;
  final Widget body;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), l = context.l10n;
    final CardInput(:act, :doneKind) = input;
    return Swipe(
      claim: input.claim,
      onDone: () => input.log(doneKind),
      builder: (context, lift) => lift(
        key: cardKey,
        CardShell(
          body: body,
          footer: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              narrow(look.slab(l.done, () => act(doneKind), key: primaryKey)),
              look.gap(1),
              Wrap(
                spacing: look.t.space(5),
                children: [
                  look.link(l.skipToday, () => act(EventKind.skipped)),
                  look.link(l.snooze, () => act(EventKind.snoozed)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Makes [part] one of the swipe's lifting parts.
typedef Lift = Widget Function(Widget part, {Key? key});

/// Swipe up = done: the item lifts with the finger and flies off; a short
/// drag settles back; a downward drag resists. With [fly] off (a prayer: an
/// opening cannot leave its wall) it settles back and [onDone] plays the
/// prayer's own moment.
///
/// [builder] wraps each part that lifts in `lift`: those parts take the
/// drag and move together, and anything left unwrapped (the dose beneath a
/// prayer) neither starts a swipe nor moves with one.
///
/// The swipe is an extra (REVIEW 22): only on a wall that cannot scroll
/// (R11). Wherever the wall scrolls, a drag scrolls and never logs, and
/// the visible Prayed or Done slab is the action. Asked at each touch, so
/// never stale.
class Swipe extends StatefulWidget {
  const Swipe({
    super.key,
    required this.claim,
    required this.onDone,
    required this.builder,
    this.fly = true,
  });

  /// Called as the item commits; false keeps it (another action won).
  final bool Function() claim;
  final VoidCallback onDone;
  final Widget Function(BuildContext context, Lift lift) builder;
  final bool fly;

  @override
  State<Swipe> createState() => _SwipeState();
}

class _SwipeState extends State<Swipe> with SingleTickerProviderStateMixin {
  late final _dy = AnimationController.unbounded(vsync: this);
  var _raw = 0.0, _flying = false;

  @override
  void dispose() {
    _dy.dispose();
    super.dispose();
  }

  double get _h => context.size?.height ?? 1;

  /// The wall it sits on (if any) cannot scroll.
  bool _still() {
    final view = context.findAncestorStateOfType<ScrollableState>()?.position;
    return view == null ||
        !view.hasContentDimensions ||
        (view.minScrollExtent >= 0 && view.maxScrollExtent <= 0);
  }

  void _end(DragEndDetails d) {
    final t = context.tokens;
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
    child: RawGestureDetector(
      key: key,
      behavior: HitTestBehavior.opaque,
      gestures: {
        _Lifting: GestureRecognizerFactoryWithHandlers<_Lifting>(
          () => _Lifting(_still),
          (r) => r
            ..onStart = (_) {
              _dy.stop();
              _raw = _dy.value;
            }
            ..onUpdate = (d) {
              _raw += d.delta.dy;
              // A prayer gives a little and no more: the wall holds it.
              final up = widget.fly ? _raw : _raw / 3;
              _dy.value = _raw < 0 ? up : _raw / 4;
            }
            ..onEnd = _end,
        ),
      },
      child: AnimatedBuilder(
        animation: _dy,
        child: part,
        builder: (context, child) =>
            Transform.translate(offset: Offset(0, _dy.value), child: child),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => widget.builder(context, _lift);
}

/// A vertical drag that takes a touch only while [allowed] says so.
class _Lifting extends VerticalDragGestureRecognizer {
  _Lifting(this.allowed);
  final bool Function() allowed;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      allowed() && super.isPointerAllowed(event);
}
