import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/corrupt_data.dart';
import '../data/db/database.dart';
import '../data/repos/event_log.dart';
import '../data/repos/item_repository.dart';
import '../data/repos/settings_repository.dart';
import '../services/adhan_sounds.dart';
import '../services/backup_service.dart';
import '../services/flutter_notification_platform.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/widget_service.dart';
import 'clock.dart';
import 'day_context_loader.dart';
import 'event_cache.dart';
import 'now_controller.dart';
import 'notification_scheduler.dart';

/// No location saved yet: onboarding (plan 04) runs first.
class SetupRequired implements Exception {
  const SetupRequired();
  @override
  String toString() => 'SetupRequired: no location saved';
}

/// Missing setup and corrupt rows don't heal by retrying (and a retrying
/// provider reads as loading, hiding the error); a settings or data change
/// rebuilds anyway.
Duration? appRetry(int count, Object error) =>
    error is SetupRequired || error is CorruptDataException
    ? null
    : ProviderContainer.defaultRetry(count, error);

/// `mizan.sqlite`, resolved and prepared ([prepareDatabaseFile]) by boot.
final databaseFileProvider = Provider<File>(
  (ref) => throw UnimplementedError('override databaseFileProvider'),
);

/// The schema version boot prepares the file for (its `.bak-v<from>` copy);
/// a test bumps it along with [databaseProvider].
final schemaVersionProvider = Provider((ref) => mizanSchemaVersion);

/// Holds exports only: [BackupService.deleteAll] empties it.
final exportDirProvider = Provider<Directory>(
  (ref) => throw UnimplementedError('override exportDirProvider'),
);

/// Opens a connection to a database file; tests use a NativeDatabase.
final databaseExecutorProvider = Provider<QueryExecutor Function(File)>(
  (ref) => openDatabaseFile,
);

/// The live database. Invalidating it (after an import swapped the file)
/// closes this connection and opens the file afresh; everything built on it
/// rebuilds.
final databaseProvider = Provider<MizanDatabase>((ref) {
  final db = MizanDatabase(
    ref.watch(databaseExecutorProvider)(ref.watch(databaseFileProvider)),
  );
  ref.onDispose(db.close);
  return db;
});

final backupServiceProvider = Provider((ref) {
  final file = ref.watch(databaseFileProvider);
  return BackupService(
    db: () => ref.read(databaseProvider),
    dbFile: file,
    outDir: ref.watch(exportDirProvider),
    reopen: () async {
      await prepareDatabaseFile(file);
      ref.invalidate(databaseProvider);
    },
  );
});

// ponytail: the zone is cosmetic: the engine normalizes every instant to the
// location's zone (R79), and the Now queue converts `now` to it.
final clockProvider = Provider<Clock>((ref) => SystemClock(tz.UTC));

final itemRepositoryProvider = Provider(
  (ref) => ItemRepository(ref.watch(databaseProvider)),
);
final eventLogProvider = Provider(
  (ref) => EventLog(ref.watch(databaseProvider)),
);
final settingsRepositoryProvider = Provider(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

final locationServiceProvider = Provider((ref) => LocationService.device());

final contentProvider = FutureProvider((ref) => ContentBundle.load(rootBundle));

final itemsProvider = StreamProvider(
  (ref) => ref.watch(itemRepositoryProvider).watchAll(),
  retry: appRetry,
);

/// The complete effective history, kept current by [EventCache].
final eventsProvider = StreamProvider(
  (ref) => EventCache(ref.watch(eventLogProvider)).watch(),
  retry: appRetry,
);

/// In use while no prayer settings are saved, or the saved ones cannot be
/// read (Settings then asks for a review).
final fallbackPrayerSettings = PrayerSettings.defaults(
  method: CalcMethod.muslimWorldLeague,
);

/// The saved location and prayer settings; rebuilt on any settings write.
final dayClockProvider = FutureProvider<DayClock>((ref) async {
  final settings = ref.watch(settingsRepositoryProvider);
  final sub = settings.watch().listen((_) => ref.invalidateSelf());
  ref.onDispose(sub.cancel);
  final loc = await settings.location();
  if (loc == null) throw const SetupRequired();
  initEngineTimeZones();
  return DayClock(
    loc,
    await settings.prayerSettings() ?? fallbackPrayerSettings,
  );
}, retry: appRetry);

final dayContextLoaderProvider = FutureProvider<DayContextLoader>((ref) async {
  // Watch everything before the first await, so any change rebuilds this.
  final clock = ref.watch(dayClockProvider.future);
  final items = ref.watch(itemsProvider.future);
  final events = ref.watch(eventsProvider.future);
  final content = ref.watch(contentProvider.future);
  return DayContextLoader(
    clock: await clock,
    items: await items,
    events: await events,
    seasons: (await content).seasons,
  );
}, retry: appRetry);

/// The device's IANA time zone. Bootstrap calls [onResume] when the app
/// comes back (a border may have been crossed): the clock re-ticks, a
/// device-following saved location is refreshed, and the notifications are
/// rescheduled.
class DeviceTimeZone extends AsyncNotifier<String> {
  @override
  Future<String> build() async =>
      (await FlutterTimezone.getLocalTimezone()).identifier;

  void onResume() {
    ref.invalidateSelf();
    ref.read(clockProvider).poke();
    unawaited(
      ref
          .read(locationServiceProvider)
          .refreshOnResume(ref.read(settingsRepositoryProvider)),
    );
    unawaited(ref.read(notificationSchedulerProvider).runNow());
  }
}

final deviceTimeZoneProvider = AsyncNotifierProvider<DeviceTimeZone, String>(
  DeviceTimeZone.new,
);

final notificationPlatformProvider = Provider<NotificationPlatform>(
  (ref) => FlutterNotificationPlatform(),
);

/// The screen a tapped notification asked for, until the app opens it.
/// Outlives the service, which a database swap rebuilds.
final notificationOpensProvider = Provider((ref) {
  final v = ValueNotifier<String?>(null);
  ref.onDispose(v.dispose);
  return v;
});

final notificationServiceProvider = Provider((ref) {
  final s = NotificationService(
    platform: ref.watch(notificationPlatformProvider),
    settings: ref.watch(settingsRepositoryProvider),
    loadDay: () => ref.read(dayContextLoaderProvider.future),
    logActions: () => ref.read(logActionsProvider.future),
    copy: () async => (await ref.read(contentProvider.future)).copy,
    adhanSounds: () => ref.read(adhanSoundsProvider),
    opens: ref.watch(notificationOpensProvider),
  );
  ref.onDispose(s.dispose);
  return s;
});

final widgetPlatformProvider = Provider<WidgetPlatform>(
  (ref) => HomeWidgetPlatform(),
);

final widgetPublisherProvider = Provider(
  (ref) => WidgetPublisher(
    platform: ref.watch(widgetPlatformProvider),
    settings: ref.watch(settingsRepositoryProvider),
    loadDay: () => ref.read(dayContextLoaderProvider.future),
    clock: ref.watch(clockProvider),
  ),
);

/// Reschedules on start and on any items/events/settings change (the loader
/// rebuilds on all three); [DeviceTimeZone.onResume] runs it on resume.
/// Every run republishes the widgets.
final notificationSchedulerProvider = Provider((ref) {
  final s = NotificationScheduler(
    ref.watch(notificationServiceProvider),
    ref.watch(clockProvider),
    widgets: ref.watch(widgetPublisherProvider),
  );
  ref.onDispose(s.dispose);
  ref.listen(dayContextLoaderProvider, (_, _) => s.schedule());
  unawaited(s.runNow()); // start: init the plugin, then schedule
  return s;
});
