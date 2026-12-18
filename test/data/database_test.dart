import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/data/db/database.dart';

void main() {
  // Intentional: the on-disk tests open a second MizanDatabase (reopen) while
  // the per-test in-memory one is open; they use different executors. This mutates a global drift option
  // and never resets it: safe only because flutter test runs each file in its
  // own isolate; don't move it into a shared helper.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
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

  test('trigger and indexes are listed', () async {
    final rows = await db
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type IN ('trigger','index')",
        )
        .get();
    final names = rows.map((r) => r.read<String>('name')).toSet();
    expect(
      names,
      containsAll([
        'events_no_update',
        'events_day',
        'events_ref_day',
        'events_occurrence',
      ]),
    );
  });

  group('on disk', () {
    late Directory dir;
    late File file;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('mizan_disk');
      file = File('${dir.path}/mizan.sqlite');
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test('readUserVersion reads the pragma', () {
      final c = sqlite.sqlite3.open(file.path)
        ..execute('PRAGMA user_version=3');
      c.close();
      expect(readUserVersion(file), 3);
    });

    test('a committed migration records its version with it', () async {
      final d = MizanDatabase(NativeDatabase(file));
      await d.customSelect('SELECT 1').get(); // creates v1
      await d.close();
      // The open dies after the migration committed, before drift records
      // the version (here: the trigger has no events table to go on).
      late final MizanDatabase v2;
      v2 = MizanDatabase.forTesting(
        NativeDatabase(file),
        schemaVersion: 2,
        onUpgrade: (m, from, to) =>
            v2.customStatement('ALTER TABLE events RENAME TO events_v2'),
      );
      await expectLater(v2.customSelect('SELECT 1').get(), throwsA(anything));
      await v2.close();
      // The next open must not run the migration again.
      expect(readUserVersion(file), 2);
    });

    test('reopen restores a missing trigger', () async {
      var d = MizanDatabase.forTesting(NativeDatabase(file));
      await d.customStatement('DROP TRIGGER events_no_update');
      await d.close();
      d = MizanDatabase.forTesting(NativeDatabase(file));
      await d.customStatement(
        "INSERT INTO events (id, occurred_at_utc, mizan_day, hijri, tz_name, "
        "ref_key, kind, payload) VALUES ('e1', 1, 'd', 'h', 'UTC', 'r', 'k', '{}')",
      );
      await expectLater(
        d.customStatement("UPDATE events SET kind='x'"),
        throwsA(predicate((e) => e.toString().contains('append-only'))),
      );
      await d.close();
    });
  });

  test('a write waits for another connection\'s write, then succeeds', () async {
    // The app, the background replan and a widget tap each open the file,
    // each connection on its own isolate with openDatabaseFile's setup
    // (which itself needs path_provider, so not here).
    final dir = Directory.systemTemp.createTempSync('mizan_busy');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/mizan.sqlite');
    MizanDatabase open() => MizanDatabase(
      NativeDatabase.createInBackground(file, setup: configureConnection),
    );
    final a = open(), b = open();
    addTearDown(() async {
      await a.close();
      await b.close();
    });
    Future<void> insert(MizanDatabase d, String id) => d.customStatement(
      "INSERT INTO events (id, occurred_at_utc, mizan_day, hijri, tz_name, "
      "ref_key, kind, payload) VALUES ('$id', 1, '2026-12-14', '1448-06-03', "
      "'UTC', 'r', 'done', '{}')",
    );
    await a.customSelect('SELECT 1').get(); // creates the schema
    await b.customSelect('SELECT 1').get();

    final held = Completer<void>();
    final aWrites = a.transaction(() async {
      await insert(a, 'from-a');
      held.complete();
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await held.future; // a holds the write lock
    await insert(b, 'from-b');
    await aWrites;
    expect(
      {for (final e in await b.select(b.events).get()) e.id},
      {'from-a', 'from-b'},
    );
  });
}
