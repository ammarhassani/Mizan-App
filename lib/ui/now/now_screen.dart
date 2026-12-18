import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart' hide SeasonCard;

import '../../app/day_context_loader.dart';
import '../../app/l10n_ext.dart';
import '../../app/now_controller.dart';
import '../../app/providers.dart';
import '../../app/ui_providers.dart';
import '../../design/clay/edges.dart';
import '../../design/look.dart';
import '../../design/route.dart';
import '../../design/tokens.dart';
import '../day/day_screen.dart';
import '../editor/item_editor.dart';
import '../settings/data_screen.dart' show filePortsProvider;
import '../wall.dart';
import '../menu_screen.dart';
import 'cards/card_input.dart';
import '../axioms/axiom_list.dart';
import 'cards/critical_card.dart';
import 'cards/end_cards.dart';
import 'cards/item_cards.dart';
import 'cards/prayer_card.dart';
import 'cards/season_card.dart';
import 'reward_moment.dart';
import 'status_line.dart';
import 'todays_list.dart';

export 'cards/card_input.dart' show beneathKey, cardKey, primaryKey, skyKey;
export 'reward_moment.dart' show momentKey;
export 'status_line.dart' show addKey, menuKey;
export 'todays_list.dart' show addTaskKey;

const nextKey = ValueKey('nextLine');
const momentumKey = ValueKey('momentum');
const listLineKey = ValueKey('listLine');
const headKey = ValueKey('head');

/// The last habit fact, a quiet line above the card (REVIEW 8).
const factKey = ValueKey('fact');

/// The wall below the status line, which scrolls as one.
const wallKey = ValueKey('wall');

const _prayed = {EventKind.done, EventKind.madeUp, EventKind.acknowledged};

/// The home (spec §6.2): one thing at a time written on the wall, by the
/// priority ladder, then the end, with nothing behind it. Under the Sadu
/// band: one fact about what comes next, how many more before the next
/// prayer, what is left on Today's list, and the whole day. Each action
/// has its haptic, and a completion its moment (§6.10), none in Calm mode.
class NowScreen extends ConsumerStatefulWidget {
  const NowScreen({super.key});

  @override
  ConsumerState<NowScreen> createState() => _NowScreenState();
}

/// One thing on the wall: a card, with the cards merged into it ([others]:
/// the habit for a season fast, monthly_recap with new_moon), the Today's
/// list entries logged with it ([list]: an anytime fast habit), or, with
/// [after], every habit after that prayer as rows.
class _Entry {
  _Entry(this.lead, {this.others = const [], this.list = const [], this.after});
  final NowCard lead;
  final List<NowCard> others;
  final List<TodayEntry> list;
  final PrayerId? after;
}

