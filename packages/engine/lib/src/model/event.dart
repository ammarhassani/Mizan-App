import 'package:collection/collection.dart';

import '../core/civil_date.dart';
import '../core/hijri.dart';
import 'anchor.dart';

enum RefType { item, prayer, season, none }

final class ItemRef {
  final RefType type;
  final String id;
  const ItemRef(this.type, this.id);
  const ItemRef.item(String id) : this(RefType.item, id);
  ItemRef.prayer(PrayerId p) : this(RefType.prayer, p.name);
  const ItemRef.season(String id) : this(RefType.season, id);
  const ItemRef.none() : this(RefType.none, '');

  String get key => '${type.name}:$id';

  static ItemRef parse(String key) {
    final i = key.indexOf(':');
    if (i < 0) throw FormatException('Bad ItemRef key', key);
    final type = RefType.values.asNameMap()[key.substring(0, i)];
    if (type == null) throw FormatException('Unknown ItemRef type', key);
    final id = key.substring(i + 1);
    if (type == RefType.prayer && !PrayerId.values.any((p) => p.name == id)) {
      throw FormatException('Unknown prayer id', key);
    }
    return ItemRef(type, id);
  }

  @override
  bool operator ==(Object other) =>
      other is ItemRef && other.type == type && other.id == id;
  @override
  int get hashCode => Object.hash(type, id);
  @override
  String toString() => key;
}

enum EventKind {
  done,
  partial,
  amountAdded,
  skipped,
  snoozed,
  acknowledged,
  madeUp,
  taken,
  doseSkipped,
  notSure,
  axiomOff,
  axiomHoursChanged,
  taskPicked,
  taskUnpicked,
  graduated,
  stepUpAccepted,
  stateStarted,
  stateEnded,
  wellbeingCheck,
  undo,

  /// One item occurrence moved on its Mizan day ("Just today"): payload
  /// `{'start': 'H:MM'}`, its new own time.
  moved,
}

/// [t] as a plain UTC `DateTime`: a `TZDateTime` (even in UTC) never equals
/// a decoded `DateTime`, so stored instants are always plain (R85).
DateTime plainUtc(DateTime t) =>
    DateTime.fromMicrosecondsSinceEpoch(t.microsecondsSinceEpoch, isUtc: true);

String occurrenceKey(ItemRef ref, CivilDate mizanDay, int index) =>
    '${ref.key}|${mizanDay.toIso()}|$index';

final class LogEvent {
  final String id;
  final DateTime occurredAtUtc;
  final CivilDate mizanDay;
  final HijriDate hijri;
  final String tzName;
  final ItemRef ref;
  final String? occurrenceKey;
  final EventKind kind;
  final double? amount;
  final Map<String, Object?> payload;

  LogEvent({
    required this.id,
    required DateTime occurredAtUtc,
    required this.mizanDay,
    required this.hijri,
    required this.tzName,
    required this.ref,
    this.occurrenceKey,
    required this.kind,
    this.amount,
    this.payload = const {},
  }) : occurredAtUtc = plainUtc(occurredAtUtc);

  factory LogEvent.fromJson(Map<String, Object?> j) => LogEvent(
    id: j['id'] as String,
    occurredAtUtc: DateTime.parse(j['occurredAtUtc'] as String),
    mizanDay: CivilDate.parse(j['mizanDay'] as String),
    hijri: HijriDate.parse(j['hijri'] as String),
    tzName: j['tzName'] as String,
    ref: ItemRef.parse(j['ref'] as String),
    occurrenceKey: j['occurrenceKey'] as String?,
    kind: EventKind.values.byName(j['kind'] as String),
    amount: (j['amount'] as num?)?.toDouble(),
    payload: Map<String, Object?>.from(j['payload'] as Map),
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'occurredAtUtc': occurredAtUtc.toIso8601String(),
    'mizanDay': mizanDay.toIso(),
    'hijri': hijri.toIso(),
    'tzName': tzName,
    'ref': ref.key,
    'occurrenceKey': occurrenceKey,
    'kind': kind.name,
    'amount': amount,
    'payload': payload,
  };

  @override
  bool operator ==(Object other) =>
      other is LogEvent &&
      other.id == id &&
      other.occurredAtUtc == occurredAtUtc &&
      other.mizanDay == mizanDay &&
      other.hijri == hijri &&
      other.tzName == tzName &&
      other.ref == ref &&
      other.occurrenceKey == occurrenceKey &&
      other.kind == kind &&
      other.amount == amount &&
      const DeepCollectionEquality().equals(other.payload, payload);

  @override
  int get hashCode => Object.hash(id, occurredAtUtc, ref, kind, amount);

  @override
  String toString() => 'LogEvent($id ${kind.name} ${ref.key} $occurredAtUtc)';
}

final _keyDay = RegExp(r'\|(\d{4}-\d{2}-\d{2})\|\d+$');

/// The Mizan day a prayer log [e] is for: a make-up's own day, from its
/// occurrence key (logged later, for the day it was missed); any other
/// log's, the day it was logged. A make-up without a key (older builds)
/// keeps the day it was logged (R21).
CivilDate prayerLogDay(LogEvent e) {
  final day = e.kind == EventKind.madeUp
      ? _keyDay.firstMatch(e.occurrenceKey ?? '')?.group(1)
      : null;
  return day == null ? e.mizanDay : CivilDate.parse(day);
}

/// The log with undone events (and the undos themselves) removed.
final class EffectiveEvents {
  final List<LogEvent> events;

  EffectiveEvents(List<LogEvent> all) : events = _resolve(all);

  static List<LogEvent> _resolve(List<LogEvent> all) {
    final sorted = [...all]
      ..sort((a, b) {
        final c = a.occurredAtUtc.compareTo(b.occurredAtUtc);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
    final cancelled = <String>{};
    final keep = <LogEvent>[];
    for (final e in sorted.reversed) {
      if (e.kind == EventKind.undo) {
        if (!cancelled.contains(e.id)) {
          final t = e.payload['eventId'];
          if (t is String) cancelled.add(t);
        }
      } else if (!cancelled.contains(e.id)) {
        keep.add(e);
      }
    }
    return keep.reversed.toList(growable: false);
  }

  // Built on first use; groupBy keeps each list in time order (R84).
  late final _byRef = groupBy(events, (LogEvent e) => e.ref);
  late final _byDay = groupBy(events, (LogEvent e) => e.mizanDay);
  late final _byOccurrence = groupBy(
    events.where((e) => e.occurrenceKey != null),
    (LogEvent e) => e.occurrenceKey!,
  );

  Iterable<LogEvent> forRef(ItemRef ref) => _byRef[ref] ?? const [];
  Iterable<LogEvent> onDay(CivilDate d) => _byDay[d] ?? const [];
  Iterable<LogEvent> forOccurrence(String key) =>
      _byOccurrence[key] ?? const [];
}
