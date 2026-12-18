@Tags(['perf'])
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/event_log.dart';
import 'package:mizan/data/repos/item_repository.dart';

import '../../packages/engine/test/perf/perf_fixture.dart';

/// The on-disk size of the two-year dataset against Android's 25 MB Auto
/// Backup limit (Docs/app/PERFORMANCE.md).
void main() {
  test('two-year dataset database size', () async {
    final data = PerfData.build();
    final dir = Directory.systemTemp.createTempSync('mizan_perf');
    addTearDown(() => dir.deleteSync(recursive: true));
    final f = File('${dir.path}/mizan.db');
    final db = MizanDatabase.forTesting(NativeDatabase(f));
    final repo = ItemRepository(db);
    for (final h in data.items.values) {
      await repo.create(h.latest, h.latest.startDate);
    }
    await EventLog(db).appendAll(data.events);
    await db.customStatement('PRAGMA wal_checkpoint(TRUNCATE)');
    await db.close();
    // ignore: avoid_print
    print('database: ${data.events.length} events, ${f.lengthSync()} bytes');
    expect(f.lengthSync(), lessThan(25 * 1000 * 1000));
  });
}
