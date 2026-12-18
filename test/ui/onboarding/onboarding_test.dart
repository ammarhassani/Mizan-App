import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/services/location_service.dart';
import 'package:mizan/ui/app.dart';
import 'package:mizan/ui/habits/enroll_screen.dart';
import 'package:mizan/ui/habits/habit_library.dart' show pathKey;
import 'package:mizan/ui/now/now_screen.dart';
import 'package:mizan/ui/onboarding/onboarding_flow.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../fakes.dart';
import '../axioms/axiom_test.dart' show press, show;
import '../editor/item_editor_test.dart' show save, toSave;
import '../habits/habits_test.dart' show ar, en, enrolledNow, stored, sunk;
import '../now/now_screen_test.dart' hide main;

class FakeGeo implements GeoPositionSource {
  FakeGeo(this.permission);
  GeoPermission permission;
  int requests = 0, settingsOpened = 0;

  @override
  Future<GeoPermission> checkPermission() async => permission;
  @override
  Future<GeoPermission> requestPermission() async {
    requests++;
    return permission;
  }

  @override
  Future<GeoPoint> getCurrentPosition() async =>
      GeoPoint(riyadh.lat, riyadh.lng);
  @override
  Future<GeoPoint?> getLastKnownPosition() async =>
      GeoPoint(riyadh.lat, riyadh.lng);
  @override
  Future<bool> openAppSettings() async {
    settingsOpened++;
    return true;
  }
}

late FakeGeo geo;
late FakePlatform alerts;

SettingsRepository get saved => SettingsRepository(db);

/// The app before onboarding, in [lang] if saved (else the device's,
/// English), on a [size] phone at [scale]: location from [permission].
Future<void> pumpFlow(
  WidgetTester tester, {
  String? lang,
  GeoPermission permission = GeoPermission.granted,
  double scale = 1,
  Size size = const Size(375, 812),
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = const FakeViewPadding(top: 47, bottom: 34);
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  db = MizanDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  fake = FakeClock(at(8, 5));
  geo = FakeGeo(permission);
  alerts = FakePlatform()..granted = false;
  final places = LocationService(geo, () async => riyadh.tzName, rootBundle);
  await tester.runAsync(() async {
    await places.search('warm'); // the city file, read once, off the clock
    if (lang != null) await saved.saveLanguageCode(lang);
  });
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(fake),
        contentProvider.overrideWithValue(AsyncData(content)),
        locationServiceProvider.overrideWithValue(places),
        notificationPlatformProvider.overrideWithValue(alerts),
      ],
      child: const MizanApp(),
    ),
  );
  await settle(tester);
}

Future<T> read<T>(WidgetTester tester, Future<T> Function() f) async =>
    (await tester.runAsync(f)) as T;

Future<void> next(WidgetTester tester) =>
    press(tester, find.byKey(onboardingNextKey));

Future<void> typeCity(WidgetTester tester, String q) async {
  await show(tester, find.byKey(citySearchKey));
  await tester.enterText(
    find.descendant(
      of: find.byKey(citySearchKey),
      matching: find.byType(EditableText),
    ),
    q,
  );
  await settle(tester);
}

Future<void> tapText(WidgetTester tester, String text) =>
    press(tester, find.text(text).first);

/// Language (as it is), then Riyadh found by [query] and picked as [label].
Future<void> throughLocation(
  WidgetTester tester, {
  String query = 'Riyadh',
  String label = 'Riyadh, SA',
}) async {
  await next(tester);
  await typeCity(tester, query);
  await tapText(tester, label);
  await next(tester);
}

/// Every text on screen.
List<String> texts(WidgetTester tester) => [
  for (final w in tester.widgetList<Text>(find.byType(Text)))
    w.data ?? w.textSpan?.toPlainText() ?? '',
];

