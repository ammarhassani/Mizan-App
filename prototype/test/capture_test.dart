@Tags(['capture'])
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:mizan_prototype/day_view.dart';
import 'package:mizan_prototype/fixture.dart';
import 'package:mizan_prototype/knobs_panel.dart';
import 'package:mizan_prototype/main.dart' show PrototypeApp;
import 'package:mizan_prototype/now_screen.dart';
import 'package:mizan_prototype/scrubber.dart';
import 'package:mizan_prototype/strings.dart';
import 'package:timezone/timezone.dart' as tz;

import 'now_screen_test.dart' show at, loadFonts;

/// The owner-review screenshots: 7 states x en/ar x light/dark, at 390x844
/// with the real bundled fonts. Writes Docs/prototype/screens/*.png.
void main() {
  setUpAll(() async {
    initEngineTimeZones();
    fixtureSeasons = SeasonPack.fromJsonList([
      for (final f in Directory('assets/content/seasons').listSync())
        if (f.path.endsWith('.json'))
          for (final j in jsonDecode((f as File).readAsStringSync()) as List)
            (j as Map).cast<String, Object?>(),
    ]);
    fixturePaths = {
      for (final f in Directory('assets/content/paths').listSync())
        if (f.path.endsWith('.json'))
          for (final p in [
            PathDef.fromJson(
              jsonDecode((f as File).readAsStringSync())
                  as Map<String, Object?>,
            ),
          ])
            p.id: p,
    };
    await loadFonts();
    // The icon font, so tune / restart icons are not boxes.
    final icons = File(
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/materialicons-regular.otf',
    );
    await (FontLoader(
          'MaterialIcons',
        )..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync()))))
        .load();
  });

  const states = {
    '0805-critical': (8, 5),
    '1200-dhuhr-break': (12, 0),
    '1605-after-work': (16, 5),
    '2300-night-qiyam': (23, 0),
    'end-card': (8, 5),
    'welcome-back': (12, 0),
    'day-view-1530': (15, 30),
  };

  for (final MapEntry(key: name, value: (h, m)) in states.entries) {
    for (final lang in Lang.values) {
      for (final dark in [false, true]) {
        final file = '$name-${lang.name}-${dark ? 'dark' : 'light'}';
        testWidgets(file, (tester) async {
          tester.view
            ..physicalSize = const Size(780, 1688)
            ..devicePixelRatio = 2
            ..padding = const FakeViewPadding(top: 94, bottom: 68);
          addTearDown(tester.view.reset);
          final s = ScrubberState()..setTime(at(h, m));
          if (name == 'welcome-back') {
            s.events = [
              fixtureClock.stamp(
                id: 'old',
                at: tz.TZDateTime(fixtureClock.loc.zone, 2026, 12, 11, 15),
                ref: const ItemRef.item('quran'),
                kind: EventKind.done,
              ),
            ];
          }
          final settings = PrototypeSettings(
            lang: lang,
            themeMode: dark ? ThemeMode.dark : ThemeMode.light,
          );
          await tester.pumpWidget(
            RepaintBoundary(
              key: const ValueKey('shot'),
              child: PrototypeApp(settings: settings, state: s),
            ),
          );
          await tester.pumpAndSettle();
          if (name == 'end-card') {
            await tester.tap(find.byKey(const ValueKey('primary'))); // Taken
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const ValueKey('later')));
            await tester.pumpAndSettle();
          }
          if (name == 'day-view-1530') {
            final nav = Navigator.of(tester.element(find.byType(NowScreen)));
            nav.push(
              MaterialPageRoute<void>(
                builder: (_) => DayView(
                  state: s,
                  tokens: settings.tokens,
                  lang: lang,
                  arabicDigits: settings.arabicDigits,
                  bottom: ScrubberBar(s),
                ),
              ),
            );
            await tester.pumpAndSettle();
          }
          await expectLater(
            find.byKey(const ValueKey('shot')),
            matchesGoldenFile('../../Docs/prototype/screens/$file.png'),
          );
        });
      }
    }
  }
}
