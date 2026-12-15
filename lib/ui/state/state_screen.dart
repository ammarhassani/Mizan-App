import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/l10n_ext.dart';
import '../../app/now_controller.dart';
import '../../app/providers.dart';
import '../../app/ui_providers.dart';
import '../../design/look.dart';
import '../axioms/axiom_exceptions.dart' show maxPeriodDays;
import '../day/plan.dart' show dateWords;
import '../wall.dart';

const excusedKey = ValueKey('state-excused');
const sickKey = ValueKey('state-sick');
const roadKey = ValueKey('state-road');
const stayingKey = ValueKey('state-staying');
const plannedEndKey = ValueKey('state-until');
const quranKey = ValueKey('state-quran');
Key scopeKey(StateType t, String itemId) => ValueKey('scope-${t.name}-$itemId');
Key scopeNoteKey(StateType t, String itemId) =>
    ValueKey('scope-note-${t.name}-$itemId');

Map<String, Object?> _end(StateType t) => {'type': t.name};

Map<String, Object?> _start(
  StateType t, {
  DateTime? planned,
  TravelMode? mode,
  Set<String> added = const {},
  Set<String> removed = const {},
  DateTime? since,
}) => {
  'type': t.name,
  'plannedEndUtc': ?planned?.toIso8601String(),
  'travelMode': ?mode?.name,
  if (added.isNotEmpty) 'added': [...added],
  if (removed.isNotEmpty) 'removed': [...removed],
  'since': ?since?.toIso8601String(),
};

/// My state: Excused, Sick and Travelling, each switched on with one tap,
/// never with a reason asked (red line 10), with an optional planned end
/// and what each covers. The one place an Excused period is named.
class StateScreen extends ConsumerStatefulWidget {
  const StateScreen({super.key});

  @override
  ConsumerState<StateScreen> createState() => _StateScreenState();
}

class _StateScreenState extends ConsumerState<StateScreen> {
  /// The planned end: 0 none, else through the day `_until - 1` days on.
  var _until = 0;

  /// The history the last write was made from: until a build shows a newer
  /// one (or the write fails), a second tap would act on what it replaced.
  EffectiveEvents? _from;

  /// Writes [events] together, 1 ms apart from now: the engine never closes
  /// a period with an end at the very instant it starts (a mode or scope
  /// change). A [fresh] start took the planned end: the wheel goes back.
  Future<void> _write(
    List<(EventKind, Map<String, Object?>)> events, {
    bool fresh = false,
  }) async {
    if (_from != null) return;
    _from = ref.read(nowViewProvider).value?.ctx.events;
    try {
      final a = await ref.read(logActionsProvider.future);
      await a.logAll(const ItemRef.none(), events);
      if (fresh && mounted) setState(() => _until = 0);
    } catch (e) {
      debugPrint('Mizan: a state change failed: $e');
      _from = null;
    }
  }

