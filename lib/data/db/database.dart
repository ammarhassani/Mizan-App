import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;
import 'package:sqlite3/sqlite3.dart' as sqlite;

part 'database.g.dart';

/// Item definitions, one row per revision; `json` is the engine's Item.toJson.
@DataClassName("ItemRevisionRow")
class ItemRevisions extends Table {
  TextColumn get itemId => text()();
  IntColumn get revision => integer()();
  TextColumn get effectiveFrom => text()(); // ISO Mizan day
  TextColumn get json => text()();
  IntColumn get createdAtUtc => integer()();

  @override
  Set<Column> get primaryKey => {itemId, revision};
}

/// Append-only log. `occurredAtUtc` is microseconds since epoch (lossless).
@TableIndex(name: 'events_day', columns: {#mizanDay})
@TableIndex(name: 'events_ref_day', columns: {#refKey, #mizanDay})
@TableIndex(name: 'events_occurrence', columns: {#occurrenceKey})
@DataClassName("EventRow")
class Events extends Table {
  TextColumn get id => text()();
  IntColumn get occurredAtUtc => integer()();
  TextColumn get mizanDay => text()();
  TextColumn get hijri => text()();
  TextColumn get tzName => text()();
  TextColumn get refKey => text()();
  TextColumn get occurrenceKey => text().nullable()();
  TextColumn get kind => text()();
  RealColumn get amount => real().nullable()();
  TextColumn get payload => text()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName("PathEnrollmentRow")
class PathEnrollments extends Table {
  TextColumn get itemId => text()();
  TextColumn get pathId => text()();
  IntColumn get contentVersion => integer()();
  RealColumn get floor => real()();
  TextColumn get startedOn => text()();

  @override
  Set<Column> get primaryKey => {itemId};
}

@DataClassName("SettingRow")
class SettingsKv extends Table {
  TextColumn get key => text()();
  TextColumn get json => text()();

  @override
  Set<Column> get primaryKey => {key};
}

const mizanSchemaVersion = 1; // MizanDatabase opens at this version

@DriftDatabase(tables: [ItemRevisions, Events, PathEnrollments, SettingsKv])
class MizanDatabase extends _$MizanDatabase {
  MizanDatabase(super.e) : schemaVersion = mizanSchemaVersion, _upgrade = null;

  /// [schemaVersion] and [onUpgrade]: a test's schema bump.
  MizanDatabase.forTesting(
    super.e, {
    this.schemaVersion = mizanSchemaVersion,
    OnUpgrade? onUpgrade,
  }) : _upgrade = onUpgrade;

  /// Opens a database on an explicit executor (e.g. an import temp file).
  MizanDatabase.at(super.e)
    : schemaVersion = mizanSchemaVersion,
      _upgrade = null;

  @override
  final int schemaVersion;

  /// The migration steps; none yet (version 1).
  final OnUpgrade? _upgrade;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    // One transaction: a migration that fails half-way leaves the file as it
    // was (boot has copied it to `.bak-v<from>` too). It records the new
    // version itself, so a crash before drift does cannot run it twice.
    // PRAGMAs such as foreign_keys cannot change inside it.
    onUpgrade: (m, from, to) => transaction(() async {
      final up = _upgrade;
      if (up == null) throw UnsupportedError('no migration $from to $to');
      await up(m, from, to);
      await customStatement('PRAGMA user_version = $to');
    }),
    // Runs after create/upgrade on every open, so a rebuilt events table
    // can never lose the trigger.
    beforeOpen: (_) => _ensureAppendOnlyTrigger(),
  );

  Future<void> _ensureAppendOnlyTrigger() => customStatement(
    'CREATE TRIGGER IF NOT EXISTS events_no_update BEFORE UPDATE ON events '
    "BEGIN SELECT RAISE(ABORT, 'events are append-only'); END;",
  );
}

/// Copies [db] to a sibling `<name>.bak-v<from>` before a migration.
/// Does nothing for a brand-new file (`from == 0`) or when not upgrading.
Future<void> backupBeforeMigration(File db, int from, int to) async {
  if (from == 0 || from >= to) return;
  await db.copy('${db.path}.bak-v$from');
}

/// Reads `PRAGMA user_version` of an existing sqlite file.
int readUserVersion(File db) {
  final conn = sqlite.sqlite3.open(db.path, mode: sqlite.OpenMode.readOnly);
  try {
    configureConnection(conn); // a headless boot may meet the app's commit
    return conn.select('PRAGMA user_version').first.values.first as int;
  } finally {
    conn.close();
  }
}

/// Finishes a crashed import: if [db] is gone but `<db>.pre-import` exists,
/// the swap died between its two renames, so put the old database back.
Future<void> restorePreImportIfMissing(File db) async {
  final pre = File('${db.path}.pre-import');
  if (!db.existsSync() && pre.existsSync()) await pre.rename(db.path);
}

/// Gets the database file ready to open, at boot and again before reopening
/// after an import: finishes a crashed import, drops an abandoned import
/// temp file, and backs the file up if its schema is about to be migrated.
Future<void> prepareDatabaseFile(
  File file, {
  int schemaVersion = mizanSchemaVersion,
}) async {
  await restorePreImportIfMissing(file);
  // An abandoned import, and its journal if it died while writing.
  for (final s in ['', '-journal']) {
    final tmp = File('${file.path}.import-tmp$s');
    if (tmp.existsSync()) tmp.deleteSync();
  }
  if (file.existsSync()) {
    await backupBeforeMigration(file, readUserVersion(file), schemaVersion);
  }
}

/// Run on every connection to the file. The app, the background replan and
/// a widget tap each open it from their own isolate: a connection meeting
/// another's lock waits up to 5 s instead of failing at once ("database is
/// locked") and losing its write.
void configureConnection(CommonDatabase db) =>
    db.execute('PRAGMA busy_timeout = 5000');

/// A connection to [file] on drift's background isolate, opened on the first
/// query.
QueryExecutor openDatabaseFile(File file) => driftDatabase(
  name: 'mizan',
  native: DriftNativeOptions(
    databasePath: () async => file.path,
    setup: configureConnection,
  ),
);
