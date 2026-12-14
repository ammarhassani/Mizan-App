import 'package:timezone/timezone.dart' as tz;

import '../calendar/day_clock.dart';
import '../core/civil_date.dart';
import '../core/time_window.dart';
import '../model/anchor.dart';
import '../model/event.dart';
import '../model/item.dart';
import '../prayer/prayer_settings.dart';

enum StateType { excused, sick, travelling }

/// Declared so `index` gives strength.
enum Coverage { none, optional, hidden }

/// A Travelling period's mode (D2). [road]: combined windows and no
/// Jumu'ah. [staying] in a city: normal windows and the Jumu'ah card.
/// Stored as `travelMode` on `stateStarted`; absent (older data) is [road].
/// To change it, end the period and start a new one.
enum TravelMode { road, staying }

final class StatePeriod {
  final StateType type;
  final DateTime startUtc;
  final DateTime? endUtc;

  /// The end planned at the start, kept when the period is closed early:
  /// the length of stay is judged by the intention (D3).
  final DateTime? plannedEndUtc;
  final TravelMode travelMode;
  final Set<String> addedItemIds;
  final Set<String> removedItemIds;

  StatePeriod({
    required this.type,
    required DateTime startUtc,
    DateTime? endUtc,
    DateTime? plannedEndUtc,
    this.travelMode = TravelMode.road,
    this.addedItemIds = const {},
    this.removedItemIds = const {},
  }) : startUtc = plainUtc(startUtc),
       endUtc = endUtc == null ? null : plainUtc(endUtc),
       plannedEndUtc = plannedEndUtc == null ? null : plainUtc(plannedEndUtc);

  /// [startUtc, endUtc ?? +inf) intersects [w.start, w.end).
  bool overlaps(TimeWindow w) =>
      startUtc.isBefore(w.end.toUtc()) &&
      (endUtc == null || endUtc!.isAfter(w.start.toUtc()));

  bool contains(tz.TZDateTime t) {
    final u = t.toUtc();
    return !u.isBefore(startUtc) && (endUtc == null || u.isBefore(endUtc!));
  }

  @override
  bool operator ==(Object other) =>
      other is StatePeriod &&
      other.type == type &&
      other.startUtc == startUtc &&
      other.endUtc == endUtc &&
      other.plannedEndUtc == plannedEndUtc &&
      other.travelMode == travelMode &&
      other.addedItemIds.length == addedItemIds.length &&
      other.addedItemIds.containsAll(addedItemIds) &&
      other.removedItemIds.length == removedItemIds.length &&
      other.removedItemIds.containsAll(removedItemIds);
  @override
  int get hashCode => Object.hash(type, startUtc, endUtc, travelMode);
  @override
  String toString() =>
      'StatePeriod(${type.name}'
      '${type == StateType.travelling ? ' ${travelMode.name}' : ''} '
      '$startUtc..$endUtc +$addedItemIds -$removedItemIds)';
}

Set<String> _ids(Object? v) =>
    v is List ? v.whereType<String>().toSet() : const {};

List<StatePeriod> statePeriodsFrom(EffectiveEvents e) {
  final starts = <StatePeriod>[]; // all periods, in start order
  for (final ev in e.events) {
    final type = StateType.values.asNameMap()[ev.payload['type']];
    if (type == null) continue;
    if (ev.kind == EventKind.stateStarted) {
      final planned = ev.payload['plannedEndUtc'];
      final plannedEnd = planned is String ? DateTime.tryParse(planned) : null;
      starts.add(
        StatePeriod(
          type: type,
          startUtc: ev.occurredAtUtc,
          endUtc: plannedEnd,
          plannedEndUtc: plannedEnd,
          travelMode:
              TravelMode.values.asNameMap()[ev.payload['travelMode']] ??
              TravelMode.road,
          addedItemIds: _ids(ev.payload['added']),
          removedItemIds: _ids(ev.payload['removed']),
        ),
      );
    } else if (ev.kind == EventKind.stateEnded) {
      // Close the latest period of this type still open at this instant and
      // started before it: a start stamped at the same instant (a mode
      // change) may replay first when its ID sorts first.
      for (var i = starts.length - 1; i >= 0; i--) {
        final s = starts[i];
        if (s.type == type &&
            s.startUtc.isBefore(ev.occurredAtUtc) &&
            (s.endUtc == null || s.endUtc!.isAfter(ev.occurredAtUtc))) {
          starts[i] = StatePeriod(
            type: type,
            startUtc: s.startUtc,
            endUtc: s.endUtc == null || ev.occurredAtUtc.isBefore(s.endUtc!)
                ? ev.occurredAtUtc
                : s.endUtc,
            plannedEndUtc: s.plannedEndUtc,
            travelMode: s.travelMode,
            addedItemIds: s.addedItemIds,
            removedItemIds: s.removedItemIds,
          );
          break;
        }
      }
    }
  }
  return starts;
}

