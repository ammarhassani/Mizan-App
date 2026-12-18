import 'dart:convert';
import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:home_widget/home_widget.dart';
import 'package:timezone/timezone.dart' as tz;

import '../app/clock.dart';
import '../app/day_context_loader.dart';
import '../app/providers.dart' show SetupRequired;
import '../app/widget_snapshot.dart';
import '../data/repos/settings_repository.dart';
import '../design/tokens.dart';
import 'notification_service.dart' show savedL10n;

/// Where the snapshot lives, shared with the native widgets (Tasks 5, 13):
/// the iOS app group and the key under it.
const kWidgetAppGroup = 'group.com.mizanapp.app';
const kWidgetSnapshotKey = 'snapshot';

/// The seam over `home_widget`; the logic is in [WidgetPublisher].
abstract interface class WidgetPlatform {
  /// Stores [json] for every widget to read.
  Future<void> save(String json);

  /// Asks every widget to draw again.
  Future<void> refresh();
}

/// The only class that calls `home_widget`.
class HomeWidgetPlatform implements WidgetPlatform {
  /// Android provider classes and iOS widget kinds (Tasks 5, 13).
  static const _widgets = ['NextItemWidget', 'TodayWidget', 'PrayerWidget'];

  @override
  Future<void> save(String json) async {
    await HomeWidget.setAppGroupId(kWidgetAppGroup);
    await HomeWidget.saveWidgetData<String>(kWidgetSnapshotKey, json);
  }

  /// Every widget is asked, even after one fails (a provider not yet
  /// installed); the first failure is reported once all have answered.
  @override
  Future<void> refresh() => Future.wait([
    for (final w in _widgets)
      HomeWidget.updateWidget(
        qualifiedAndroidName: 'com.mizanapp.app.widgets.$w',
        iOSName: w,
      ),
  ]);
}

/// Writes the widget snapshot for now and asks the widgets to redraw. The
/// notification scheduler calls it after every run, so every data or
/// settings change, and every background replan, publishes.
class WidgetPublisher {
  final WidgetPlatform platform;
  final SettingsRepository settings;
  final Future<DayContextLoader> Function() loadDay;
  final Clock clock;

  /// The device's locale; injected for tests.
  final Locale Function() deviceLocale;

  WidgetPublisher({
    required this.platform,
    required this.settings,
    required this.loadDay,
    required this.clock,
    Locale Function()? deviceLocale,
  }) : deviceLocale =
           deviceLocale ?? (() => PlatformDispatcher.instance.locale);

  Future<void> publish() async {
    final DayContextLoader loader;
    try {
      loader = await loadDay();
    } on SetupRequired {
      // Nothing set up (before onboarding, after delete all): no name may
      // stay on the home screen. Not JSON: the widgets show their neutral
      // state.
      await platform.save('');
      return platform.refresh();
    }
    final day = loader.clock;
    final now = tz.TZDateTime.from(clock.now(), day.loc.zone);
    final today = day.mizanDayOf(now);
    final snapshot = buildWidgetSnapshot(
      now: now,
      today: loader.load(today),
      tomorrow: loader.load(today.addDays(1)),
      l: await savedL10n(settings, deviceLocale()),
      arabicDigits: await settings.arabicDigits(),
      tokens: MizanTokens.defaults(),
    );
    await platform.save(jsonEncode(snapshot.toJson()));
    await platform.refresh();
  }
}