void main() {
  setUpAll(loadContentAndFonts);

  testNow('language: Arabic flips the flow right to left and is saved', (
    tester,
  ) async {
    await pumpFlow(tester);
    expect(find.byType(OnboardingFlow), findsOneWidget);
    expect(find.text(en.onboardingLanguageTitle), findsOneWidget);
    await tapText(tester, 'العربية');
    expect(await read(tester, saved.languageCode), 'ar');
    expect(find.text(ar.onboardingLanguageTitle), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(OnboardingFlow))),
      TextDirection.rtl,
    );
    await next(tester);
    expect(find.text(ar.onboardingLocationTitle), findsOneWidget);
    // The back mark goes a page back.
    await press(tester, find.bySemanticsLabel(ar.back));
    expect(find.text(ar.onboardingLanguageTitle), findsOneWidget);
  });

  testNow('location denied: one line, the city search still there; a city '
      'typed in Arabic gets through', (tester) async {
    await pumpFlow(tester, lang: 'ar', permission: GeoPermission.denied);
    await next(tester);
    await press(tester, find.byKey(useLocationKey));
    expect(geo.requests, 1);
    expect(find.text(ar.locationDenied), findsOneWidget);
    expect(find.byKey(openSettingsKey), findsNothing);
    expect(find.byKey(citySearchKey), findsOneWidget);
    // Next before a place: a line, not a dead end.
    await next(tester);
    expect(find.text(ar.chooseLocation), findsOneWidget);
    await typeCity(tester, 'الرياض');
    await tapText(tester, 'الرياض، SA');
    await next(tester);
    final loc = (await read(tester, saved.location))!;
    expect(loc.tzName, 'Asia/Riyadh');
    expect(loc.lat, closeTo(24.69, 0.01));
    expect(await read(tester, saved.cityLabel), 'الرياض');
    expect(find.text(ar.onboardingMethodTitle), findsOneWidget);
    expect(sunk(tester, ar.calcMethod('ummAlQura')), isTrue);
  });

  testNow('location denied for good: Open Settings as well; a Latin search '
      'still gets through', (tester) async {
    await pumpFlow(tester, lang: 'en', permission: GeoPermission.deniedForever);
    await next(tester);
    await press(tester, find.byKey(useLocationKey));
    expect(geo.requests, 0);
    expect(find.text(en.locationDenied), findsOneWidget);
    await press(tester, find.byKey(openSettingsKey));
    expect(geo.settingsOpened, 1);
    await typeCity(tester, 'Riyadh');
    await tapText(tester, 'Riyadh, SA');
    await next(tester);
    expect(find.text(en.onboardingMethodTitle), findsOneWidget);
  });

  testNow('GPS: a location that follows the phone; the method suggested from '
      'the nearest city, and changeable', (tester) async {
    await pumpFlow(tester, lang: 'en');
    await next(tester);
    await press(tester, find.byKey(useLocationKey));
    expect(geo.requests, 0); // granted already: nothing to ask
    expect(find.text(en.locationFound), findsOneWidget);
    await next(tester);
    expect((await read(tester, saved.location))!.lat, riyadh.lat);
    expect(await read(tester, saved.cityLabel), isNull);
    expect(sunk(tester, en.calcMethod('ummAlQura')), isTrue);
    await tapText(tester, en.calcMethod('muslimWorldLeague'));
    expect(sunk(tester, en.calcMethod('muslimWorldLeague')), isTrue);
    await next(tester);
    expect(
      (await read(tester, saved.prayerSettings))!.method,
      CalcMethod.muslimWorldLeague,
    );
    expect(find.text(en.keptPrayersTitle), findsOneWidget);
  });

  testNow('Back to the place page keeps the place chosen in the picker: the '
      "city, or the phone's location", (tester) async {
    await pumpFlow(tester, lang: 'en', permission: GeoPermission.denied);
    await throughLocation(tester);
    expect(find.text(en.onboardingMethodTitle), findsOneWidget);
    await press(tester, find.bySemanticsLabel(en.back));
    expect(find.text(en.onboardingLocationTitle), findsOneWidget);
    expect(sunk(tester, 'Riyadh, SA'), isTrue);
    await next(tester);
    expect(find.text(en.onboardingMethodTitle), findsOneWidget);

    await pumpFlow(tester, lang: 'en');
    await next(tester);
    await press(tester, find.byKey(useLocationKey));
    await next(tester);
    await press(tester, find.bySemanticsLabel(en.back));
    expect(find.text(en.locationFound), findsOneWidget);
    expect(sunk(tester, en.useMyLocation), isTrue);
  });

  testNow('kept prayers are saved, and only those are offered as habit '
      'anchors; a picked habit is listed with its plan', (tester) async {
    await pumpFlow(tester, lang: 'en', permission: GeoPermission.denied);
    await throughLocation(tester);
    await next(tester); // the suggested method
    expect(find.text(en.keptPrayersTitle), findsOneWidget);
    await tapText(tester, en.prayerFajr);
    await tapText(tester, en.prayerMaghrib);
    await next(tester);
    expect(await read(tester, saved.keptPrayers), {
      PrayerId.fajr,
      PrayerId.maghrib,
    });
    expect(find.text(en.commitmentsTitle), findsOneWidget);
    await next(tester); // skipped
    expect(find.text(en.habitsTitle), findsOneWidget);

    await press(tester, find.byKey(pathKey('reading_pages')));
    expect(find.byType(EnrollScreen), findsOneWidget);
    String after(String p) => en.afterAnchor(p);
    expect(find.text(after(en.prayerFajr)), findsOneWidget);
    expect(find.text(after(en.prayerMaghrib)), findsOneWidget);
    for (final p in [en.prayerDhuhr, en.prayerAsr, en.prayerIsha]) {
      expect(find.text(after(p)), findsNothing, reason: p);
    }
    await press(tester, find.bySemanticsLabel(en.back));

    // Qiyam's own suggestion is after Isha, which is not kept: not offered,
    // and the habit does not start there.
    await press(tester, find.byKey(pathKey('qiyam')));
    expect(find.text(after(en.prayerIsha)), findsNothing);
    await press(tester, find.byKey(enrollSaveKey));
    expect(find.text(en.habitsTitle), findsOneWidget);
    final qiyam = (await stored(tester)).values.single.latest;
    expect(
      qiyam.timings.whereType<AfterEventTiming>().map((t) => t.anchor),
      isNot(contains(const PrayerStartAnchor(PrayerId.isha))),
    );
    expect((await enrolledNow(tester))[qiyam.id]!.pathId, 'qiyam');
    expect(find.text(qiyam.name), findsOneWidget);
    expect(find.byKey(planKey(qiyam.id)), findsOneWidget);
    expect(find.byKey(pathKey('qiyam')), findsNothing);
  });

  testNow('skipping commitments, habits and the rest still finishes: '
      'onboarding is done, Now is home, and no notification permission was '
      'asked', (tester) async {
    await pumpFlow(tester, lang: 'en');
    await throughLocation(tester);
    await next(tester); // method
    await next(tester); // prayers
    for (final title in [en.commitmentsTitle, en.habitsTitle, en.extrasTitle]) {
      expect(find.text(title), findsOneWidget);
      expect(find.text(en.skip), findsOneWidget, reason: title);
      await next(tester);
    }
    expect(find.text(en.honestTitle), findsOneWidget);
    await next(tester);
    expect(await read(tester, saved.onboardingDone), isTrue);
    // The first day (the novelty window's start) is the finishing day.
    expect(
      await read(tester, () => saved.firstDay(const CivilDate(1999, 1, 1))),
      day,
    );
    expect(find.byType(NowScreen), findsOneWidget);
    expect(find.byType(OnboardingFlow), findsNothing);
    expect(alerts.permissionRequests, 0);
    expect(geo.requests, 0); // a city: location never asked
    expect((await read(tester, saved.prayerSettings))!.method, umm.method);
  });

  testNow('a critical dose added here: nothing asked during onboarding; '
      'notifications asked once, as it finishes', (tester) async {
    await pumpFlow(tester, lang: 'en');
    await throughLocation(tester);
    for (var i = 0; i < 4; i++) {
      await next(tester); // method, prayers, commitments, habits
    }
    expect(find.text(en.extrasTitle), findsOneWidget);
    await tapText(tester, en.kindIntake);
    await tapText(tester, 'Medicine');
    await toSave(tester);
    await save(tester);
    expect(find.text(en.extrasTitle), findsOneWidget);
    expect(alerts.permissionRequests, 0);
    expect(find.text(en.skip), findsNothing);
    await next(tester);
    expect(alerts.permissionRequests, 0);
    await next(tester); // Let's begin
    expect(find.byType(NowScreen), findsOneWidget);
    expect(alerts.permissionRequests, 1);
  });

  for (final (lang, l) in [('en', en), ('ar', ar)]) {
    testNow('copy, $lang: every page is honest: no 21 days, no streaks, no '
        'lateness or loss; two to five months and the privacy line', (
      tester,
    ) async {
      await pumpFlow(tester, lang: lang);
      final seen = <String>{};
      var pages = 0;
      while (find.byType(OnboardingFlow).evaluate().isNotEmpty) {
        pages++;
        seen.addAll(texts(tester));
        if (find.byKey(useLocationKey).evaluate().isNotEmpty) {
          await press(tester, find.byKey(useLocationKey));
          seen.addAll(texts(tester));
        }
        if (find.text(l.honestTitle).evaluate().isNotEmpty) {
          expect(find.text(l.honestHabits), findsOneWidget);
          expect(find.text(l.privacyLine), findsOneWidget);
        }
        await next(tester);
      }
      expect(pages, 8);
      final bad = RegExp(
        r'\b21\b|٢١|streak|identity|سلسل',
        caseSensitive: false,
      );
      for (final s in seen) {
        expect(badCopy(s), isFalse, reason: s);
        expect(bad.hasMatch(s), isFalse, reason: s);
      }
      expect(en.honestHabits, contains('two to five months'));
      expect(en.privacyLine, 'Everything stays on this phone.');
    });
  }

  testNow("2x Arabic at 360x640: each page's Next is reachable", (
    tester,
  ) async {
    await pumpFlow(
      tester,
      lang: 'ar',
      permission: GeoPermission.denied,
      scale: 2,
      size: const Size(360, 640),
    );
    var pages = 0;
    while (find.byType(OnboardingFlow).evaluate().isNotEmpty) {
      pages++;
      if (find.byKey(citySearchKey).evaluate().isNotEmpty) {
        await typeCity(tester, 'الرياض');
        await tapText(tester, 'الرياض، SA');
      }
      final f = find.byKey(onboardingNextKey);
      await show(tester, f);
      final r = tester.getRect(f);
      final s = tester.view.physicalSize;
      expect(
        Rect.fromLTWH(0, 0, s.width, s.height).intersect(r),
        r,
        reason: 'page $pages: Next at $r is off screen',
      );
      await next(tester);
    }
    expect(pages, 8);
    expect(find.byType(NowScreen), findsOneWidget);
  });
}
