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
  late final AppLifecycleListener _lifecycle;

  MizanServices._(this.container) {
    // Riverpod pauses a provider that is only read: hold the scheduler (and
    // with it the plugin, cold-start actions and live rescheduling).
    container.listen(notificationSchedulerProvider, (_, _) {});
    _lifecycle = AppLifecycleListener(onResume: onResume);
  }

  /// Back in the foreground: time may have jumped and a border been crossed.
  /// Re-ticks the clock, refreshes a device-following location, reschedules.
  void onResume() => container.read(deviceTimeZoneProvider.notifier).onResume();

  void dispose() {
    _lifecycle.dispose();
    container.dispose();
  }
}

/// Prepares the database file and starts the services. Tests pass temp files
/// and fakes.
Future<MizanServices> boot({
  File? database,
  Directory? exports,
  List<Override> overrides = const [],
}) async {
  initEngineTimeZones();
  database ??= await defaultDatabaseFile();
  exports ??= await defaultExportDir();
  await exports.create(recursive: true);
  await prepareDatabaseFile(database);
  return MizanServices._(
    ProviderContainer(
      overrides: [
        databaseFileProvider.overrideWithValue(database),
        exportDirProvider.overrideWithValue(exports),
        ...overrides,
      ],
    ),
  );
}

/// `<app support>/mizan.sqlite`.
Future<File> defaultDatabaseFile() async =>
    File('${(await getApplicationSupportDirectory()).path}/mizan.sqlite');

/// `<temp>/exports`: exports only.
Future<Directory> defaultExportDir() async =>
    Directory('${(await getTemporaryDirectory()).path}/exports');
