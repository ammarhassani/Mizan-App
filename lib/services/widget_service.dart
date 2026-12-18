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

  /// Nothing set up (before onboarding, after delete all), or the day will
  /// not build (a corrupt row): `''`, not JSON, so the widgets show their
  /// neutral state. No name may stay on the home screen, and the last
  /// snapshot may name a prayer after Excused began. A failure is then
  /// rethrown, for the scheduler to log.
  Future<void> publish() async {
    final String json;
    try {
      json = await _build();
    } on SetupRequired {
      await platform.save('');
      return platform.refresh();
    } catch (_) {
      await platform.save('');
      await platform.refresh();
      rethrow;
    }
    await platform.save(json);
    await platform.refresh();
  }

  Future<String> _build() async {
    final loader = await loadDay();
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
    return jsonEncode(snapshot.toJson());
  }
}
