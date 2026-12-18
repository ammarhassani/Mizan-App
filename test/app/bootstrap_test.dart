import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/bootstrap.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/event_log.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../fakes.dart';

class _Zone extends DeviceTimeZone {
  @override
  Future<String> build() async => 'Asia/Riyadh';
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  test('boot starts the scheduler (init + a run); a resume pokes the clock '
      'and runs it again', () async {
    final dir = Directory.systemTemp.createTempSync('mizan_boot');
    final platform = FakePlatform();
    initEngineTimeZones();
    final clock = FakeClock(tz.TZDateTime.utc(2026, 12, 14, 6));
    var pokes = 0;
    final ticks = clock.ticks.listen((_) => pokes++);
    final app = await boot(
      database: File('${dir.path}/mizan.sqlite'),
      exports: Directory('${dir.path}/exports'),
      overrides: [
        databaseExecutorProvider.overrideWithValue(NativeDatabase.new),
        clockProvider.overrideWithValue(clock),
        notificationPlatformProvider.overrideWithValue(platform),
        widgetPlatformProvider.overrideWithValue(FakeWidgetPlatform()),
        deviceTimeZoneProvider.overrideWith(_Zone.new),
      ],
    );
    addTearDown(() async {
      await ticks.cancel();
      await app.container.read(databaseProvider).close();
      app.dispose();
      dir.deleteSync(recursive: true);
    });

    // No location yet: the run cancels everything.
    await eventually(() => platform.cancels > 0 ? true : null);
    expect(platform.initCalls, 1);
    expect(Directory('${dir.path}/exports').existsSync(), isTrue);
    // The loader settling (SetupRequired) queues one debounced run (2 s);
    // let it pass, so only the resume can run the scheduler again.
    await eventually(() => platform.cancels > 1 ? true : null);

    final runs = platform.cancels;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await eventually(() => platform.cancels > runs ? true : null);
    expect(pokes, 1);
    expect(platform.initCalls, 1);
  });

  test('resume re-reads writes from another connection', () async {
    final dir = Directory.systemTemp.createTempSync('mizan_resume');
    final file = File('${dir.path}/mizan.sqlite');
    initEngineTimeZones();
    final at = tz.TZDateTime(tz.getLocation('Asia/Riyadh'), 2026, 12, 14, 8);
    final app = await boot(
      database: file,
      exports: Directory('${dir.path}/exports'),
      overrides: [
        databaseExecutorProvider.overrideWithValue(NativeDatabase.new),
        clockProvider.overrideWithValue(FakeClock(at)),
        notificationPlatformProvider.overrideWithValue(FakePlatform()),
        widgetPlatformProvider.overrideWithValue(FakeWidgetPlatform()),
        deviceTimeZoneProvider.overrideWith(_Zone.new),
      ],
    );
    // A widget tap or the background run, in another isolate.
    final other = MizanDatabase(NativeDatabase(file));
    addTearDown(() async {
      await other.close();
      await app.container.read(databaseProvider).close();
      app.dispose();
      dir.deleteSync(recursive: true);
    });
    var seen = -1;
    app.container.listen(eventsProvider, (_, v) {
      if (v case AsyncData(:final value)) seen = value.events.length;
    }, fireImmediately: true);
    await eventually(() => seen == 0 ? true : null);

    final clock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
    await EventLog(other).append(
      clock.stamp(
        id: 'tap',
        at: at,
        ref: const ItemRef.item('metformin'),
        kind: EventKind.taken,
      ),
    );
    // Drift hears only its own connection's writes.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(seen, 0);

    app.onResume();
    await eventually(() => seen == 1 ? true : null);
  });

  test('a resume re-reads the events only: the day clock stays', () async {
    final dir = Directory.systemTemp.createTempSync('mizan_resume_clock');
    final file = File('${dir.path}/mizan.sqlite');
    initEngineTimeZones();
    final at = tz.TZDateTime(tz.getLocation('Asia/Riyadh'), 2026, 12, 14, 8);
    final app = await boot(
      database: file,
      exports: Directory('${dir.path}/exports'),
      overrides: [
        databaseExecutorProvider.overrideWithValue(NativeDatabase.new),
        clockProvider.overrideWithValue(FakeClock(at)),
        notificationPlatformProvider.overrideWithValue(FakePlatform()),
        widgetPlatformProvider.overrideWithValue(FakeWidgetPlatform()),
        deviceTimeZoneProvider.overrideWith(_Zone.new),
      ],
    );
    final other = MizanDatabase(NativeDatabase(file));
    addTearDown(() async {
      await other.close();
      await app.container.read(databaseProvider).close();
      app.dispose();
      dir.deleteSync(recursive: true);
    });
    final clock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
    await app.container
        .read(settingsRepositoryProvider)
        .saveLocation(clock.loc, cityLabel: 'Riyadh');
    final clocks = <DayClock>{};
    app.container.listen(dayClockProvider, (_, v) {
      if (v case AsyncData(:final value)) clocks.add(value);
    }, fireImmediately: true);
    var seen = -1;
    app.container.listen(eventsProvider, (_, v) {
      if (v case AsyncData(:final value)) seen = value.events.length;
    }, fireImmediately: true);
    await eventually(() => clocks.isNotEmpty && seen == 0 ? true : null);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final built = clocks.length;

    // A widget tap, in another isolate.
    await EventLog(other).append(
      clock.stamp(
        id: 'tap',
        at: at,
        ref: const ItemRef.item('walk'),
        kind: EventKind.done,
      ),
    );
    app.onResume();
    await eventually(() => seen == 1 ? true : null);
    // A settings re-read would have rebuilt it by now: cold caches and a
    // second scheduler run.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(clocks, hasLength(built));
  });
}
