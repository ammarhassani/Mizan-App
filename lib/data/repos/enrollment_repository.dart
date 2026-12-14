import 'package:mizan_engine/mizan_engine.dart';

import '../db/database.dart';

class EnrollmentRepository {
  final MizanDatabase _db;
  EnrollmentRepository(this._db);

  /// One enrollment per item; re-enrolling replaces it (not the events table).
  Future<void> enroll(PathEnrollment e) => _db
      .into(_db.pathEnrollments)
      .insertOnConflictUpdate(
        PathEnrollmentsCompanion.insert(
          itemId: e.itemId,
          pathId: e.pathId,
          contentVersion: e.contentVersion,
          floor: e.floor,
          startedOn: e.startedOn.toIso(),
        ),
      );

  Future<Map<String, PathEnrollment>> all() async =>
      _byItem(await _db.select(_db.pathEnrollments).get());

  /// Every enrollment by item id, again after each change.
  Stream<Map<String, PathEnrollment>> watchAll() =>
      _db.select(_db.pathEnrollments).watch().map(_byItem);

  static Map<String, PathEnrollment> _byItem(List<PathEnrollmentRow> rows) => {
    for (final r in rows)
      r.itemId: PathEnrollment(
        itemId: r.itemId,
        pathId: r.pathId,
        contentVersion: r.contentVersion,
        floor: r.floor,
        startedOn: CivilDate.parse(r.startedOn),
      ),
  };
}
