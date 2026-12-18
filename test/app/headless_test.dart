import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/day_context_loader.dart';
import 'package:mizan/app/headless.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/item_repository.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/services/background_service.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late tz.Location rz;
  setUpAll(() {
    initEngineTimeZones();
    rz = tz.getLocation('Asia/Riyadh');
  });

  /// [h]:00 in Riyadh, [day] days after 2026-12-14 (day 0).
  tz.TZDateTime at(int day, int h) => tz.TZDateTime(rz, 2026, 12, 14 + day, h);

  late Directory dir;
  late File file;
  late FakePlatform platform;
  late FakeClock clock;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('mizan_headless');
    file = File('${dir.path}/mizan.sqlite');
    platform = FakePlatform();
  });
  tearDown(() => dir.deleteSync(recursive: true));

  /// A location, prayer settings and a critical dose daily at [times].
  Future<void> seed(List<ClockRef> times) async {
    const from = CivilDate(2026, 12, 1);
    final db = MizanDatabase(NativeDatabase(file));
    await ItemRepository(db).create(
      Item(
        id: 'metformin',
        kind: ItemKind.intake,
        name: 'metformin',
        timings: [for (final t in times) FixedTiming(t)],
        repeat: const DailyRepeat(),
        startDate: from,
        critical: true,
      ),
      from,
    );
    final s = SettingsRepository(db);
    await s.saveLocation(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      cityLabel: 'Riyadh',
    );
    await s.savePrayerSettings(
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
    await db.close();
  }

  List<Override> fakes() => [
    databaseExecutorProvider.overrideWithValue(NativeDatabase.new),
    clockProvider.overrideWithValue(clock),
    notificationPlatformProvider.overrideWithValue(platform),
    widgetPlatformProvider.overrideWithValue(FakeWidgetPlatform()),
    contentProvider.overrideWithValue(
      const AsyncData(ContentBundle(seasons: SeasonPack([]), paths: {})),
    ),
  ];

  /// The day (0 = 2026-12-14) of each pending notification.
  Set<int> pendingDays() => {
    for (final n in platform.scheduled) tz.TZDateTime.from(n.at, rz).day - 14,
  };

  test('headless replan schedules the window', () async {
    clock = FakeClock(at(0, 20)); // today's dose is past
    await seed(const [ClockRef(8, 0)]);
    Future<void> replan() => runHeadless(
      (c) => c.read(notificationSchedulerProvider).runNow(),
      database: file,
      overrides: fakes(),
    );
    bool dosePending() => platform.scheduled.any(
      (n) => n.channel == NotificationChannel.critical && n.at == at(1, 8),
    );

    await replan();
    expect(dosePending(), isTrue);

    platform.scheduled.clear();
    await replan();
    expect(dosePending(), isTrue);
    // Windows refuses to delete a file that is still open.
    file.deleteSync();
  });

  test('replan after three days untouched', () async {
    clock = FakeClock(at(0, 10));
    await seed(const [ClockRef(8, 0), ClockRef(20, 0)]);
    await runHeadless(
      (c) => c.read(notificationSchedulerProvider).runNow(),
      database: file,
      overrides: fakes(),
    );
    expect(pendingDays(), {0, 1, 2});

    clock.set(at(3, 10));
    expect(
      await handleBackgroundTask(
        kReplanTask,
        database: file,
        overrides: fakes(),
      ),
      isTrue,
    );
    expect(pendingDays(), {3, 4, 5});
  });

  test('background task survives a failed boot', () async {
    clock = FakeClock(at(0, 10));
    final log = debugPrint; // the failure is logged: keep the output clean
    debugPrint = (_, {wrapWidth}) {};
    addTearDown(() => debugPrint = log);
    // Its folder is a file: the database cannot open.
    final blocker = File('${dir.path}/blocker')..writeAsStringSync('');
    expect(
      await handleBackgroundTask(
        kReplanTask,
        database: File('${blocker.path}/mizan.sqlite'),
        overrides: fakes(),
      ),
      isFalse,
    );
  });
}
