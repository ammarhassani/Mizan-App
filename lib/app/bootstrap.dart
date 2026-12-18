import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:mizan_engine/mizan_engine.dart';
import 'package:path_provider/path_provider.dart';

import '../data/db/database.dart';
import 'providers.dart';

/// The app's services, running with or without screens: the notification
/// scheduler for the app's lifetime, and the resume hook.
class MizanServices {
  final ProviderContainer container;
  late final AppLifecycleListener? _lifecycle;

  MizanServices._(this.container, {required bool lifecycle}) {
    // Riverpod pauses a provider that is only read: hold the scheduler (and
    // with it the plugin, cold-start actions and live rescheduling).
    container.listen(notificationSchedulerProvider, (_, _) {});
    _lifecycle = lifecycle ? AppLifecycleListener(onResume: onResume) : null;
  }

  /// Back in the foreground: another isolate (a widget tap, the background
  /// replan) may have written, and drift hears only this connection's
  /// writes, so the tables are re-read. Time may have jumped and a border
  /// been crossed: re-ticks the clock, refreshes a device-following
  /// location, reschedules.
  void onResume() {
    final db = container.read(databaseProvider);
    db.markTablesUpdated([db.itemRevisions, db.events, db.settingsKv]);
    container.read(deviceTimeZoneProvider.notifier).onResume();
  }

  void dispose() {
    _lifecycle?.dispose();
    container.dispose();
  }
}

/// Prepares the database file and starts the services. Tests pass temp files
/// and fakes. [headless] (no screens): no lifecycle listener, no export
/// directory, and the database is opened before the services start, so a
/// file that will not open fails the boot (there is no recovery screen).
///
/// Only the app's own boot recovers a crashed import (R12). A headless boot
/// fails, to run again later, while an import is under way or the file is
/// missing: it must not delete the import's temp file, put the pre-import
/// copy back between the import's renames, or create an empty database that
/// stops the app's next boot from restoring that copy.
// ponytail: checked, then opened: an import starting in between still races
// (a tiny window, no longer the whole run); a no-create open would close it.
Future<MizanServices> boot({
  File? database,
  Directory? exports,
  List<Override> overrides = const [],
  bool headless = false,
}) async {
  initEngineTimeZones();
  database ??= await defaultDatabaseFile();
  if (!headless) {
    exports ??= await defaultExportDir();
    await exports.create(recursive: true);
  }
  final container = ProviderContainer(
    overrides: [
      databaseFileProvider.overrideWithValue(database),
      if (exports != null) exportDirProvider.overrideWithValue(exports),
      ...overrides,
    ],
  );
  try {
    final version = container.read(schemaVersionProvider);
    if (headless) {
      if (!database.existsSync() ||
          File('${database.path}.import-tmp').existsSync()) {
        throw StateError('database missing or an import under way');
      }
      await backupBeforeMigration(database, readUserVersion(database), version);
      await container.read(databaseProvider).doWhenOpened((_) {});
    } else {
      await prepareDatabaseFile(database, schemaVersion: version);
    }
  } catch (_) {
    container.dispose();
    rethrow;
  }
  return MizanServices._(container, lifecycle: !headless);
}

/// `<app support>/mizan.sqlite`.
Future<File> defaultDatabaseFile() async =>
    File('${(await getApplicationSupportDirectory()).path}/mizan.sqlite');

/// `<temp>/exports`: exports only.
Future<Directory> defaultExportDir() async =>
    Directory('${(await getTemporaryDirectory()).path}/exports');
