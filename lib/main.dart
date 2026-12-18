import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:home_widget/home_widget.dart' show HomeWidget;
import 'package:workmanager/workmanager.dart';

import 'services/background_service.dart';
import 'services/widget_actions.dart';
import 'services/widget_service.dart' show kWidgetAppGroup;
import 'ui/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(_replanInBackground());
  unawaited(_widgetTaps());
  await launch(runApp);
}

/// Keeps the notifications fresh while the app stays closed. `keep`: a job
/// already registered runs on, its timing intact. The first run waits a
/// period: the app replans as it starts. Never blocks the launch.
Future<void> _replanInBackground() async {
  // ponytail: Android only for now. On iOS no BGTaskScheduler launch
  // handler is registered yet, and a task firing without one crashes the
  // app; plan 06 Task 14 registers it in AppDelegate and enables iOS here.
  if (defaultTargetPlatform != TargetPlatform.android) return;
  try {
    await Workmanager().initialize(callbackDispatcher);
    await Workmanager().registerPeriodicTask(
      kReplanTask,
      kReplanTask,
      frequency: kReplanEvery,
      initialDelay: kReplanEvery,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(networkType: NetworkType.notRequired),
    );
  } catch (e) {
    debugPrint('Mizan background replan unavailable: $e');
  }
}

/// A widget's Done or quick-add reaches [widgetCallback] in the background.
/// Never blocks or stops the launch (before iOS 17 widgets are not
/// interactive, and registering throws).
Future<void> _widgetTaps() async {
  try {
    await HomeWidget.registerInteractivityCallback(
      widgetCallback,
      appGroupId: kWidgetAppGroup,
    );
  } catch (e) {
    debugPrint('Mizan widget taps unavailable: $e');
  }
}
