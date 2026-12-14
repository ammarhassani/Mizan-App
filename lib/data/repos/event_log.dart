import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../corrupt_data.dart';
import '../db/database.dart';
import '../ids.dart';

/// Append-only event log. Plain inserts only: REPLACE would delete the old
/// row and bypass the append-only trigger.
class EventLog {
  final MizanDatabase _db;
  EventLog(this._db);

  EventsCompanion _row(LogEvent e) => EventsCompanion.insert(
    id: e.id,
    occurredAtUtc: e.occurredAtUtc.microsecondsSinceEpoch,
    mizanDay: e.mizanDay.toIso(),
    hijri: e.hijri.toIso(),
    tzName: e.tzName,
    refKey: e.ref.key,
    occurrenceKey: Value(e.occurrenceKey),
    kind: e.kind.name,
    amount: Value(e.amount),
    payload: jsonEncode(e.payload),
  );

  LogEvent _event(EventRow r) => decodeRow('events', r.id, () => _decode(r));

  LogEvent _decode(EventRow r) => LogEvent(
    id: r.id,
    occurredAtUtc: DateTime.fromMicrosecondsSinceEpoch(
      r.occurredAtUtc,
      isUtc: true,
    ),
    mizanDay: CivilDate.parse(r.mizanDay),
    hijri: HijriDate.parse(r.hijri),
    tzName: r.tzName,
    ref: ItemRef.parse(r.refKey),
    occurrenceKey: r.occurrenceKey,
    kind: EventKind.values.byName(r.kind),
    amount: r.amount,
    payload: Map<String, Object?>.from(jsonDecode(r.payload) as Map),
  );

  Future<List<LogEvent>> _query(
    Expression<bool> Function($EventsTable t)? where,
  ) async {
    final q = _db.select(_db.events);
    if (where != null) q.where(where);
    q.orderBy([
      (t) => OrderingTerm.asc(t.occurredAtUtc),
      (t) => OrderingTerm.asc(t.id),
    ]);
    return (await q.get()).map(_event).toList();
  }

  Future<void> append(LogEvent e) => _db.into(_db.events).insert(_row(e));

  Future<void> appendAll(List<LogEvent> es) => _db.transaction(() async {
    for (final e in es) {
      await append(e);
    }
  });

  Future<List<LogEvent>> range(CivilDate from, CivilDate to) =>
      _query((t) => t.mizanDay.isBetweenValues(from.toIso(), to.toIso()));

  Future<List<LogEvent>> forRef(ItemRef ref, {CivilDate? from}) => _query(
    (t) =>
        t.refKey.equals(ref.key) &
        (from == null
            ? const Constant(true)
            : t.mizanDay.isBiggerOrEqualValue(from.toIso())),
  );

  Future<List<LogEvent>> all() => _query(null);

  /// `(rowid, event)` for rows with rowid >= [rowId], in rowid order. The log
  /// is append-only, so rows appended later have larger rowids.
  Future<List<(int, LogEvent)>> rowsFrom(int rowId) async {
    final t = _db.events, rid = t.rowId;
    final q = _db.select(t).addColumns([rid])
      ..where(rid.isBiggerOrEqualValue(rowId))
      ..orderBy([OrderingTerm.asc(rid)]);
    return [
      for (final r in await q.get()) (r.read(rid)!, _event(r.readTable(t))),
    ];
  }

  Future<int> count() => _db.events.count().getSingle();

  Stream<int> watchVersion() {
    var n = 0;
    return _db
        .tableUpdates(TableUpdateQuery.onTableName('events'))
        .map((_) => ++n);
  }

  Future<void> undo(
    String eventId, {
    required DayClock clock,
    required tz.TZDateTime at,
  }) async {
    final rows = await (_db.select(
      _db.events,
    )..where((t) => t.id.equals(eventId))).get();
    if (rows.isEmpty) throw ArgumentError.value(eventId, 'eventId', 'unknown');
    // Never at or before the target: ties sort by random id, and an undo
    // that sorts first cancels nothing.
    final after = rows.single.occurredAtUtc + 1;
    await append(
      clock.stamp(
        id: newEventId(),
        at: at.microsecondsSinceEpoch >= after
            ? at
            : tz.TZDateTime.fromMicrosecondsSinceEpoch(clock.loc.zone, after),
        ref: ItemRef.parse(rows.single.refKey),
        kind: EventKind.undo,
        payload: {'eventId': eventId},
      ),
    );
  }

  Future<void> deleteAll() => _db.delete(_db.events).go();
}
