import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mizan_engine/mizan_engine.dart' hide SeasonCard;

import 'cards/card_shell.dart';
import 'cards/critical_card.dart';
import 'cards/end_card.dart';
import 'cards/habit_card.dart';
import 'cards/intake_card.dart';
import 'cards/prayer_card.dart';
import 'cards/season_card.dart';
import 'cards/task_card.dart';
import 'cards/todays_list_card.dart';
import 'cards/welcome_card.dart';
import 'day_view.dart';
import 'scrubber.dart';
import 'sky.dart';
import 'strings.dart';
import 'tokens.dart';

const topBarKey = ValueKey('topBar');
const skyKey = ValueKey('sky');
const nextKey = ValueKey('nextLine');

/// The home (spec §6.2): one card at a time over the sky, by the priority
/// ladder, then Today's list, then the end card with nothing behind it.
class NowScreen extends StatefulWidget {
  const NowScreen({
    super.key,
    required this.state,
    required this.tokens,
    this.lang = Lang.en,
    this.arabicDigits,
    this.bottom,
    this.onKnobs,
  });
  final ScrubberState state;
  final MizanTokens tokens;
  final Lang lang;

  /// Null follows the language.
  final bool? arabicDigits;

  /// Sits under the cards on its own surface (the scrubber).
  final Widget? bottom;

  /// Opens the design knobs (long-press the banner, or the corner button).
  final VoidCallback? onKnobs;

  @override
  State<NowScreen> createState() => _NowScreenState();
}

const _completions = {
  EventKind.done,
  EventKind.acknowledged,
  EventKind.taken,
  EventKind.amountAdded,
};