  /// [p] ended now and started again 1 ms later, its planned end kept and
  /// its stay since arrival (R28), unless this is the arrival: a switch from
  /// the road into Staying starts a new stay.
  void _restart(
    StatePeriod p, {
    TravelMode? mode,
    Set<String>? added,
    Set<String>? removed,
  }) {
    final m = p.type == StateType.travelling ? mode ?? p.travelMode : null;
    final arrival =
        m == TravelMode.staying && p.travelMode != TravelMode.staying;
    _write([
      (EventKind.stateEnded, _end(p.type)),
      (
        EventKind.stateStarted,
        _start(
          p.type,
          planned: p.plannedEndUtc,
          mode: m,
          added: added ?? p.addedItemIds,
          removed: removed ?? p.removedItemIds,
          since: arrival ? null : p.sinceUtc ?? p.startUtc,
        ),
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(nowViewProvider).value;
    if (view == null) return const WallScreen(children: []);
    final ctx = view.ctx, clock = ctx.clock, settings = clock.settings;
    if (!identical(_from, ctx.events)) _from = null; // the write is seen back
    final today = ctx.mizanDay;
    final look = Look.of(context), t = look.t, l = context.l10n, n = context.n;
    final ps = statePeriodsFrom(ctx.events);
    final excused = activeState(StateType.excused, view.now, ps);
    final sick = activeState(StateType.sick, view.now, ps);
    final travel = activeState(StateType.travelling, view.now, ps);
    DateTime? planned() => _until == 0
        ? null
        : clock.mizanDayWindow(today.addDays(_until - 1)).end.toUtc();

    /// One tap: [p] ends, or [s] starts.
    void flip(StateType s, StatePeriod? p) => _write([
      p == null
          ? (EventKind.stateStarted, _start(s, planned: planned()))
          : (EventKind.stateEnded, _end(s)),
    ], fresh: p == null);

    /// The mode is the question: a tap starts Travelling in [m], switches
    /// to it, or (in force) ends it.
    void travelIn(TravelMode m) => travel == null
        ? _write([
            (
              EventKind.stateStarted,
              _start(StateType.travelling, planned: planned(), mode: m),
            ),
          ], fresh: true)
        : travel.travelMode == m
        ? _write([(EventKind.stateEnded, _end(StateType.travelling))])
        : _restart(travel, mode: m);

    Widget quiet(String v) => look.text(v, t.body, color: look.muted);
    Widget wrap(List<Widget> c) =>
        Wrap(spacing: t.space(2), runSpacing: t.space(2), children: c);

    List<Widget> block(StatePeriod p) {
      final isExcused = p.type == StateType.excused;
      final resident = isResident(p, settings.travelStayRule);
      final travelling = p.type == StateType.travelling;
      bool coveredBy(Item i, List<StatePeriod> by) => i.kind == ItemKind.axiom
          ? sickAxiomIds(today, [ctx.items[i.id]!], by, clock).isNotEmpty
          : coverageForItem(
                  i,
                  today,
                  by,
                  clock,
                  quranInExcused: settings.quranInExcused,
                ) !=
                Coverage.none;
      bool covered(Item i) => coveredBy(i, [p]);
      // Today is judged by every period of this type that touches it, so a
      // removal holds from tomorrow (R27).
      final ofType = [
        for (final q in ps)
          if (q.type == p.type) q,
      ];
      // Never offered: critical intake (a dose is never hidden), and while
      // Excused whatever prays or fasts (its card would come back). Only
      // Sick covers commitments.
      final items = [
        for (final h in ctx.items.values)
          if (h.at(today) case final i?
              when !i.archived &&
                  !i.critical &&
                  (i.kind != ItemKind.axiom || p.type == StateType.sick) &&
                  !(isExcused &&
                      (i.tags.contains(kTagPrayer) ||
                          i.tags.contains(kTagFast))))
            i,
      ];
      // The hadith quoted, never promised in the app's voice, and once when
      // Sick and Travelling overlap; for Excused only a hope (D8).
      final reward = isExcused
          ? l.stateHope
          : p.type == StateType.sick || sick == null
          ? l.stateHadith(n(2996))
          : null;
      final end = p.plannedEndUtc;
      return [
        if (end != null) ...[
          look.gap(2),
          quiet(
            l.stateUntil(
              dateWords(
                l,
                clock.mizanDayOf(
                  tz.TZDateTime.from(
                    end.subtract(const Duration(milliseconds: 1)),
                    clock.loc.zone,
                  ),
                ),
                n,
              ),
            ),
          ),
        ],
        if (resident) ...[look.gap(2), look.text(l.stateFourDays, t.body)],
        if (reward != null && !travelling) ...[look.gap(2), quiet(reward)],
        look.gap(4),
        look.text(l.stateCovers, t.body, weight: FontWeight.w600),
        look.gap(1),
        if (isExcused)
          quiet(l.stateExcusedNote)
        else if (!resident)
          quiet(l.stateFastOptional),
        look.gap(2),
        wrap([
          for (final i in items)
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                look.toggle(i.name, covered(i), () {
                  final a = {...p.addedItemIds}, r = {...p.removedItemIds};
                  if (covered(i)) {
                    a.remove(i.id);
                    r.add(i.id);
                  } else {
                    r.remove(i.id);
                    a.add(i.id);
                  }
                  _restart(p, added: a, removed: r);
                }, key: scopeKey(p.type, i.id)),
                if (!covered(i) && coveredBy(i, ofType))
                  KeyedSubtree(
                    key: scopeNoteKey(p.type, i.id),
                    child: look.text(
                      l.stateFromTomorrow,
                      t.secondary,
                      color: look.muted,
                    ),
                  ),
              ],
            ),
        ]),
        // While Travelling, below what it covers: never read as a reason to
        // leave a deed (Ibn Uthaymeen, tape 309).
        if (reward != null && travelling) ...[look.gap(4), quiet(reward)],
        if (isExcused) ...[
          look.gap(4),
          look.toggle(
            l.stateQuran,
            settings.quranInExcused,
            () => ref
                .read(settingsRepositoryProvider)
                .savePrayerSettings(
                  settings.copyWith(quranInExcused: !settings.quranInExcused),
                ),
            key: quranKey,
          ),
          look.gap(2),
          look.text(l.stateQuranNote, t.secondary, color: look.muted),
        ],
      ];
    }

    return WallScreen(
      children: [
        look.text(l.menuMyState, t.title, weight: FontWeight.w600),
        look.gap(4),
        look.text(l.statePlannedEnd, t.secondary, color: look.muted),
        look.wheel(
          key: plannedEndKey,
          count: maxPeriodDays + 1,
          value: _until,
          label: (i) =>
              i == 0 ? l.stateNoEnd : dateWords(l, today.addDays(i - 1), n),
          onChanged: (i) => setState(() => _until = i),
          name: l.statePlannedEnd,
        ),
        look.gap(6),
        look.toggle(
          l.stateExcused,
          excused != null,
          () => flip(StateType.excused, excused),
          key: excusedKey,
        ),
        if (excused != null) ...block(excused),
        look.gap(6),
        look.toggle(
          l.stateSick,
          sick != null,
          () => flip(StateType.sick, sick),
          key: sickKey,
        ),
        if (sick != null) ...block(sick),
        look.gap(6),
        look.text(l.stateTravelling, t.body, weight: FontWeight.w600),
        look.gap(2),
        wrap([
          look.toggle(
            l.stateRoad,
            travel?.travelMode == TravelMode.road,
            () => travelIn(TravelMode.road),
            key: roadKey,
          ),
          look.toggle(
            l.stateStaying,
            travel?.travelMode == TravelMode.staying,
            () => travelIn(TravelMode.staying),
            key: stayingKey,
          ),
        ]),
        if (travel != null) ...block(travel),
      ],
    );
  }
}
