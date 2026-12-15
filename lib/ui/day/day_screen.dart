import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/day_context_loader.dart';
import '../../app/l10n_ext.dart';
import '../../app/now_controller.dart';
import '../../app/providers.dart';
import '../../app/ui_providers.dart';
import '../../design/clay/edges.dart';
import '../../design/clay/slab.dart';
import '../../design/clay/sun_arc.dart';
import '../../design/clay/sun_band.dart';
import '../../design/look.dart';
import '../../design/route.dart';
import '../../design/tokens.dart';
import '../../l10n/app_localizations.dart';
import '../axioms/axiom_list.dart' show showAxiomEditor;
import '../editor/item_editor.dart' show showItemEditor;
import '../now/cards/item_cards.dart' show rowMark, tickRow;
import '../settings/data_screen.dart' show filePortsProvider;
import '../wall.dart';
import 'plan.dart';

const nowKey = ValueKey('dayNow');
const listKey = ValueKey('dayList');

/// A period of the list, by its prayer (or 'sunrise'); a line, by its id.
Key periodKey(Object id) => ValueKey<Object>(('period', id));
Key lineKey(Object id) => ValueKey<Object>(('line', id));

/// A period's heading: its time, and its prayer's name and tick.
Key periodHeadKey(Object id) => ValueKey<Object>(('head', id));

const _prayed = {EventKind.done, EventKind.madeUp, EventKind.acknowledged};
final _arabic = lookupAppLocalizations(const Locale('ar'));

/// An occurrence's answers: once one is logged, the line offers no other.
const _answers = {
  EventKind.done,
  EventKind.taken,
  EventKind.doseSkipped,
  EventKind.notSure,
};

/// The logs a line's Undo takes back, the latest first.
const _undoable = {
  ..._answers,
  EventKind.partial,
  EventKind.amountAdded,
  EventKind.skipped,
  EventKind.moved,
};

/// The whole Mizan day, from Now and the menu (spec §6.3): the sun's path
/// across the top, then the day as a list, period by period between the
/// prayers, the night one period; Today's list at its foot. The links under
/// the date step to the day before or after. A tap on a line (or a row of
/// Today's list) opens its actions in place: log it today, undo its latest
/// log, move a habit just today or from now on, edit the item or the
/// commitment. A missed one-off appointment offers a new time; a prayer
/// past its whole time with nothing logged, "I prayed it".
class DayScreen extends ConsumerStatefulWidget {
  const DayScreen({super.key, this.day});

  /// The Mizan day shown first; null follows today, across Fajr.
  final CivilDate? day;

  @override
  ConsumerState<DayScreen> createState() => _DayScreenState();
}

class _DayScreenState extends ConsumerState<DayScreen> {
  /// Null follows today.
  late CivilDate? _day = widget.day;

  /// Another day's context, loaded once per loader and day, not per tick.
  (DayContextLoader, DayContext)? _other;

  DayContext _load(DayContextLoader ld, CivilDate day) {
    if (_other case (
      final l,
      final c,
    ) when identical(l, ld) && c.mizanDay == day) {
      return c;
    }
    return (_other = (ld, ld.load(day))).$2;
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(nowViewProvider);
    final loader = ref.watch(dayContextLoaderProvider);
    return switch ((view, loader)) {
      (AsyncValue(value: final v?), AsyncValue(value: final ld?)) => () {
        final today = v.ctx.mizanDay, day = _day ?? today;
        return _Day(
          // Keyed by the day: each opens afresh.
          key: ValueKey(day),
          view: v,
          ctx: day == today ? v.ctx : _load(ld, day),
          onDay: (d) => setState(() => _day = d == today ? null : d),
        );
      }(),
      (AsyncError(), _) || (_, AsyncError()) => RecoveryScreen(
        exportRaw: () => ref.read(backupServiceProvider).exportRawRows(),
        share: ref.read(filePortsProvider).share,
        retry: () => ref.invalidate(dayContextLoaderProvider),
      ),
      _ => const WallScreen(children: []),
    };
  }
}