class _NowScreenState extends ConsumerState<NowScreen>
    with SingleTickerProviderStateMixin {
  /// The moment's whole life, hold included: at most one second. Under
  /// reduce motion it never runs: it stands still and [_hold] takes it
  /// away. Preserve only matters should the platform's flag and MediaQuery
  /// ever disagree: a run then keeps its full time, never 5% of it.
  late final AnimationController _moment;
  Moment? _shown;

  /// Under reduce motion the moment stands still, half way, and this takes
  /// it away: its words for the same time, and no frames.
  Timer? _hold;

  /// The last habit fact, shown above the card until the next action; in
  /// the language it was written in ([_factIn]).
  String? _fact;
  Locale? _factIn;

  /// Today's list set aside ("Not now") until the next card; opened.
  var _listAside = false, _listOpen = false;

  /// The wellbeing question answered from here: one answer.
  var _answered = false;

  /// Welcome back is owed from the first open after a gap until "Let's
  /// begin", even once a prayer ahead of it is logged.
  var _welcomeOwed = false, _welcomed = false;

  /// Cards whose one action is under way or done (see [CardInput.claim]).
  final _claimed = <String>{};

  /// Rows of an "After Dhuhr" card ticked on their own.
  final _ticked = <String>{};

  /// The wall below the status line, and the head card it was last shown
  /// with: a new head card starts the wall at the top.
  final _wallScroll = ScrollController();
  Object? _head;

  /// Make-ups and combined prayers already logged from here.
  // ponytail: never pruned; a few keys a day, gone with the screen.
  final _offered = <String>{};

  /// One action: [kind] logged for every target, then its haptic, and for
  /// a completion its moment and fact line (Calm mode: neither). The fact
  /// line before it goes: this is the next action.
  Future<void> _log(
    List<(ItemRef, String?)> targets,
    EventKind kind, {
    double? amount,
    Map<String, Object?> payload = const {},
    bool inList = false,
  }) async {
    if (_fact != null) setState(() => _fact = null);
    final actions = await ref.read(logActionsProvider.future);
    final batch = [
      for (final (r, k) in targets)
        await actions.log(
          kind,
          ref: r,
          occurrenceKey: k,
          amount: amount,
          payload: payload,
        ),
    ];
    if (!mounted || batch.isEmpty) return;
    if (ref.read(hapticsProvider).value ?? true) haptic(kind);
    final v = ref.read(nowViewProvider).value;
    final content = ref.read(contentProvider).value;
    final calm = ref.read(notificationPrefsProvider).value?.calmMode ?? false;
    if (v == null || content == null || calm) return;
    final m = momentFor(
      context,
      batch,
      now: v.now,
      ctx: v.ctx,
      content: content,
      enrolled: ref.read(enrollmentsProvider).value ?? const {},
      inList: inList,
    );
    if (m == null) return;
    setState(() {
      _shown = m;
      _fact = m.fact;
      _factIn = Localizations.localeOf(context);
    });
    _moment.duration = context.tokens.reward;
    _hold?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      _moment.value = .5;
      _hold = Timer(_moment.duration!, () => _moment.value = 1);
    } else {
      _moment.forward(from: 0);
    }
  }

  void _push(WidgetBuilder screen) =>
      Navigator.push(context, ClayRoute<void>(context, builder: screen));

  @override
  void initState() {
    super.initState();
    _moment = AnimationController(
      vsync: this,
      animationBehavior: AnimationBehavior.preserve,
    );
    // Bookkeeping as each view arrives, never during a build.
    ref.listenManual(nowViewProvider, (_, next) {
      final q = next.value?.queue;
      if (q == null) return;
      // A card that left the queue frees its claim (a snooze comes back).
      final live = {for (final c in q.cards) c.occurrenceKey};
      _claimed.retainWhere(live.contains);
      _ticked.retainWhere(live.contains);
      if (q.welcomeBack) _welcomeOwed = true;
      // Set aside until the next card.
      if (q.cards.isNotEmpty) _listAside = false;
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _wallScroll.dispose();
    _hold?.cancel();
    _moment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(nowViewProvider);
    final content = ref.watch(contentProvider);
    return switch ((view, content)) {
      // A later failure keeps the last good wall.
      (AsyncValue(value: final v?), AsyncValue(value: final c?)) => _wall(v, c),
      // Unreadable data or content, even after the retries: never a bare
      // wall.
      (AsyncError(), _) || (_, AsyncError()) => RecoveryScreen(
        exportRaw: () => ref.read(backupServiceProvider).exportRawRows(),
        share: ref.read(filePortsProvider).share,
        retry: () => ref
          ..invalidate(contentProvider)
          ..invalidate(nowViewProvider),
      ),
      _ => const WallScreen(children: []),
    };
  }

  CardInput _input(NowView v, _Entry e) {
    final lead = e.lead;
    final targets = [
      for (final c in [lead, ...e.others]) (c.ref, c.occurrenceKey),
      for (final t in e.list) (t.ref, t.occurrenceKey),
    ];
    return CardInput(
      card: lead,
      ctx: v.ctx,
      now: v.now,
      claim: () => _claimed.add(lead.occurrenceKey),
      log: e.after == null
          ? (kind, {amount, payload = const {}}) =>
                _log(targets, kind, amount: amount, payload: payload)
          // A group logs every row not already ticked on its own.
          : (kind, {amount, payload = const {}}) => _log(
              [
                for (final c in [lead, ...e.others])
                  if (_ticked.add(c.occurrenceKey)) (c.ref, c.occurrenceKey),
              ],
              kind,
              amount: amount,
            ),
    );
  }

  /// The cards after the prayers, as the things written on the wall: habits
  /// after one prayer grouped, a season fast with its enrolled habit, the
  /// two Hijri-day-1 cards as one.
  List<_Entry> _entries(
    NowView v,
    ContentBundle content,
    Map<String, PathEnrollment> enrolled,
    List<NowCard> beneath,
  ) {
    final ctx = v.ctx, q = v.queue;
    final cards = [
      for (final c in q.cards)
        if (c.level != Ladder.prayer && !beneath.contains(c)) c,
    ];
    Item? item(ItemRef r) => ctx.items[r.id]?.at(ctx.mizanDay);
    SeasonCardDef? def(NowCard c) =>
        content.seasons.cards.where((d) => d.id == c.ref.id).firstOrNull;
    PrayerId? after(NowCard c) => c.level != Ladder.timedHabit
        ? null
        : switch (item(c.ref)!.timings[c.index]) {
            AfterEventTiming(anchor: PrayerStartAnchor(:final prayer)) =>
              prayer,
            _ => null,
          };
    bool fastHabit(ItemRef r) {
      final i = item(r);
      return r.type == RefType.item &&
          i?.kind == ItemKind.habit &&
          i!.tags.contains(kTagFast) &&
          enrolled.containsKey(r.id);
    }

    final fast = cards
        .where((c) => (def(c)?.isFast ?? false) && !def(c)!.night)
        .firstOrNull;
    const moon = ItemRef.season('new_moon'),
        recap = ItemRef.season('monthly_recap');
    final hasMoon = cards.any((c) => c.ref == moon);
    final used = <NowCard>{};
    final out = <_Entry>[];
    for (final c in cards) {
      if (used.contains(c) || (fast != null && fastHabit(c.ref))) continue;
      final p = after(c);
      final mates = [
        for (final o in cards)
          if (p != null && o != c && !used.contains(o) && after(o) == p) o,
      ];
      if (mates.isNotEmpty) {
        used.addAll(mates);
        out.add(_Entry(c, others: mates, after: p));
      } else if (c == fast) {
        out.add(
          _Entry(
            c,
            others: [
              for (final o in cards)
                if (fastHabit(o.ref)) o,
            ],
            list: [
              for (final t in q.todaysList.habits)
                if (!t.done && fastHabit(t.ref)) t,
            ],
          ),
        );
      } else if (hasMoon && (c.ref == moon || c.ref == recap)) {
        final pair = cards.where((o) => o.ref == moon || o.ref == recap);
        used.addAll(pair);
        out.add(
          _Entry(
            pair.firstWhere((o) => o.ref == moon),
            others: [
              for (final o in pair)
                if (o.ref == recap) o,
            ],
          ),
        );
      } else {
        out.add(_Entry(c));
      }
    }
    return out;
  }

  Widget _card(NowView v, _Entry e) {
    final input = _input(v, e);
    if (e.after case final p?) {
      return AfterPrayerCard(
        input,
        prayer: p,
        rows: [
          for (final c in [e.lead, ...e.others])
            (
              name: v.ctx.items[c.ref.id]!.latest.name,
              ticked: _ticked.contains(c.occurrenceKey),
              tick: () {
                if (_claimed.contains(e.lead.occurrenceKey) ||
                    !_ticked.add(c.occurrenceKey)) {
                  return;
                }
                setState(() {});
                _log([(c.ref, c.occurrenceKey)], EventKind.done);
              },
            ),
        ],
      );
    }
    return switch (e.lead.level) {
      Ladder.criticalIntake => CriticalCard(input),
      Ladder.timedTask => TaskCard(input),
      Ladder.timedHabit => HabitCard(input),
      Ladder.timedIntake => IntakeCard(input),
      // A season card (prayers have their own): any merged season card's
      // words follow; a merged fast habit is only logged with it.
      _ => SeasonCard(
        input,
        also: [
          for (final o in e.others)
            if (o.ref.type == RefType.season) o,
        ],
      ),
    };
  }

  /// "Prayed Asr with it": a traveller staying, not resident, may combine
  /// Dhuhr with Asr and Maghrib with Isha (D2); on the road the engine has
  /// already joined the windows. Not with Jumu'ah.
  Widget? _combine(NowView v, NowCard c, Look look) {
    final ctx = v.ctx, settings = ctx.clock.settings;
    final target = switch (PrayerId.values.byName(c.ref.id)) {
      PrayerId.dhuhr when !c.isJumuah => PrayerId.asr,
      PrayerId.maghrib => PrayerId.isha,
      _ => null,
    };
    if (target == null || !settings.travelCombining) return null;
    final periods = statePeriodsFrom(ctx.events);
    final r = ItemRef.prayer(target);
    if (!shortensAt(v.now, periods, settings.travelStayRule) ||
        onTheRoad(v.now, periods) ||
        ctx.events
            .forRef(r)
            .any(
              (e) =>
                  prayerLogDay(e) == ctx.mizanDay && _prayed.contains(e.kind),
            )) {
      return null;
    }
    final key = occurrenceKey(r, ctx.mizanDay, 0);
    return look.link(context.l10n.prayedWithIt(context.prayerName(target)), () {
      if (_offered.add(key)) {
        _log([
          (r, key),
        ], c.acknowledgeOnly ? EventKind.acknowledged : EventKind.done);
      }
    });
  }

  Widget _wall(NowView v, ContentBundle content) {
    final look = Look.of(context), t = look.t, l = context.l10n;
    final enrolled = ref.watch(enrollmentsProvider).value ?? const {};
    // Watched so [_log] reads them loaded.
    ref.watch(hapticsProvider);
    final calm = ref.watch(notificationPrefsProvider).value?.calmMode ?? false;
    final q = v.queue, ctx = v.ctx, now = v.now;
    final left = q.todaysList.openCount;
    // On, the first event 14 days old or more (never a new user), and none
    // answered or set aside in the last 28 days (R16).
    final first = ctx.events.events.firstOrNull;
    final ask =
        (ref.watch(wellbeingCheckProvider).value ?? false) &&
        !_answered &&
        first != null &&
        first.mizanDay.daysUntil(ctx.mizanDay) >= 14 &&
        !ctx.events.events.any(
          (e) =>
              e.kind == EventKind.wellbeingCheck &&
              e.mizanDay.daysUntil(ctx.mizanDay) < 28,
        );

    final prayers = [
      for (final c in q.cards)
        if (c.level == Ladder.prayer) c,
    ];
    // A critical dose due now never waits behind an open prayer: every
    // one due is written beneath the opening. The prayer stays first and
    // largest.
    final beneath = [
      if (prayers.isNotEmpty)
        for (final c in q.cards)
          if (c.level == Ladder.criticalIntake &&
              !(c.dueAt ?? c.start!).isAfter(now))
            c,
    ];
    final entries = _entries(v, content, enrolled, beneath);
    CardInput input(NowCard c) => _input(v, _Entry(c));
    final deck =
        <({Object key, NowCard? card, String? title, Widget Function() build})>[
          for (final c in prayers)
            (
              key: c.occurrenceKey,
              card: c,
              title: null,
              build: () => PrayerCard(
                input(c),
                beneath: [
                  if (c == prayers.first)
                    for (final d in beneath) input(d),
                ],
                combine: _combine(v, c, look),
              ),
            ),
          // Nothing ranks above prayer: the welcome waits behind an open one.
          if (_welcomeOwed && !_welcomed)
            (
              key: 'welcome',
              card: null,
              title: null,
              build: () =>
                  WelcomeCard(onBegin: () => setState(() => _welcomed = true)),
            ),
          for (final e in entries)
            (
              key: e.lead.occurrenceKey,
              card: e.lead,
              title: e.after == null
                  ? null
                  : context.afterOn(PrayerStartAnchor(e.after!), ctx),
              build: () => _card(v, e),
            ),
          // The last card before the end, while anything on it is left.
          if (left > 0 && !_listAside)
            (
              key: 'list',
              card: null,
              title: null,
              build: () => TodaysListPanel(
                list: q.todaysList,
                ctx: ctx,
                open: _listOpen,
                onToggle: () => setState(() => _listOpen = !_listOpen),
                onLater: () => setState(() {
                  _listAside = true;
                  _listOpen = false;
                }),
                log: (r, k, kind, {amount}) =>
                    _log([(r, k)], kind, amount: amount, inList: true),
              ),
            ),
          (
            key: 'end',
            card: null,
            title: null,
            build: () => EndCard(
              q,
              ask: ask
                  ? WellbeingQuestion(
                      onAnswer: (a) {
                        if (_answered) return;
                        setState(() => _answered = true);
                        _log(
                          [(const ItemRef.none(), null)],
                          EventKind.wellbeingCheck,
                          payload: {'answer': a},
                        );
                      },
                    )
                  : null,
            ),
          ),
        ];
    final (key: top, card: _, title: _, :build) = deck.first;
    final end = top == 'end';
    if (top != _head) {
      _head = top;
      // After this frame lays the new card out (a jump is no build step).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_wallScroll.hasClients) _wallScroll.jumpTo(0);
      });
    }

    // The one fact about what comes next: the next card not on the wall,
    // with its own time if still to come, else the next prayer; none while
    // Excused, which never names it (red line 10).
    final next = deck.skip(1).where((s) => s.card != null).firstOrNull;
    final String? then;
    if (next == null) {
      then = switch (q.nextPrayer) {
        final p? => l.thenAt(context.prayerName(p), context.hm(q.nextPrayerAt)),
        null => null,
      };
    } else {
      final c = next.card!;
      final what =
          next.title ??
          refTitle(context, c.ref, ctx, content.seasons, jumuah: c.isJumuah);
      final at = c.dueAt ?? c.start;
      then = at != null && at.isAfter(now)
          ? l.thenAt(what, context.hm(at))
          : l.thenOnly(what);
    }
    // Momentum (§6.2): only with two or more still due before the next
    // prayer; anytime items are never cards, so never counted.
    final more = deck
        .skip(1)
        .where((s) => s.card != null && s.card!.level != Ladder.prayer)
        .length;
    final reduce = MediaQuery.disableAnimationsOf(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // Wrapping, never clipped: at 2x in Arabic a time must still show.
    Widget line(Key key, String text) => KeyedSubtree(
      key: key,
      child: look.text(text, t.secondary, color: look.muted),
    );

    return ColoredBox(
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
                  StatusLine(
                    now: now,
                    banner: q.banner,
                    ctx: ctx,
                    onAdd: () => showItemEditor(context),
                    onMenu: () => _push((_) => const MenuScreen()),
                    onBannerHold: q.banner == null
                        ? null
                        : () => showAxiomExceptions(context, q.banner!.axiomId),
                  ),
                  look.gap(4),
                  // Below the status line the wall is one column: the head
                  // card fills what the lines under the band leave; when
                  // it outgrows that, the wall scrolls as one, the card
                  // first and the lines after it (REVIEW 13).
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        LayoutBuilder(
                          builder: (context, box) => SingleChildScrollView(
                            key: wallKey,
                            controller: _wallScroll,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: box.maxHeight,
                              ),
                              child: IntrinsicHeight(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // Never above an open prayer (red
                                    // line 1).
                                    if (_fact case final f?
                                        when !calm &&
                                            _factIn ==
                                                Localizations.localeOf(
                                                  context,
                                                ) &&
                                            deck.first.card?.level !=
                                                Ladder.prayer) ...[
                                      KeyedSubtree(
                                        key: factKey,
                                        child: look.text(
                                          f,
                                          t.secondary,
                                          color: look.muted,
                                        ),
                                      ),
                                      look.gap(2),
                                    ],
                                    Expanded(
                                      child: AnimatedSwitcher(
                                        key: headKey,
                                        // Reduce motion: none at all.
                                        duration: t.motion(context, t.standard),
                                        layoutBuilder: (current, previous) =>
                                            Stack(
                                              fit: StackFit.expand,
                                              children: [...previous, ?current],
                                            ),
                                        transitionBuilder: (child, a) => reduce
                                            ? FadeTransition(
                                                opacity: a,
                                                child: child,
                                              )
                                            : _WriteIn(
                                                a,
                                                rtl: rtl,
                                                child: child,
                                              ),
                                        child: KeyedSubtree(
                                          key: ValueKey(top),
                                          child: build(),
                                        ),
                                      ),
                                    ),
                                    // Last night's night wird, after the current card (Muslim
                                    // 747): a quiet line, never a card of its own.
                                    for (final m in q.makeUps)
                                      Align(
                                        alignment:
                                            AlignmentDirectional.centerStart,
                                        child: look.link(
                                          l.makeUpLastNight(
                                            ctx.items[m.ref.id]!.latest.name,
                                          ),
                                          () {
                                            final day = m.missedDay.toIso();
                                            if (_offered.add(
                                              '${m.ref.key}|$day',
                                            )) {
                                              _log(
                                                [(m.ref, null)],
                                                EventKind.madeUp,
                                                payload: {
                                                  'targetMizanDay': day,
                                                },
                                              );
                                            }
                                          },
                                        ),
                                      ),
                                    look.gap(4),
                                    SaduBand(look.muted),
                                    look.gap(2),
                                    // The end card says it all already (REVIEW 3).
                                    if (!end && then != null)
                                      line(nextKey, then),
                                    if (more >= 2)
                                      line(
                                        momentumKey,
                                        l.moreBefore(
                                          more,
                                          context.n(more),
                                          switch (q.nextPrayer) {
                                            final p? => context.prayerName(p),
                                            null => context.hm(q.nextPrayerAt),
                                          },
                                        ),
                                      ),
                                    // At the end the line opens the list.
                                    if (left > 0 && end)
                                      KeyedSubtree(
                                        key: listLineKey,
                                        child: Align(
                                          alignment:
                                              AlignmentDirectional.centerStart,
                                          child: look.link(
                                            l.listLeft(context.n(left)),
                                            () => setState(() {
                                              _listAside = false;
                                              _listOpen = true;
                                            }),
                                            key: primaryKey,
                                          ),
                                        ),
                                      )
                                    else if (left > 0 && top != 'list')
                                      line(
                                        listLineKey,
                                        l.listLeft(context.n(left)),
                                      ),
                                    Align(
                                      alignment:
                                          AlignmentDirectional.centerStart,
                                      child: look.link(
                                        l.seeWholeDay,
                                        () => _push((_) => const DayScreen()),
                                        key: end && left == 0
                                            ? primaryKey
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        RewardMoment(controller: _moment, moment: _shown),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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
