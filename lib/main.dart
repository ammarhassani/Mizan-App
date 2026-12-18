import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import 'services/background_service.dart';
import 'ui/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(_replanInBackground());
  await launch(runApp);
}

/// Keeps the notifications fresh while the app stays closed. `keep`: a job
/// already registered runs on, its timing intact. Never blocks the launch.
Future<void> _replanInBackground() async {
  try {
    await Workmanager().initialize(callbackDispatcher);
    await Workmanager().registerPeriodicTask(
      kReplanTask,
      kReplanTask,
      frequency: kReplanEvery,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      constraints: Constraints(networkType: NetworkType.notRequired),
    );
  } catch (e) {
    debugPrint('Mizan background replan unavailable: $e');
  }
}
