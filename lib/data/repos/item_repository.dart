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

  Future<int?> _maxRevision(String id) async {
    final m = _db.itemRevisions.revision.max();
    final q = _db.selectOnly(_db.itemRevisions)
      ..addColumns([m])
      ..where(_db.itemRevisions.itemId.equals(id));
    return (await q.getSingle()).read(m);
  }

  Future<void> create(Item item, CivilDate effectiveFrom) {
    _check(item);
    return _db.transaction(() async {
      if (await _maxRevision(item.id) != null) {
        throw ArgumentError.value(item.id, 'item', 'already exists');
      }
      await _append(item, effectiveFrom, 1);
    });
  }

  Future<void> update(Item item, CivilDate effectiveFrom) {
    _check(item);
    return _db.transaction(() async {
      final max = await _maxRevision(item.id);
      if (max == null) {
        throw ArgumentError.value(item.id, 'item', 'unknown item');
      }
      await _append(item, effectiveFrom, max + 1);
    });
  }

  Future<void> archive(String id, CivilDate effectiveFrom) =>
      _db.transaction(() async {
        final h = (await loadAll())[id];
        if (h == null) throw ArgumentError.value(id, 'id', 'unknown item');
        await _append(
          h.latest.copyWith(archived: true),
          effectiveFrom,
          (await _maxRevision(id))! + 1,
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