class _NowScreenState extends State<NowScreen>
    with SingleTickerProviderStateMixin {
  // The reward moment's whole life, hold included: at most one second.
  // Preserve: under the OS reduce-motion setting Flutter would otherwise
  // run it at 5% (45 ms) and the words would never be seen.
  late final _moment = AnimationController(
    vsync: this,
    duration: widget.tokens.reward,
    animationBehavior: AnimationBehavior.preserve,
  );
  Widget? _momentChild;

  /// Welcome back is owed from the first open after a gap until "Let's
  /// begin", even once a prayer ahead of it is logged.
  var _welcomeOwed = false, _welcomed = false;
  var _listAside = false, _listOpen = false;

  /// Occurrences whose one action is under way or done (see [CardIn.claim]).
  final _claimed = <String>{};

  @override
  void dispose() {
    _moment.dispose();
    super.dispose();
  }

  void _log(
    Look look,
    ItemRef ref,
    String key,
    EventKind kind, {
    double? amount,
    bool inList = false,
  }) {
    final st = widget.state;
    st.log(ref, kind, occurrenceKey: key, amount: amount);
    if (!_completions.contains(kind)) return;
    HapticFeedback.mediumImpact();
    if (kind == EventKind.amountAdded) return;
    final moment = _momentFor(look, ref, st.events.last, inList);
    if (moment == null) return;
    setState(() => _momentChild = moment);
    _moment
      ..duration = widget.tokens.reward
      ..forward(from: 0);
  }

  /// Worship: a quiet Alhamdulillah and one true fact; life habits: the
  /// fact; everything else: a plain check (spec §6.10). A ticked list row
  /// is its own check.
  Widget? _momentFor(Look look, ItemRef ref, LogEvent ev, bool inList) {
    final ctx = widget.state.context, s = look.s;
    final item = ref.type == RefType.item
        ? ctx.items[ref.id]!.at(ctx.mizanDay)
        : null;
    final habit = item?.kind == ItemKind.habit;
    final worship =
        ref.type == RefType.season ||
        item?.habitClass == HabitClass.worshipVoluntary;
    final fact = habit ? factFor(ev, ctx, s) : null;
    if (inList && !habit) return null;
    final accent = look.accent(habit || worship ? MizanKind.habit : _kind(ref));
    if (!worship && fact == null) {
      return Semantics(
        liveRegion: true,
        label: s.logged,
        child: Icon(Icons.check_rounded, color: accent, size: 32),
      );
    }
    return Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (worship)
            look.text(
              s.alhamdulillah,
              look.t.title,
              weight: FontWeight.w600,
              color: accent,
              align: TextAlign.center,
            ),
          if (fact != null)
            look.text(
              fact,
              look.t.label,
              color: look.muted,
              align: TextAlign.center,
            ),
        ],
      ),
    );
  }

  MizanKind _kind(ItemRef ref) {
    if (ref.type == RefType.prayer) return MizanKind.prayer;
    final ctx = widget.state.context;
    return switch (ctx.items[ref.id]?.latest.kind) {
      ItemKind.task => MizanKind.task,
      ItemKind.habit => MizanKind.habit,
      _ => MizanKind.intake,
    };
  }

  void _seeDay() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DayView(
        state: widget.state,
        tokens: widget.tokens,
        lang: widget.lang,
        arabicDigits: widget.arabicDigits,
        bottom: widget.bottom,
      ),
    ),
  );

  Widget _card(NowCard c, DayContext ctx, Look look) {
    final input = CardIn(
      c,
      ctx,
      look,
      (kind) => _log(look, c.ref, c.occurrenceKey, kind),
      _seeDay,
      () => _claimed.add(c.occurrenceKey),
      now: widget.state.now,
    );
    return switch (c.level) {
      Ladder.prayer => PrayerCard(input),
      Ladder.criticalIntake => CriticalCard(input),
      Ladder.timedTask => TaskCard(input),
      Ladder.timedHabit => HabitCard(input),
      Ladder.timedIntake => IntakeCard(input),
      Ladder.season => SeasonCard(input),
    };
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.state,
    builder: (context, _) {
      final st = widget.state, t = widget.tokens;
      final q = st.queue, ctx = st.context;
      final brightness = Theme.of(context).brightness;
      final sky = skyAt(
        st.now,
        ctx.clock.prayerDay(ctx.mizanDay),
        brightness: brightness,
        intensity: t.skyIntensity,
        tokens: t,
      );
      final s = S(widget.lang, arabicDigits: widget.arabicDigits);
      final look = Look(t, sky, s, brightness);
      // Set aside only until something timed comes due again.
      if (q.cards.isNotEmpty) _listAside = false;
      // A card that left the queue frees its claim (a snooze comes back).
      _claimed.retainWhere((k) => q.cards.any((c) => c.occurrenceKey == k));
      final list = q.todaysList;
      _welcomeOwed |= q.welcomeBack;
      (Object, Widget Function()) timed(NowCard c) =>
          (c.occurrenceKey, () => _card(c, ctx, look));

      final deck = <(Object, Widget Function())>[
        // Nothing ranks above prayer: the welcome waits behind an open one.
        for (final c in q.cards)
          if (c.level == Ladder.prayer) timed(c),
        if (_welcomeOwed && !_welcomed)
          (
            'welcome',
            () => WelcomeCard(
              look: look,
              onBegin: () => setState(() => _welcomed = true),
            ),
          ),
        for (final c in q.cards)
          if (c.level != Ladder.prayer) timed(c),
        // Only while something on it is open: never a filler card.
        if (list.openCount > 0 && !_listAside)
          (
            'list',
            () => TodaysListCard(
              look: look,
              ctx: ctx,
              list: list,
              open: _listOpen,
              onToggle: () => setState(() => _listOpen = !_listOpen),
              onLater: () => setState(() {
                _listAside = true;
                _listOpen = false;
              }),
              onLog: (e, kind, {amount}) => _log(
                look,
                e.ref,
                e.occurrenceKey,
                kind,
                amount: amount,
                inList: true,
              ),
            ),
          ),
        (
          'end',
          () => EndCard(
            look: look,
            queue: q,
            onOpenList: () => setState(() {
              _listAside = false;
              _listOpen = true;
            }),
            onSeeDay: _seeDay,
          ),
        ),
      ];
      final (top, build) = deck.first;
      final next = q.cards.where((c) => c.occurrenceKey != top).firstOrNull;
      // The cards waiting below show as edges, at most two; the end card
      // has none.
      final peeks = math.min(deck.length - 1, 2);
      final edge = t.space(2);

      return Directionality(
        textDirection: s.ar ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          body: AnimatedContainer(
            key: skyKey,
            duration: t.motion(context, t.slow),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: AlignmentDirectional.topCenter,
                end: AlignmentDirectional.bottomCenter,
                colors: [sky.top, sky.bottom],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: t.space(4),
                  vertical: t.space(3),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            key: topBarKey,
                            onLongPress: widget.onKnobs,
                            child: _TopBar(
                              look: look,
                              now: st.now,
                              banner: q.banner,
                              ctx: ctx,
                            ),
                          ),
                        ),
                        if (widget.onKnobs != null)
                          IconButton(
                            tooltip: s.knobsTitle,
                            onPressed: widget.onKnobs,
                            color: look.muted,
                            iconSize: 20,
                            icon: const Icon(Icons.tune),
                          ),
                      ],
                    ),
                    look.gap(3),
                    Expanded(
                      child: Stack(
                        children: [
                          for (var k = peeks; k >= 1; k--)
                            PositionedDirectional(
                              start: t.space(3) * k,
                              end: t.space(3) * k,
                              top: t.space(6),
                              bottom: edge * (peeks - k),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: sky.surface.withValues(
                                    alpha: 1 - .3 * k,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    t.cardRadius,
                                  ),
                                ),
                              ),
                            ),
                          Positioned.fill(
                            bottom: edge * peeks,
                            child: AnimatedSwitcher(
                              duration: t.motion(context, t.standard),
                              switchInCurve: Curves.easeOutCubic,
                              layoutBuilder: (current, previous) => Stack(
                                fit: StackFit.expand,
                                children: [...previous, ?current],
                              ),
                              transitionBuilder: (child, a) => FadeTransition(
                                opacity: a,
                                child: ScaleTransition(
                                  scale: Tween(begin: .96, end: 1.0).animate(a),
                                  alignment: Alignment.bottomCenter,
                                  child: child,
                                ),
                              ),
                              child: KeyedSubtree(
                                key: ValueKey(top),
                                child: build(),
                              ),
                            ),
                          ),
                          _Moment(
                            controller: _moment,
                            look: look,
                            child: _momentChild,
                          ),
                        ],
                      ),
                    ),
                    look.gap(2),
                    _NextLine(
                      look: look,
                      card: next,
                      ctx: ctx,
                      now: st.now,
                      queue: q,
                      showList: top != 'list',
                    ),
                    if (widget.bottom case final bottom?) ...[
                      look.gap(3),
                      Material(
                        color: sky.surface,
                        borderRadius: BorderRadius.circular(t.radiusLarge),
                        clipBehavior: Clip.antiAlias,
                        child: bottom,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// The time, and the axiom running now: "At work until 16:00".
class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.look,
    required this.now,
    required this.banner,
    required this.ctx,
  });
  final Look look;
  final DateTime now;
  final AxiomBanner? banner;
  final DayContext ctx;

  @override
  Widget build(BuildContext context) {
    final s = look.s;
    final b = banner;
    final name = b == null
        ? ''
        : s.item(b.axiomId, ctx.items[b.axiomId]?.latest.name ?? b.axiomId);
    final text = switch (b) {
      null => null,
      AxiomBanner(pausedFor: final p?) => s.axiomPaused(name, p),
      AxiomBanner(:final until) => s.atAxiom(name, until),
    };
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Material(
        color: look.sky.surface,
        shape: const StadiumBorder(),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: look.t.space(4),
            vertical: look.t.space(2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              look.text(s.hm(now), look.t.label, weight: FontWeight.w600),
              if (text != null) ...[
                look.gap(3),
                Mark(
                  MizanKind.axiom.shape,
                  look.accent(MizanKind.axiom),
                  size: 14,
                ),
                look.gap(2),
                Flexible(
                  child: look.text(text, look.t.label, color: look.muted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// What comes after this card (spec §6.2), on its own chip under it: the
/// next card and its time if still ahead, else the next prayer; then how
/// much of Today's list is left.
class _NextLine extends StatelessWidget {
  const _NextLine({
    required this.look,
    required this.card,
    required this.ctx,
    required this.now,
    required this.queue,
    required this.showList,
  });
  final Look look;
  final NowCard? card;
  final DayContext ctx;
  final DateTime now;
  final NowQueue queue;
  final bool showList;

  static const _kinds = {
    Ladder.prayer: MizanKind.prayer,
    Ladder.criticalIntake: MizanKind.intake,
    Ladder.timedTask: MizanKind.task,
    Ladder.timedHabit: MizanKind.habit,
    Ladder.timedIntake: MizanKind.intake,
    Ladder.season: MizanKind.habit,
  };

  @override
  Widget build(BuildContext context) {
    final s = look.s, c = card;
    final at = c == null ? null : ownStart(c, ctx);
    final next = c == null
        ? s.next(s.prayer(queue.nextPrayer), queue.nextPrayerAt)
        : s.next(
            cardTitle(c, ctx, s),
            at != null && at.isAfter(now) ? at : null,
          );
    final kind = c == null ? MizanKind.prayer : _kinds[c.level]!;
    final line = s.nextLine(next, showList ? queue.todaysList.openCount : 0);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Material(
        key: nextKey,
        color: look.sky.surface,
        shape: const StadiumBorder(),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: look.t.space(4),
            vertical: look.t.space(2),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // A season card is a crescent, as on the card itself.
              Mark(
                c?.level == Ladder.season ? null : kind.shape,
                look.accent(kind),
                size: 14,
              ),
              look.gap(2),
              Flexible(
                child: Text(
                  line,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: look.style(look.t.label, line, color: look.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The completion moment: in, hold, out within [MizanTokens.reward]; it
/// never takes a touch, so the next card is usable at once. Reduce motion
/// drops the fades, not the words.
class _Moment extends StatelessWidget {
  const _Moment({required this.controller, required this.look, this.child});
  final AnimationController controller;
  final Look look;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final t = look.t;
    final fade =
        t.motion(context, t.quick).inMicroseconds / t.reward.inMicroseconds;
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final v = controller.value;
        if (child == null || !controller.isAnimating) {
          return const SizedBox.shrink();
        }
        final o = fade == 0 ? 1.0 : math.min(v / fade, (1 - v) / fade);
        return IgnorePointer(
          child: Align(
            alignment: const Alignment(0, -.35),
            child: Opacity(
              opacity: o.clamp(0.0, 1.0),
              child: Material(
                color: look.sky.surface,
                elevation: 3,
                borderRadius: BorderRadius.circular(t.radiusLarge),
                child: Padding(
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: t.space(5),
                    vertical: t.space(4),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