/// What the time chooser answers: the day, the time, and whether it holds
/// from now on.
typedef _Choice = ({CivilDate day, tz.TZDateTime at, bool always});

/// One Mizan day of the view, with its scroll and where it last followed.
class _Day extends ConsumerStatefulWidget {
  const _Day({
    super.key,
    required this.view,
    required this.ctx,
    required this.onDay,
  });
  final NowView view;
  final DayContext ctx;
  final ValueChanged<CivilDate> onDay;

  @override
  ConsumerState<_Day> createState() => _DayState();
}

class _DayState extends ConsumerState<_Day> {
  final _scroll = ScrollController();
  final _periods = <Object, GlobalKey>{};
  final _now = GlobalKey();
  DateTime? _followed;

  /// Prayers made up from here: one log each, until a write fails.
  final _sent = <PrayerId>{};

  /// The line whose new time could not be saved: a later change is
  /// scheduled for its item.
  Object? _laterChange;

  /// The line (or Today's list row) whose actions are open.
  Object? _open;

  /// An action's write under way: one at a time.
  var _writing = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Brings period [id] to the top of the list.
  void _toPeriod(Object id, {bool animate = true}) {
    final c = _periods[id]?.currentContext;
    if (c == null) return;
    final t = context.tokens;
    Scrollable.ensureVisible(
      c,
      duration: animate ? t.motion(context, t.standard) : Duration.zero,
      curve: Curves.easeInOutCubic,
    );
  }

