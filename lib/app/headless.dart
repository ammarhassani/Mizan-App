import 'dart:io';
import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import 'bootstrap.dart';
import 'providers.dart';

/// Runs [body] on the app's services without screens: the background
/// replan, a widget tap. Its isolate may have nothing set up yet, so the
/// bindings and the Dart-side plugins come first. The database is closed
/// before this returns: the isolate may end right after.
Future<T> runHeadless<T>(
  Future<T> Function(ProviderContainer c) body, {
  File? database,
  List<Override> overrides = const [],
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  final services = await boot(
    database: database,
    overrides: overrides,
    headless: true,
  );
  final db = services.container.read(databaseProvider);
  try {
    return await body(services.container);
  } finally {
    services.dispose(); // its close is not awaited
    await db.close();
  }
}
