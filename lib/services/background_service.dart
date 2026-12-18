import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:workmanager/workmanager.dart';

import '../app/headless.dart';
import '../app/providers.dart';

/// The periodic job that keeps the notification window filled while the
/// app stays closed (the window is about 48 hours).
const kReplanTask = 'mizan.replan';

// ponytail: tunable, but `keep` leaves an installed job on its old period.
const kReplanEvery = Duration(hours: 3);

/// The background isolate's entry point (Workmanager).
@pragma('vm:entry-point')
void callbackDispatcher() =>
    Workmanager().executeTask((task, _) => handleBackgroundTask(task));

/// Replans the notifications. Every task replans: it is the only one, and
/// iOS may also deliver its own fetch task. True when done; false (retry
/// later) when the services could not start. Never throws. [database] and
/// [overrides] are for tests.
Future<bool> handleBackgroundTask(
  String task, {
  File? database,
  List<Override> overrides = const [],
}) async {
  try {
    await runHeadless(
      (c) => c.read(notificationSchedulerProvider).runNow(),
      database: database,
      overrides: overrides,
    );
    return true;
  } catch (e, st) {
    debugPrint('Mizan background task $task failed: $e\n$st');
    return false;
  }
}
