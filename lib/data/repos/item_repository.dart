import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../corrupt_data.dart';
import '../db/database.dart';

/// Item definitions as append-only revisions (spec §7.3).
class ItemRepository {
  final MizanDatabase _db;
  ItemRepository(this._db);

  void _check(Item item) {
    final errors = item.validate();
    if (errors.isNotEmpty) throw ArgumentError(errors.join('; '));
  }

  Future<void> _append(Item item, CivilDate from, int revision) => _db
      .into(_db.itemRevisions)
      .insert(
        ItemRevisionsCompanion.insert(
          itemId: item.id,
          revision: revision,
          effectiveFrom: from.toIso(),
          json: jsonEncode(item.toJson()),
          createdAtUtc: DateTime.now().toUtc().microsecondsSinceEpoch,
        ),
      );

  Future<ItemRevisionRow?> _latestRow(String id) =>
      (_db.select(_db.itemRevisions)
            ..where((t) => t.itemId.equals(id))
            ..orderBy([(t) => OrderingTerm.desc(t.revision)])
            ..limit(1))
          .getSingleOrNull();

  /// The next revision number for an edit of [id] from [from]. An edit may
  /// not start before the latest revision: history orders revisions by date,
  /// so the latest would silently undo it. The same day is fine.
  Future<int> _nextRevision(String id, CivilDate from) async {
    final latest = await _latestRow(id);
    if (latest == null) throw ArgumentError.value(id, 'id', 'unknown item');
    final since = decodeRow(
      'item_revisions',
      '$id#${latest.revision}',
      () => CivilDate.parse(latest.effectiveFrom),
    );
    if (from.compareTo(since) < 0) {
      throw ArgumentError.value(
        from,
        'effectiveFrom',
        'before the latest revision (${latest.effectiveFrom})',
      );
    }
    return latest.revision + 1;
  }

  Future<void> create(Item item, CivilDate effectiveFrom) {
    _check(item);
    return _db.transaction(() async {
      if (await _latestRow(item.id) != null) {
        throw ArgumentError.value(item.id, 'item', 'already exists');
      }
      await _append(item, effectiveFrom, 1);
    });
  }

  Future<void> update(Item item, CivilDate effectiveFrom) {
    _check(item);
    return _db.transaction(
      () async => _append(
        item,
        effectiveFrom,
        await _nextRevision(item.id, effectiveFrom),
      ),
    );
  }

  Future<void> archive(String id, CivilDate effectiveFrom) =>
      _db.transaction(() async {
        final next = await _nextRevision(id, effectiveFrom);
        await _append(
          (await loadAll())[id]!.latest.copyWith(archived: true),
          effectiveFrom,
          next,
        );
      });

  Future<Map<String, ItemHistory>> loadAll() async {
    final rows = await (_db.select(
      _db.itemRevisions,
    )..orderBy([(t) => OrderingTerm.asc(t.revision)])).get();
    final byId = <String, List<ItemRevision>>{};
    for (final r in rows) {
      (byId[r.itemId] ??= []).add(
        decodeRow(
          'item_revisions',
          '${r.itemId}#${r.revision}',
          () => ItemRevision(
            CivilDate.parse(r.effectiveFrom),
            Item.fromJson((jsonDecode(r.json) as Map).cast<String, Object?>()),
          ),
        ),
      );
    }
    return {for (final e in byId.entries) e.key: ItemHistory(e.key, e.value)};
  }

  Stream<Map<String, ItemHistory>> watchAll() => _db
      .tableUpdates(TableUpdateQuery.onTableName('item_revisions'))
      .asyncMap((_) => loadAll())
      .startWithFuture(loadAll());
}

extension<T> on Stream<T> {
  Stream<T> startWithFuture(Future<T> first) async* {
    yield await first;
    yield* this;
  }
}