  /// Opens on the period [now] falls in; as the clock moves, scrolls only
  /// as far as keeps now in view.
  void _follow(DateTime now, Object period) {
    if (_followed?.isAtSameMomentAs(now) ?? false) return;
    final open = _followed == null;
    _followed = now;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (open) return _toPeriod(period, animate: false);
      final t = context.tokens;
      _now.currentContext?.findRenderObject()?.showOnScreen(
        duration: t.motion(context, t.standard),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  Future<LogActions> get _actions => ref.read(logActionsProvider.future);

  /// One write from a line's actions; the notifications follow the log.
  Future<void> _write(Future<void> Function(LogActions) write) async {
    if (_writing) return;
    _writing = true;
    try {
      await write(await _actions);
    } catch (e) {
      debugPrint('Mizan: a day view action failed: $e');
    } finally {
      _writing = false;
    }
  }

  void _toggle(Object id) => setState(() => _open = _open == id ? null : id);

  /// What can be done with item [id] here, under its line or row: with
  /// occurrence [key], [log] it today while it has no answer (a dose's
  /// three, else Done), and Undo its latest log (an `undo`, never a
  /// delete); [move] for a habit; and Edit, the commitment's editor for a
  /// [commitment].
  Widget _actionsFor(
    Look look,
    String id, {
    String? key,
    bool log = true,
    DayLine? move,
    bool commitment = false,
  }) {
    final l = context.l10n, ctx = widget.ctx, h = ctx.items[id]!;
    final item = h.at(ctx.mizanDay) ?? h.latest;
    final ref = ItemRef.item(id);
    final logs = key == null
        ? const <LogEvent>[]
        : ctx.events.forOccurrence(key);
    final last = logs.where((e) => _undoable.contains(e.kind)).lastOrNull;
    final today = ctx.mizanDay == widget.view.ctx.mizanDay;
    Widget act(String label, Future<void> Function(LogActions) write) =>
        look.link(label, () => _write(write));
    return Wrap(
      spacing: look.t.space(4),
      children: [
        if (key != null &&
            log &&
            today &&
            !logs.any((e) => _answers.contains(e.kind)))
          for (final (label, kind)
              in item.critical
                  ? [
                      (l.taken, EventKind.taken),
                      (l.skipped, EventKind.doseSkipped),
                      (l.notSure, EventKind.notSure),
                    ]
                  : [(l.done, EventKind.done)])
            act(label, (a) => a.log(kind, ref: ref, occurrenceKey: key)),
        if (last != null) act(l.undoLog, (a) => a.undo(last.id)),
        if (move != null) look.link(l.moveIt, () => _move(move)),
        look.link(
          l.edit,
          () => commitment
              ? showAxiomEditor(context, itemId: id)
              : showItemEditor(context, itemId: id),
        ),
      ],
    );
  }

  Future<void> _madeUp(PrayerId p) async {
    if (!_sent.add(p)) return;
    final r = ItemRef.prayer(p);
    try {
      await (await _actions).log(
        EventKind.madeUp,
        ref: r,
        occurrenceKey: occurrenceKey(r, widget.ctx.mizanDay, 0),
      );
    } catch (e) {
      debugPrint('Mizan: logging a make-up failed: $e');
      _sent.remove(p);
    }
  }

  Future<_Choice?> _choose(
    DayLine line,
    CivilDate day,
    List<(String, bool)> actions, {
    CivilDate? from,
  }) => Navigator.push<_Choice>(
    context,
    ClayRoute(
      context,
      builder: (_) => _Chooser(
        clock: widget.ctx.clock,
        title: line.name,
        day: day,
        at: widget.ctx.clock.resolveClock(
          day,
          ClockRef(line.at.hour, line.at.minute),
        ),
        from: from,
        actions: actions,
      ),
    ),
  );

  /// A new revision of [line]'s item from [from], its timing moved [by]
  /// (and its repeat [repeat], if given). Not when the item already has a
  /// revision from a later day: that would undo it (ItemRepository.update);
  /// [line] says so instead.
  Future<void> _retime(
    DayLine line,
    Duration by,
    CivilDate from, {
    RepeatRule? repeat,
  }) async {
    final o = line.occurrence!, h = widget.ctx.items[o.ref.id]!;
    if (h.revisions.last.effectiveFrom.compareTo(from) > 0) {
      setState(() => _laterChange = line.id);
      return;
    }
    // The revision in force on [from]: the latest, as checked above.
    final item = h.latest;
    await ref
        .read(itemRepositoryProvider)
        .update(
          item.copyWith(
            repeat: repeat,
            timings: [
              for (final (i, t) in item.timings.indexed)
                i == o.index ? shifted(t, by) : t,
            ],
          ),
          from,
        );
  }

  /// A habit to a new time: "Just today" logs `moved` for this occurrence;
  /// "From now on" moves its timing from this day on.
  // ponytail: "From now on" shifts by the distance from the time shown, so
  // after a "Just today" the shift counts from the moved time; recompute
  // the unmoved time if both are used on one day.
  Future<void> _move(DayLine line) async {
    final l = context.l10n, o = line.occurrence!, day = widget.ctx.mizanDay;
    setState(() => _laterChange = null);
    final c = await _choose(line, day, [
      (l.justToday, false),
      (l.fromNowOn, true),
    ]);
    if (c == null || !mounted) return;
    try {
      if (!c.always) {
        await (await _actions).log(
          EventKind.moved,
          ref: o.ref,
          occurrenceKey: o.key,
          payload: {
            'start': '${c.at.hour}:${c.at.minute.toString().padLeft(2, '0')}',
          },
        );
      } else {
        await _retime(line, c.at.difference(line.at), day);
      }
    } catch (e) {
      debugPrint('Mizan: moving ${o.key} failed: $e');
    }
  }

  /// A missed one-off appointment to a new day and time, from today on.
  Future<void> _reschedule(DayLine line) async {
    final o = line.occurrence!, today = widget.view.ctx.mizanDay;
    setState(() => _laterChange = null);
    final c = await _choose(line, today, [
      (context.l10n.save, true),
    ], from: today);
    if (c == null || !mounted) return;
    final minutes =
        (c.at.hour - line.at.hour) * 60 + c.at.minute - line.at.minute;
    try {
      await _retime(
        line,
        Duration(minutes: minutes),
        today,
        repeat: OnceRepeat(c.day),
      );
    } catch (e) {
      debugPrint('Mizan: rescheduling ${o.key} failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), t = look.t, l = context.l10n;
    final v = widget.view, ctx = widget.ctx, day = ctx.mizanDay;
    final today = v.ctx.mizanDay, isToday = day == today;
    final window = ctx.clock.mizanDayWindow(day);
    // Another day is planned as of a moment in it: its last, or its first.
    final at = isToday
        ? v.now
        : day.compareTo(today) < 0
        ? window.end.subtract(const Duration(minutes: 1))
        : window.start;
    final plan = planDay(
      ctx,
      now: at,
      l10n: l,
      arabicDigits: ref.watch(arabicDigitsProvider).value ?? false,
    );
    final current = isToday ? plan.periodAt(v.now) : null;
    if (current != null) _follow(v.now, current.id);
    final col =
        MediaQuery.textScalerOf(context).scale(t.label.size) * 3.4 + t.space(2);
    final road = onTheRoad(at, statePeriodsFrom(ctx.events));

    // Logged for this day: in its time, acknowledged, or made up later
    // (R21). Never shown on an excused day.
    bool logged(PrayerId p) => ctx.events
        .forRef(ItemRef.prayer(p))
        .any((e) => prayerLogDay(e) == day && _prayed.contains(e.kind));
    // Past its whole time with nothing logged, on this day or a past one
    // since the user started (the day of their first event, R22); never on
    // an excused day.
    final started = ctx.events.events.firstOrNull?.mizanDay ?? today;
    bool owed(DayPeriod p) => switch (p.prayer) {
      final prayer? =>
        day.compareTo(started) >= 0 &&
            !p.neutral &&
            ctx.clock.settings.logPrayers &&
            !plan.prayers
                .fullWindow(prayer, travelling: road)
                .end
                .isAfter(v.now) &&
            !logged(prayer),
      null => false,
    };
    // A one-off appointment whose time passed with no answer, not yet
    // given another day.
    bool missed(DayLine x) => switch (x.occurrence) {
      final o? =>
        x.kind == MizanKind.task &&
            !x.done &&
            !o.end!.isAfter(v.now) &&
            ctx.items[o.ref.id]!.latest.repeat == OnceRepeat(day) &&
            !ctx.events
                .forOccurrence(o.key)
                .any((e) => e.kind == EventKind.skipped),
      null => false,
    };

    Widget line(DayLine x) {
      final quiet = x.kind == null;
      // Pressed, the line sits on the shade, where only ink reads.
      Widget row(bool down) {
        final soft = down ? look.ink : look.muted;
        final color = quiet || x.done || x.answer != null ? soft : look.ink;
        return Padding(
          padding: EdgeInsetsDirectional.symmetric(vertical: t.space(1) + 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: col,
                child: look.text(context.hm(x.at), t.label, color: soft),
              ),
              SizedBox.square(
                dimension: 20,
                child: switch (x.kind) {
                  final k? => look.mark(k, size: 18, color: color),
                  null => null,
                },
              ),
              look.gap(3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    look.text(
                      x.name,
                      quiet ? t.secondary : t.body,
                      color: color,
                    ),
                    if (x.until case final until?)
                      look.text(until, t.label, color: soft),
                    // A dose answered without Taken: said plainly, no verdict.
                    if (x.answer case final a?)
                      look.text(
                        a == EventKind.doseSkipped ? l.skipped : l.notSure,
                        t.label,
                        color: soft,
                      ),
                    if (missed(x))
                      look.link(l.pickNewTime, () => _reschedule(x)),
                    if (_laterChange == x.id)
                      look.text(l.laterChange, t.secondary, color: soft),
                  ],
                ),
              ),
              if (x.done) ...[look.gap(2), look.glyph(Glyph.tick, size: 20)],
            ],
          ),
        );
      }

      final id = x.itemId;
      if (id == null) {
        return KeyedSubtree(key: lineKey(x.id), child: row(false));
      }
      final axiom = x.kind == MizanKind.axiom;
      return KeyedSubtree(
        key: lineKey(x.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _tapRow(look, x.id, row, done: axiom ? null : x.done),
            if (_open == x.id)
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: col + 20 + t.space(3),
                ),
                child: _actionsFor(
                  look,
                  id,
                  key: x.occurrence?.key,
                  commitment: axiom,
                  // A habit moves today or later; a past day is as it was.
                  move:
                      x.kind == MizanKind.habit &&
                          !x.done &&
                          day.compareTo(today) >= 0
                      ? x
                      : null,
                ),
              ),
          ],
        ),
      );
    }

    Widget head(DayPeriod p) {
      final prayer = p.neutral ? null : p.prayer;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // On an excused day: the time and the cut, nothing more.
          prayer == null
              ? Cut(look.muted, lit: look.lit)
              : Cut(look.ink, lit: look.lit, width: 1.5),
          look.gap(1),
          KeyedSubtree(
            key: periodHeadKey(p.id),
            child: Row(
              children: [
                SizedBox(
                  width: col,
                  child: look.text(
                    context.hm(p.at),
                    t.label,
                    weight: prayer == null ? FontWeight.w400 : FontWeight.w600,
                    color: prayer == null ? look.muted : look.ink,
                  ),
                ),
                if (prayer != null) ...[
                  look.mark(MizanKind.prayer, size: 18),
                  look.gap(3),
                  Expanded(
                    child: Wrap(
                      spacing: t.space(2),
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        look.text(
                          prayerWord(_arabic, prayer),
                          t.title,
                          weight: FontWeight.w600,
                          display: true,
                        ),
                        if (!look.arabic)
                          look.text(
                            context.prayerName(prayer),
                            t.secondary,
                            color: look.muted,
                          ),
                      ],
                    ),
                  ),
                  // Logged for this day, a carved tick: no verdict on it.
                  if (logged(prayer)) ...[
                    look.gap(2),
                    Semantics(
                      checked: true,
                      child: look.glyph(Glyph.tick, size: 20),
                    ),
                  ],
                ] else if (p.prayer == null)
                  Expanded(
                    child: look.text(l.sunrise, t.secondary, color: look.muted),
                  ),
              ],
            ),
          ),
          if (owed(p))
            Padding(
              padding: EdgeInsetsDirectional.only(start: col),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: look.link(l.iPrayedIt, () => _madeUp(p.prayer!)),
              ),
            ),
        ],
      );
    }

    Widget period(DayPeriod p) {
      // Commitments that start together stand side by side.
      final rows = <List<DayLine>>[];
      for (final x in p.lines) {
        final prev = rows.lastOrNull?.first;
        if (prev != null &&
            x.kind == MizanKind.axiom &&
            prev.kind == MizanKind.axiom &&
            prev.at.isAtSameMomentAs(x.at)) {
          rows.last.add(x);
        } else {
          rows.add([x]);
        }
      }
      final nowAt = !identical(p, current)
          ? -1
          : switch (rows.indexWhere((r) => r.first.at.isAfter(v.now))) {
              -1 => rows.length,
              final i => i,
            };
      final now = KeyedSubtree(
        key: nowKey,
        child: Semantics(
          key: _now,
          label: l.now,
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(vertical: t.space(1)),
            child: Row(
              children: [
                SizedBox(
                  width: col,
                  child: look.text(
                    context.hm(v.now),
                    t.label,
                    weight: FontWeight.w600,
                  ),
                ),
                Expanded(child: Cut(look.ink, width: 2)),
              ],
            ),
          ),
        ),
      );
      return KeyedSubtree(
        key: periodKey(p.id),
        child: Padding(
          key: _periods.putIfAbsent(p.id, GlobalKey.new),
          padding: EdgeInsetsDirectional.only(top: t.space(4)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              head(p),
              for (final (i, r) in rows.indexed) ...[
                if (i == nowAt) now,
                if (r.length == 1)
                  line(r.single)
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final (j, x) in r.indexed) ...[
                        if (j > 0) look.gap(2),
                        Expanded(child: line(x)),
                      ],
                    ],
                  ),
              ],
              if (nowAt == rows.length) now,
            ],
          ),
        ),
      );
    }

    return ColoredBox(
      color: look.wall,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: t.space(5),
                vertical: t.space(2),
              ),
              // At large text the date and the band take at most half the
              // height, scrolling within it: the day always has the rest.
              child: LayoutBuilder(
                builder: (context, box) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: box.maxHeight / 2),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                const BackMark(),
                                look.gap(2),
                                Expanded(
                                  child: look.text(
                                    dateWords(l, day, context.n),
                                    t.title,
                                    weight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Wrap(
                              spacing: t.space(4),
                              children: [
                                look.link(
                                  l.previousDay,
                                  () => widget.onDay(day.addDays(-1)),
                                ),
                                look.link(
                                  l.nextDay,
                                  () => widget.onDay(day.addDays(1)),
                                ),
                              ],
                            ),
                            look.gap(2),
                            SunBand(
                              look: look,
                              day: plan.prayers,
                              names: {
                                for (final p in plan.periods)
                                  if (p.prayer case final id? when !p.neutral)
                                    id: context.prayerName(id),
                              },
                              quiet: plan.chosenEnds,
                              now: isToday ? v.now : null,
                              onTick: _toPeriod,
                            ),
                            look.gap(2),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: _scroll,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final p in plan.periods) period(p),
                            look.gap(5),
                            if (isToday) _list(look, plan),
                            look.gap(3),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Today's list at the day's foot: every anytime item, on the recessed
  /// panel. A timed item moved onto the list (a season card took its place)
  /// already has its line above: once is enough.
  Widget _list(Look look, DayPlan plan) {
    final t = look.t, l = context.l10n, ctx = widget.ctx;
    final list = widget.view.queue.todaysList;
    Item item(TodayEntry e) => ctx.items[e.ref.id]!.at(ctx.mizanDay)!;
    final entries = [
      for (final (kind, all) in [
        (MizanKind.intake, list.intake),
        (MizanKind.habit, list.habits),
        (MizanKind.task, list.tasks),
      ])
        for (final e in all)
          if (plan.anytime.contains(e.occurrenceKey)) (kind, e),
    ];
    if (entries.isEmpty) return const SizedBox.shrink();
    final open = entries.where((e) => !e.$2.done && e.$2.answer == null);
    return Recess(
      look.shade,
      key: listKey,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: t.space(4),
        vertical: t.space(3),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: t.space(3),
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              look.text(l.todaysList, t.body, weight: FontWeight.w600),
              look.text(
                l.listLeftOf(context.n(open.length), context.n(entries.length)),
                t.label,
              ),
            ],
          ),
          for (final (kind, e) in entries)
            KeyedSubtree(
              key: lineKey(e.occurrenceKey),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _tapRow(
                    look,
                    e.occurrenceKey,
                    // Ink only: it reads on the shade and, pressed, the wall.
                    (_) => tickRow(
                      look,
                      kind,
                      item(e).name,
                      e.done,
                      null,
                      detail: switch (e.target) {
                        final target? => l.amountOf(
                          context.qty(e.logged),
                          context.qty(target),
                          l.unitName(target, item(e).unit ?? ''),
                        ),
                        null => null,
                      },
                    ),
                    onShade: true,
                  ),
                  if (_open == e.occurrenceKey)
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: rowMark + t.space(3),
                      ),
                      child: _actionsFor(
                        look,
                        e.ref.id,
                        key: e.occurrenceKey,
                        // An amount toward a target is added on Now.
                        log:
                            item(e).amountType != AmountType.measure ||
                            e.target == null,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  /// [row] as one tap that opens (or closes) the actions of [id], told to
  /// screen readers as one node, ticked when [done] (none for a
  /// commitment). Pressed it shows the other plaster: the shade on the
  /// wall, the wall on [onShade] (Today's list's recess); [row] is told
  /// when it is pressed, to write in ink only on the shade.
  Widget _tapRow(
    Look look,
    Object id,
    Widget Function(bool down) row, {
    bool? done,
    bool onShade = false,
  }) {
    return MergeSemantics(
      child: Semantics(
        checked: done,
        child: Tap(
          onTap: () => _toggle(id),
          focus: look.focus,
          radius: look.t.radius,
          builder: (_, down) => ColoredBox(
            color: down == onShade ? look.wall : look.shade,
            child: row(down),
          ),
        ),
      ),
    );
  }
}

/// A time on the sun's path through [day], and from [from] on another day:
/// the slabs of [actions] answer, each saying whether it holds from now on.
class _Chooser extends StatefulWidget {
  const _Chooser({
    required this.clock,
    required this.title,
    required this.day,
    required this.at,
    required this.actions,
    this.from,
  });
  final DayClock clock;
  final String title;
  final CivilDate day;
  final tz.TZDateTime at;
  final List<(String, bool)> actions;

  /// The first day it may move to; null keeps it on [day].
  final CivilDate? from;

  @override
  State<_Chooser> createState() => _ChooserState();
}

class _ChooserState extends State<_Chooser> {
  late var _day = widget.day;
  late var _at = _clamp(widget.at);

  TimeWindow get _window => widget.clock.mizanDayWindow(_day);

  /// [t] to the whole minute, inside the day.
  tz.TZDateTime _clamp(tz.TZDateTime t) {
    final w = _window, last = w.end.subtract(const Duration(minutes: 1));
    t = t.subtract(Duration(seconds: t.second, milliseconds: t.millisecond));
    return t.isBefore(w.start)
        ? w.start
        : t.isAfter(last)
        ? last
        : t;
  }

  /// The next five-minute mark later (+1) or earlier (-1).
  tz.TZDateTime _step(int dir) {
    final r = _at.minute % 5;
    return _clamp(
      _at.add(Duration(minutes: dir > 0 ? 5 - r : -(r == 0 ? 5 : r))),
    );
  }

  void _toDay(CivilDate d) => setState(() {
    _day = d;
    _at = _clamp(widget.clock.resolveClock(d, ClockRef(_at.hour, _at.minute)));
  });

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), t = look.t, l = context.l10n;
    final w = _window, pd = widget.clock.prayerDay(_day);
    final len = w.end.difference(w.start).inSeconds;
    double share(DateTime x) => x.difference(w.start).inSeconds / len;
    final from = widget.from;
    return WallScreen(
      children: [
        look.text(widget.title, t.title, weight: FontWeight.w600),
        look.gap(3),
        look.text(dateWords(l, _day, context.n), t.body),
        if (from != null)
          Wrap(
            spacing: t.space(4),
            children: [
              if (_day.compareTo(from) > 0)
                look.link(l.previousDay, () => _toDay(_day.addDays(-1))),
              look.link(l.nextDay, () => _toDay(_day.addDays(1))),
            ],
          ),
        look.gap(4),
        look.text(context.hm(_at), t.display, weight: FontWeight.w600),
        look.gap(2),
        SunArc(
          value: share(_at),
          // To the nearest five minutes.
          onChanged: (f) => setState(() {
            final x = w.start.add(Duration(seconds: (f * len).round()));
            final r = x.minute % 5;
            _at = _clamp(x.add(Duration(minutes: r < 3 ? -r : 5 - r)));
          }),
          onStep: (d) => setState(() => _at = _step(d)),
          sunrise: share(pd.sunrise),
          noon: share(pd.start[PrayerId.dhuhr]!),
          sunset: share(pd.start[PrayerId.maghrib]!),
          ink: look.ink,
          soft: look.muted,
          focus: look.focus,
          label: l.newTime,
          valueText: context.hm(_at),
          laterText: context.hm(_step(1)),
          earlierText: context.hm(_step(-1)),
        ),
        look.gap(6),
        for (final (i, (label, always)) in widget.actions.indexed) ...[
          if (i > 0) look.gap(3),
          look.slab(
            label,
            () => Navigator.pop<_Choice>(context, (
              day: _day,
              at: _at,
              always: always,
            )),
            accent: i == 0,
          ),
        ],
      ],
    );
  }
}
