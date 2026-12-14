@Tags(['capture'])
library;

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

import 'now_screen_test.dart'
    show at, item, key, loadContent, loadFonts, prayer;

/// The owner-review screenshots: 9 states x en/ar x light/dark, at 390x844
/// with the real bundled fonts. Writes Docs/prototype/screens/*.png.
void main() {
  setUpAll(() async {
    initEngineTimeZones();
    loadContent();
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

  void taken(ScrubberState s, int dose) => s.log(
    item('metformin'),
    EventKind.taken,
    occurrenceKey: key(item('metformin'), dose),
  );

  /// Each state: its time, then what was logged before it, so the image
  /// shows what its name says.
  final states = <String, (int, int, void Function(ScrubberState))>{
    '0805-critical': (8, 5, (_) {}),
    'missed-dose': (10, 30, (_) {}), // the 08:00 dose, still unanswered
    '1200-dhuhr-break': (12, 0, (_) {}),
    'list-open': (
      13,
      30,
      (s) {
        s.log(prayer(PrayerId.dhuhr), EventKind.done);
        taken(s, 0);
        for (final id in ['creatine', 'passport']) {
          s.log(item(id), EventKind.done, occurrenceKey: key(item(id)));
        }
        s.log(
          item('water'),
          EventKind.amountAdded,
          occurrenceKey: key(item('water')),
          amount: 1.25,
        );
      },
    ),
    '1605-after-work': (
      16,
      5,
      (s) {
        s.log(prayer(PrayerId.asr), EventKind.done);
        taken(s, 0);
      },
    ),
    '2300-night-qiyam': (
      23,
      0,
      (s) {
        s.log(prayer(PrayerId.isha), EventKind.done);
        taken(s, 0);
        taken(s, 1);
        s.log(item('gym'), EventKind.done, occurrenceKey: key(item('gym')));
      },
    ),
    'end-card': (8, 5, (_) {}),
    'welcome-back': (12, 0, (s) => s.events = fixtureAwayEvents()),
    'day-view-1530': (15, 30, (_) {}),
  };

  for (final MapEntry(key: name, value: (h, m, setup)) in states.entries) {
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
          setup(s);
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
          if (name == 'welcome-back') {
            // Dhuhr is open and comes first; the welcome follows it.
            await tester.fling(
              find.byKey(const ValueKey('card')),
              const Offset(0, -500),
              2500,
            );
            await tester.pumpAndSettle();
          }
          if (name == 'list-open') {
            await tester.tap(find.byKey(const ValueKey('primary')));
            await tester.pumpAndSettle();
          }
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
