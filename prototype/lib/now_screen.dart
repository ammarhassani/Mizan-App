import 'dart:math' as math;

import 'package:flutter/material.dart' show Theme;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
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
import 'clay/edges.dart';
import 'clay/slab.dart';
import 'day_view.dart';
import 'scrubber.dart';
import 'sky.dart';
import 'strings.dart';
import 'tokens.dart';

export 'cards/card_shell.dart' show beneathKey, skyKey;

const topBarKey = ValueKey('topBar');
const nextKey = ValueKey('nextLine');
const listLineKey = ValueKey('listLine');
const knobsKey = ValueKey('knobs');
const headKey = ValueKey('head');

/// The wall itself: the screen's background.
const wallKey = ValueKey('wall');

/// The home (spec §6.2): one thing at a time written on the wall, by the
/// priority ladder, then Today's list, then the end, with nothing behind
/// it. Under the Sadu band: one fact about what comes next, what is left on
/// Today's list, and the whole day.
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

  /// Sits at the foot of the wall (the scrubber).
  final Widget? bottom;

  /// Opens the design knobs (long-press the status, or the corner mark).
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
  /// fact; everything else: a carved tick (spec §6.10). A ticked list row
  /// is its own tick, and a prayer's moment is its opening closing.
  Widget? _momentFor(Look look, ItemRef ref, LogEvent ev, bool inList) {
    if (ref.type == RefType.prayer) return null;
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
    if (!worship && fact == null) {
      return Semantics(
        liveRegion: true,
        label: s.logged,
        child: look.glyph(Glyph.tick, size: 32),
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
              look.t.display,
              weight: FontWeight.w600,
              align: TextAlign.center,
              display: true,
            ),
          // Ink, not inkSoft: the plaque is shaded.
          if (fact != null)
            look.text(fact, look.t.secondary, align: TextAlign.center),
        ],
      ),
    );
  }

  void _seeDay() {
    final t = widget.tokens;
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        transitionDuration: t.motion(context, t.standard),
        reverseTransitionDuration: t.motion(context, t.quick),
        pageBuilder: (_, _, _) => DayView(
          state: widget.state,
          tokens: t,
          lang: widget.lang,
          arabicDigits: widget.arabicDigits,
          bottom: widget.bottom,
        ),
        transitionsBuilder: (_, a, _, child) =>
            FadeTransition(opacity: a, child: child),
      ),
    );
  }

  CardIn _in(NowCard c, DayContext ctx, Look look) => CardIn(
    c,
    ctx,
    look,
    (kind) => _log(look, c.ref, c.occurrenceKey, kind),
    () => _claimed.add(c.occurrenceKey),
    now: widget.state.now,
  );

  Widget _card(NowCard c, DayContext ctx, Look look, List<NowCard> beneath) {
    final input = _in(c, ctx, look);
    return switch (c.level) {
      Ladder.prayer => PrayerCard(
        input,
        beneath: [for (final d in beneath) _in(d, ctx, look)],
      ),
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

      // A critical dose due now never waits behind an open prayer: every
      // one due after the leading prayers is written beneath the opening.
      // The prayer stays first and largest.
      final beneath = q.cards.firstOrNull?.level != Ladder.prayer
          ? const <NowCard>[]
          : q.cards
                .skipWhile((c) => c.level == Ladder.prayer)
                .takeWhile(
                  (c) =>
                      c.level == Ladder.criticalIntake &&
                      !ownStart(c, ctx)!.isAfter(st.now),
                )
                .toList();
      (Object, Widget Function()) timed(NowCard c) => (
        c.occurrenceKey,
        () => _card(c, ctx, look, c == q.cards.first ? beneath : const []),
      );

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
        // Only while something on it is open: never a filler.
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
        ('end', () => EndCard(look: look, queue: q)),
      ];
      final (top, build) = deck.first;
      // A prayer's doses beneath are already on the wall: skip them here.
      final next = q.cards
          .where((c) => c.occurrenceKey != top && !beneath.contains(c))
          .firstOrNull;
      final at = next == null ? null : ownStart(next, ctx);
      final then = next == null
          // ponytail: no Excused on the prototype's Now, so always named.
          ? s.thenLine(s.prayer(q.nextPrayer!), q.nextPrayerAt)
          : s.thenLine(
              cardTitle(next, ctx, s),
              at != null && at.isAfter(st.now) ? at : null,
            );
      final open = list.openCount, end = top == 'end';
      final reduce = MediaQuery.disableAnimationsOf(context);
      final rtl = s.ar;

      return Directionality(
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: DefaultTextStyle(
          style: look.style(t.body, ''),
          child: ColoredBox(
            key: wallKey,
            color: look.wall,
            child: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: t.space(5),
                      vertical: t.space(3),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: GestureDetector(
                                key: topBarKey,
                                behavior: HitTestBehavior.opaque,
                                onLongPress: widget.onKnobs,
                                child: _Status(
                                  look: look,
                                  now: st.now,
                                  banner: q.banner,
                                  ctx: ctx,
                                ),
                              ),
                            ),
                            if (widget.onKnobs case final knobs?)
                              Tap(
                                key: knobsKey,
                                onTap: knobs,
                                focus: look.focus,
                                builder: (_, down) => Semantics(
                                  label: s.knobsTitle,
                                  child: SizedBox.square(
                                    dimension: 44,
                                    child: Center(
                                      child: look.glyph(
                                        Glyph.knobs,
                                        size: 22,
                                        color: down ? look.ink : look.muted,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        look.gap(4),
                        Expanded(
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: AnimatedSwitcher(
                                  key: headKey,
                                  // Reduce motion: a plain crossfade.
                                  duration: reduce ? t.quick : t.standard,
                                  layoutBuilder: (current, previous) => Stack(
                                    fit: StackFit.expand,
                                    children: [...previous, ?current],
                                  ),
                                  transitionBuilder: (child, a) => reduce
                                      ? FadeTransition(opacity: a, child: child)
                                      : _WriteIn(a, rtl: rtl, child: child),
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
                        look.gap(4),
                        SaduBand(look.muted),
                        look.gap(2),
                        KeyedSubtree(
                          key: nextKey,
                          child: look.text(
                            then,
                            t.secondary,
                            color: look.muted,
                            maxLines: 1,
                          ),
                        ),
                        if (open > 0 && top != 'list')
                          end
                              // Only once nothing timed is ahead can the list
                              // come up: then the line opens it.
                              ? look.link(
                                  s.listLeft(open),
                                  () => setState(() {
                                    _listAside = false;
                                    _listOpen = true;
                                  }),
                                  key: primaryKey,
                                )
                              : KeyedSubtree(
                                  key: listLineKey,
                                  child: look.text(
                                    s.listLeft(open),
                                    t.secondary,
                                    color: look.muted,
                                    maxLines: 1,
                                  ),
                                ),
                        look.link(
                          s.seeWholeDay,
                          _seeDay,
                          key: end && open == 0 ? primaryKey : null,
                        ),
                        if (widget.bottom case final bottom?) ...[
                          look.gap(2),
                          bottom,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// The next item is written onto the wall in reading direction; the one
/// before it fades first, so the two never overlap for long.
class _WriteIn extends StatelessWidget {
  const _WriteIn(this.a, {required this.rtl, required this.child});
  final Animation<double> a;
  final bool rtl;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: a,
    child: child,
    builder: (context, child) {
      // One shape of tree whatever the phase: a child that changed parents
      // would lose its state (a closing prayer would open again).
      final out = a.status == AnimationStatus.reverse;
      final f = out
          ? 1.0
          : Curves.easeOutCubic.transform(((a.value - .3) / .7).clamp(0, 1));
      return Opacity(
        opacity: out ? ((a.value - .6) / .4).clamp(0.0, 1.0) : 1,
        child: ClipRect(clipper: _Reveal(f, rtl), child: child),
      );
    },
  );
}

class _Reveal extends CustomClipper<Rect> {
  _Reveal(this.f, this.rtl);
  final double f;
  final bool rtl;

  @override
  Rect getClip(Size size) => rtl
      ? Rect.fromLTRB(size.width * (1 - f), 0, size.width, size.height)
      : Rect.fromLTRB(0, 0, size.width * f, size.height);
  @override
  bool shouldReclip(_Reveal old) => old.f != f || old.rtl != rtl;
}

/// The time, and the commitment running now in its own name: "Work until
/// 16:00", and under it, on a line of its own, "Paused for Dhuhr".
class _Status extends StatelessWidget {
  const _Status({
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
    final s = look.s, t = look.t;
    final b = banner;
    final name = b == null
        ? ''
        : s.item(b.axiomId, ctx.items[b.axiomId]?.latest.name ?? b.axiomId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        look.text(s.hm(now), t.label, weight: FontWeight.w600),
        if (b != null) look.text(s.atAxiom(name, b.until), t.label),
        if (b?.pausedFor case final p?)
          look.text(s.pausedFor(p), t.label, color: look.muted),
      ],
    );
  }
}

/// The completion moment: in, hold, out within [MizanTokens.reward], on a
/// small recessed plaque; it never takes a touch, so the next item is
/// usable at once. Reduce motion drops the fades, not the words.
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
            alignment: const AlignmentDirectional(0, -.35),
            child: Opacity(
              opacity: o.clamp(0.0, 1.0),
              child: IntrinsicWidth(
                child: Recess(
                  look.shade,
                  padding: EdgeInsetsDirectional.symmetric(
                    horizontal: t.space(6),
                    vertical: t.space(4),
                  ),
                  child: Center(child: child),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
