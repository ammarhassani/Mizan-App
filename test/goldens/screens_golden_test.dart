// The screen inventory for review and the design handoff: every state in
// en/ar x light/dark, 390x844 at 2x, with the bundled fonts. Skipped by
// default (dart_test.yaml); write them with
//   flutter test --tags golden --run-skipped --update-goldens
@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/l10n/app_localizations.dart';
import 'package:mizan/ui/editor/item_editor.dart';
import 'package:mizan/ui/now/now_screen.dart';
import 'package:mizan/ui/review/muhasabah_screen.dart';
import 'package:mizan/ui/review/stats_screen.dart';
import 'package:mizan/ui/settings/settings_screen.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../ui/axioms/axiom_test.dart' show open;
import '../ui/day/day_screen_test.dart' show openDay;
import '../ui/editor/item_editor_test.dart' as editor;
import '../ui/now/now_screen_test.dart' hide main;
import '../ui/now/todays_list_test.dart' show listDay, listItems;
import '../ui/onboarding/onboarding_test.dart' as onboarding;
import '../ui/review/muhasabah_test.dart' show fajrs;
import '../ui/review/stats_test.dart' show duha, duhaDone;

const phone = Size(390, 844);

typedef Setup = Future<void> Function(WidgetTester tester, String lang);

/// Each state, set up at 1x by the screens' own test helpers.
final states = <String, Setup>{
  'now-dose': (t, lang) => pump(t, at(8, 5), lang: lang, size: phone),
  'now-dhuhr': (t, lang) => pump(t, at(12, 0), lang: lang, size: phone),
  'now-end': (t, lang) async {
    await pump(
      t,
      at(8, 5),
      events: [...seed(), took('metformin', 0, at(8, 1))],
      lang: lang,
      size: phone,
    );
    // Today's list comes last before the end: set aside.
    await tap(t, find.text(_l(lang).notNow));
  },
  'list-open': (t, lang) async {
    await pump(
      t,
      at(8, 5),
      items: listItems(),
      events: listDay(),
      lang: lang,
      size: phone,
    );
    await tap(t, find.text(_l(lang).openList));
  },
  'day': (t, lang) => openDay(t, at(8, 5), lang: lang, size: phone),
  'editor-timing': (t, lang) async {
    await pump(t, at(8, 5), lang: lang, size: phone);
    await editor.press(t, addKey);
    await editor.press(t, kindKey(ItemKind.intake));
    await editor.next(t);
    await editor.typeName(t, lang == 'en' ? 'Vitamin C' : 'فيتامين سي');
    await editor.next(t);
    await editor.press(t, hasTimeKey(true));
    await editor.next(t);
  },
  'onboarding-location': (t, lang) async {
    await onboarding.pumpFlow(t, lang: lang, size: phone);
    await onboarding.next(t);
    await onboarding.typeCity(t, lang == 'en' ? 'Riyadh' : 'الرياض');
  },
  'settings': (t, lang) async {
    await pump(t, at(12, 0), lang: lang, size: phone);
    await open(t, const SettingsScreen());
  },
  'muhasabah': (t, lang) async {
    await pump(
      t,
      at(22, 0),
      events: [
        ...seed(),
        ...fajrs(),
        prayed(PrayerId.fajr, at(5, 30)),
        took('metformin', 0, at(8, 2)),
        prayed(PrayerId.dhuhr, at(12, 0)),
      ],
      lang: lang,
      size: phone,
    );
    await open(t, const MuhasabahScreen());
  },
  'stats': (t, lang) async {
    await pump(
      t,
      at(22, 0),
      items: [...fixture(), duha],
      events: [...seed(), ...duhaDone()],
      lang: lang,
      size: phone,
    );
    await open(t, const StatsScreen());
  },
};

AppLocalizations _l(String lang) => lookupAppLocalizations(Locale(lang));

void main() {
  setUpAll(loadContentAndFonts);
  // The app as a release build draws it: no DEBUG ribbon.
  WidgetsApp.debugAllowBannerOverride = false;

  for (final MapEntry(key: name, value: setup) in states.entries) {
    for (final lang in ['en', 'ar']) {
      for (final b in Brightness.values) {
        testWidgets('$name $lang ${b.name}', (tester) async {
          tester.platformDispatcher.platformBrightnessTestValue = b;
          addTearDown(
            tester.platformDispatcher.clearPlatformBrightnessTestValue,
          );
          try {
            await setup(tester, lang);
            // The same 390x844 layout, drawn at 2x.
            tester.view
              ..devicePixelRatio = 2
              ..physicalSize = phone * 2
              ..padding = const FakeViewPadding(top: 94, bottom: 68);
            await tester.pumpAndSettle();
            await expectLater(
              find.byType(MaterialApp),
              matchesGoldenFile(
                '../../Docs/app/screens/$name-$lang-${b.name}.png',
              ),
            );
          } finally {
            await tester.pumpWidget(const SizedBox());
            await tester.pump(const Duration(seconds: 1));
          }
        });
      }
    }
  }
}
