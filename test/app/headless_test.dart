import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/bootstrap.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/day_context_loader.dart';
import 'package:mizan/app/headless.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/item_repository.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/services/background_service.dart';
import 'package:mizan/services/widget_actions.dart';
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

  group(
    'only the app recovers the file (R12): the replan and a widget tap',
    () {
      setUp(() {
        clock = FakeClock(at(0, 10));
        final log = debugPrint; // a skipped run is logged
        debugPrint = (_, {wrapWidth}) {};
        addTearDown(() => debugPrint = log);
      });

      /// Each file in the folder, with its bytes.
      Map<String, List<int>> files() => {
        for (final f in dir.listSync().whereType<File>())
          f.uri.pathSegments.last: f.readAsBytesSync(),
      };

      /// A background replan, then a widget tap: whether the replan ran.
      Future<bool> background() async {
        final ran = await handleBackgroundTask(
          kReplanTask,
          database: file,
          overrides: fakes(),
        );
        await widgetCallback(
          Uri.parse('mizan://widget/add?item=water&amount=1&day=2026-12-14'),
          database: file,
          overrides: fakes(),
        );
        return ran;
      }

      test('headless waits out an import', () async {
        await seed(const [ClockRef(20, 0)]);
        File('${file.path}.import-tmp').writeAsStringSync('half an import');
        final before = files();
        expect(await background(), isFalse);
        expect(files(), before);
        expect(platform.initCalls, 0);
      });

      test('headless after a crashed import', () async {
        await seed(const [ClockRef(20, 0)]);
        file.renameSync('${file.path}.pre-import'); // died between the renames
        final before = files();
        expect(await background(), isFalse);
        expect(files(), before);
        expect(platform.initCalls, 0);

        // The next app boot puts the old data back.
        final app = await boot(
          database: file,
          exports: Directory('${dir.path}/exports'),
          overrides: fakes(),
        );
        final db = app.container.read(databaseProvider);
        try {
          expect((await ItemRepository(db).loadAll()).keys, ['metformin']);
          // It replans from the old data; settled before the file closes.
          await app.container.read(notificationSchedulerProvider).runNow();
          expect(platform.scheduled, isNotEmpty);
        } finally {
          app.dispose();
          await db.close();
        }
      });

      test('headless leaves a migration to the app', () async {
        await seed(const [ClockRef(20, 0)]);
        final before = files();
        // Updated to a v2 app: its own boot migrates, never a background
        // run racing it.
        final v2 = [
          ...fakes(),
          schemaVersionProvider.overrideWithValue(2),
          databaseProvider.overrideWith((ref) {
            final db = MizanDatabase.forTesting(
              NativeDatabase(ref.watch(databaseFileProvider)),
              schemaVersion: 2,
              onUpgrade: (m, from, to) async {},
            );
            ref.onDispose(db.close);
            return db;
          }),
        ];
        expect(
          await handleBackgroundTask(
            kReplanTask,
            database: file,
            overrides: v2,
          ),
          isFalse,
        );
        await widgetCallback(
          Uri.parse('mizan://widget/add?item=water&amount=1&day=2026-12-14'),
          database: file,
          overrides: v2,
        );
        expect(files(), before); // no .bak-v1; still version 1
        expect(platform.initCalls, 0);
      });

      test('headless with no database', () async {
        expect(await background(), isFalse);
        expect(dir.listSync(), isEmpty);
      });

      test(
        'a finished import keeps .pre-import (P33): headless still runs',
        () async {
          await seed(const [ClockRef(20, 0)]);
          File('${file.path}.pre-import').writeAsStringSync('the data before');
          expect(await background(), isTrue);
          expect(platform.scheduled, isNotEmpty);
        },
      );
    },
  );

  test('background task survives a failed boot', () async {
    clock = FakeClock(at(0, 10));
    final log = debugPrint; // the failure is logged: keep the output clean
    debugPrint = (_, {wrapWidth}) {};
    addTearDown(() => debugPrint = log);
    // There, but not a database: it cannot open, and is left as it was.
    final junk = [for (var i = 0; i < 4096; i++) (i * 31 + 7) % 256];
    file.writeAsBytesSync(junk);
    expect(
      await handleBackgroundTask(
        kReplanTask,
        database: file,
        overrides: fakes(),
      ),
      isFalse,
    );
    expect(file.readAsBytesSync(), junk);
    expect(dir.listSync(), hasLength(1));
  });
}
