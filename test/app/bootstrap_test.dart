import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/bootstrap.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/providers.dart';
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
}
