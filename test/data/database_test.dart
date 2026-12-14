import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/data/db/database.dart';

void main() {
  late MizanDatabase db;
  setUp(() => db = MizanDatabase.forTesting(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> insertEvent() => db.customStatement(
    "INSERT INTO events (id, occurred_at_utc, mizan_day, hijri, tz_name, "
    "ref_key, kind, payload) VALUES ('e1', 1, '2026-12-14', '1448-06-03', "
    "'UTC', 'r', 'done', '{}')",
  );

  test('schema version constant matches', () {
    expect(db.schemaVersion, mizanSchemaVersion);
  });

  test('tables exist', () async {
    final rows = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type='table'")
        .get();
    final names = rows.map((r) => r.read<String>('name')).toSet();
    expect(
      names,
      containsAll([
        'item_revisions',
        'events',
        'path_enrollments',
        'settings_kv',
      ]),
    );
  });

  test('inserting an event works', () async {
    await insertEvent();
    expect((await db.select(db.events).get()).single.id, 'e1');
  });

  test('events are append-only', () async {
    await insertEvent();
    await expectLater(
      db.customStatement("UPDATE events SET kind='x'"),
      throwsA(
        predicate((e) => e.toString().contains('events are append-only')),
      ),
    );
  });

  group('backupBeforeMigration', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('mizan_bak'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('copies when from < to', () async {
      final f = File('${dir.path}/mizan.sqlite')..writeAsStringSync('data');
      await backupBeforeMigration(f, 1, 2);
      final bak = File('${dir.path}/mizan.sqlite.bak-v1');
      expect(bak.readAsStringSync(), 'data');
    });

    test('nothing when equal or brand-new', () async {
      final f = File('${dir.path}/mizan.sqlite')..writeAsStringSync('data');
      await backupBeforeMigration(f, 2, 2);
      await backupBeforeMigration(f, 0, 2);
      expect(dir.listSync().length, 1);
    });
  });
}
