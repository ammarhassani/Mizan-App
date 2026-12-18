import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/l10n/app_localizations.dart';
import 'package:mizan/services/platform_service.dart';
import 'package:mizan/ui/settings/notification_settings.dart';
import 'package:mizan/ui/settings/reliability_screen.dart';

import '../axioms/axiom_test.dart' show open, press, testAxiom;
import '../now/now_screen_test.dart' show badCopy, loadContentAndFonts;
import 'settings_test.dart' show pumpSettings;

/// The phone's maker, and its battery settings opening or not.
class FakeMaker implements PlatformService {
  FakeMaker(this.maker);
  final String maker;
  var opens = true, calls = 0;

  @override
  Future<String> manufacturer() async => maker;

  @override
  Future<bool> openBatterySettings() async {
    calls++;
    return opens;
  }
}

final en = lookupAppLocalizations(const Locale('en'));

/// The first step of [steps] (one per line).
String first(String steps) => steps.split('\n').first;

/// Notifications, then the reliability row, on a phone made by [maker].
Future<FakeMaker> reliability(WidgetTester tester, String maker) async {
  final fake = FakeMaker(maker);
  await pumpSettings(
    tester,
    extra: [platformServiceProvider.overrideWithValue(fake)],
  );
  await open(tester, const NotificationSettingsScreen());
  await press(tester, find.byKey(reliabilityRowKey));
  expect(find.byType(ReliabilityScreen), findsOneWidget);
  return fake;
}

void main() {
  setUpAll(loadContentAndFonts);

  testAxiom('row is Android only', (tester) async {
    await pumpSettings(tester);
    await open(tester, const NotificationSettingsScreen());
    expect(find.byKey(reliabilityRowKey), findsOneWidget);

    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await pumpSettings(tester);
      await open(tester, const NotificationSettingsScreen());
      expect(find.byKey(reliabilityRowKey), findsNothing);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('every maker group and alias, any casing', () {
    for (final (maker, steps) in [
      ('samsung', en.batteryStepsSamsung),
      ('Xiaomi', en.batteryStepsXiaomi),
      ('redmi', en.batteryStepsXiaomi),
      ('poco', en.batteryStepsXiaomi),
      ('huawei', en.batteryStepsHuawei),
      ('HONOR', en.batteryStepsHuawei),
      ('oneplus', en.batteryStepsOneplus),
      ('oppo', en.batteryStepsOneplus),
      ('realme', en.batteryStepsOneplus),
      ('vivo', en.batteryStepsVivo),
      ('google', en.batteryStepsGeneric),
      ('', en.batteryStepsGeneric), // no channel
    ]) {
      expect(batterySteps(en, maker), steps, reason: maker);
    }
  });

  testAxiom('steps follow the maker', (tester) async {
    await reliability(tester, 'Redmi');
    expect(find.text(first(en.batteryStepsXiaomi)), findsOneWidget);
    expect(find.text(first(en.batteryStepsGeneric)), findsNothing);

    await reliability(tester, 'Pixel');
    expect(find.text(first(en.batteryStepsGeneric)), findsOneWidget);
    expect(find.text(first(en.batteryStepsXiaomi)), findsNothing);
  });

  testAxiom('button opens battery settings', (tester) async {
    final fake = await reliability(tester, 'samsung');
    expect(find.text(first(en.batteryStepsSamsung)), findsOneWidget);
    fake.opens = false;
    await press(tester, find.byKey(batteryKey));
    expect(fake.calls, 1);
    expect(find.byKey(batteryFallbackKey), findsOneWidget);
    expect(find.text(en.batteryFallback), findsOneWidget);

    // Opened this time: the line goes.
    fake.opens = true;
    await press(tester, find.byKey(batteryKey));
    expect(fake.calls, 2);
    expect(find.byKey(batteryFallbackKey), findsNothing);
  });

  test('the copy is calm in both languages', () {
    for (final l in [en, lookupAppLocalizations(const Locale('ar'))]) {
      for (final s in [
        l.reliabilityTitle,
        l.reliabilityIntro,
        l.batteryOpen,
        l.batteryFallback,
        l.batteryStepsSamsung,
        l.batteryStepsXiaomi,
        l.batteryStepsHuawei,
        l.batteryStepsOneplus,
        l.batteryStepsVivo,
        l.batteryStepsGeneric,
      ]) {
        expect(badCopy(s), isFalse, reason: s);
      }
    }
  });
}