Coverage _max(Coverage a, Coverage b) => a.index >= b.index ? a : b;

Coverage _periodCoverage(
  Item item,
  StatePeriod p,
  bool quranInExcused,
  TravelStayRule rule,
) {
  if (p.removedItemIds.contains(item.id)) return Coverage.none;
  final excused = p.type == StateType.excused;
  if (p.addedItemIds.contains(item.id)) {
    return excused ? Coverage.hidden : Coverage.optional;
  }
  final fast = item.tags.contains(kTagFast);
  switch (p.type) {
    case StateType.excused:
      return item.tags.contains(kTagPrayer) ||
              fast ||
              (quranInExcused && item.tags.contains(kTagQuran))
          ? Coverage.hidden
          : Coverage.none;
    case StateType.sick:
      return item.kind == ItemKind.habit || fast
          ? Coverage.optional
          : Coverage.none;
    case StateType.travelling:
      return fast && !isResident(p, rule) ? Coverage.optional : Coverage.none;
  }
}

Iterable<StatePeriod> _onDay(
  CivilDate d,
  List<StatePeriod> ps,
  DayClock clock,
) {
  final w = clock.mizanDayWindow(d);
  return ps.where((p) => p.overlaps(w));
}

Coverage coverageForItem(
  Item item,
  CivilDate mizanDay,
  List<StatePeriod> periods,
  DayClock clock, {
  required bool quranInExcused,
}) => _onDay(mizanDay, periods, clock).fold(
  Coverage.none,
  (c, p) => _max(
    c,
    _periodCoverage(item, p, quranInExcused, clock.settings.travelStayRule),
  ),
);

/// Whether an excused period touches Mizan day [d].
bool excusedOn(CivilDate d, List<StatePeriod> periods, DayClock clock) =>
    _onDay(d, periods, clock).any((s) => s.type == StateType.excused);

Coverage coverageForPrayer(
  PrayerId p,
  CivilDate mizanDay,
  List<StatePeriod> periods,
  DayClock clock,
) => excusedOn(mizanDay, periods, clock) ? Coverage.hidden : Coverage.none;

Coverage coverageForFastCard(
  CivilDate mizanDay,
  List<StatePeriod> periods,
  DayClock clock,
) => _onDay(mizanDay, periods, clock).fold(
  Coverage.none,
  (c, p) => _max(
    c,
    p.type == StateType.excused
        ? Coverage.hidden
        : isResident(p, clock.settings.travelStayRule)
        ? Coverage.none
        : Coverage.optional,
  ),
);

bool isTravelling(tz.TZDateTime t, List<StatePeriod> periods) =>
    periods.any((p) => p.type == StateType.travelling && p.contains(t));

/// Travelling on the road at [t]: the one case where prayers combine and
/// Friday stays Dhuhr (D2). Pass this, not [isTravelling], as `travelling:`.
bool onTheRoad(tz.TZDateTime t, List<StatePeriod> periods) => periods.any(
  (p) =>
      p.type == StateType.travelling &&
      p.travelMode == TravelMode.road &&
      p.contains(t),
);

/// A Travelling period that counts as resident (D3): Staying, planned for
/// more than 4 days, under [TravelStayRule.ibnBaz4Days]. A resident prays in
/// full, gets no combining credit, and fasts as at home.
bool isResident(StatePeriod p, TravelStayRule rule) {
  final planned = p.plannedEndUtc?.difference(p.startUtc);
  return p.type == StateType.travelling &&
      rule == TravelStayRule.ibnBaz4Days &&
      p.travelMode == TravelMode.staying &&
      planned != null &&
      // ponytail: "more than 4 days" is more than 96 hours from the start,
      // not a count of 20 prayers.
      planned > const Duration(days: 4);
}

/// Travelling and not resident at [t], in either mode: Dhuhr, Asr and Isha
/// are shortened to 2 rak'ahs (D3), and a prayer combined into its
/// partner's time still counts as within window (D2).
bool shortensAt(
  tz.TZDateTime t,
  List<StatePeriod> periods,
  TravelStayRule rule,
) => periods.any(
  (p) =>
      p.type == StateType.travelling && p.contains(t) && !isResident(p, rule),
);

Set<String> sickAxiomIds(
  CivilDate d,
  Iterable<ItemHistory> axioms,
  List<StatePeriod> p,
  DayClock c,
) {
  final sick = _onDay(d, p, c).where((s) => s.type == StateType.sick).toList();
  if (sick.isEmpty) return const {};
  return {
    for (final h in axioms)
      if (h.at(d)?.kind == ItemKind.axiom &&
          sick.any((s) => !s.removedItemIds.contains(h.id)))
        h.id,
  };
}
