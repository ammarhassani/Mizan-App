import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:mizan_prototype/cards/card_shell.dart';
import 'package:mizan_prototype/fixture.dart';
import 'package:mizan_prototype/knobs_panel.dart';
import 'package:mizan_prototype/main.dart';
import 'package:mizan_prototype/now_screen.dart';
import 'package:mizan_prototype/scrubber.dart';
import 'package:mizan_prototype/sky.dart';
import 'package:mizan_prototype/strings.dart';
import 'package:mizan_prototype/tokens.dart';

import 'now_screen_test.dart' show loadContent, loadFonts;
import 'sky_test.dart' show contrast;

Key knob(String name, [Object? v]) => ValueKey('knob:$name${v ?? ''}');

void main() {
  setUpAll(() async {
    initEngineTimeZones();
    loadContent();
    await loadFonts();
  });

  Future<PrototypeSettings> pumpApp(
    WidgetTester tester, [
    PrototypeSettings? settings,
  ]) async {
    tester.view
      ..physicalSize = const Size(375, 812)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 47, bottom: 34);
    addTearDown(tester.view.reset);
    final st = settings ?? PrototypeSettings();
    await tester.pumpWidget(PrototypeApp(settings: st, state: ScrubberState()));
    await tester.pumpAndSettle();
    return st;
  }

  Future<void> openPanel(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Design knobs'));
    await tester.pumpAndSettle();
  }

  Future<void> tapKnob(WidgetTester tester, Key k) async {
    await tester.ensureVisible(find.byKey(k));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(k));
  }

  TextDirection dir(WidgetTester tester) =>
      Directionality.of(tester.element(find.byType(CardShell)));

  BorderRadiusGeometry radius(WidgetTester tester) =>
      (tester
                  .widget<Material>(
                    find
                        .descendant(
                          of: find.byType(CardShell),
                          matching: find.byType(Material),
                        )
                        .first,
                  )
                  .shape!
              as RoundedRectangleBorder)
          .borderRadius;

  test('tokens and the export payload survive a JSON round trip', () {
    final st = PrototypeSettings()
      ..setKnobs(
        arabicFont: 'Noto Naskh Arabic',
        density: Density.airy,
        cardRadius: 12,
        motionSpeed: 1.5,
        skyIntensity: 0.25,
        cardStyle: CardStyle.glass,
      )
      ..setLang(Lang.ar)
      ..themeMode = ThemeMode.dark;
    expect(st.tokens.latinFont, 'Noto Serif'); // follows the Arabic font
    final payload =
        jsonDecode(jsonEncode(st.export(DateTime.utc(2026, 12, 14))))
            as Map<String, Object?>;
    expect(MizanTokens.fromJson((payload['tokens'] as Map).cast()), st.tokens);
    expect(payload['knobs'], {
      'arabicFont': 'Noto Naskh Arabic',
      'latinFont': 'Noto Serif',
      'density': 'airy',
      'cardRadius': 12.0,
      'motionSpeed': 1.5,
      'skyIntensity': 0.25,
      'cardStyle': 'glass',
      'locale': 'ar',
      'digits': 'arabic',
      'theme': 'dark',
    });
    expect(payload['exportedAt'], '2026-12-14T00:00:00.000Z');
  });

  testWidgets('locale switch flips Directionality and back', (tester) async {
    final st = await pumpApp(tester);
    expect(dir(tester), TextDirection.ltr);
    await openPanel(tester);
    await tapKnob(tester, knob('locale', 'ar'));
    await tester.pumpAndSettle();
    expect(dir(tester), TextDirection.rtl);
    expect(st.arabicDigits, isTrue); // digits follow, then can be overridden
    await tapKnob(tester, knob('digits', 'western'));
    await tester.pumpAndSettle();
    expect(st.arabicDigits, isFalse);
    await tapKnob(tester, knob('locale', 'en'));
    await tester.pumpAndSettle();
    expect(dir(tester), TextDirection.ltr);
  });

  testWidgets('in Arabic the knobs sheet itself is right to left', (
    tester,
  ) async {
    await pumpApp(tester, PrototypeSettings(lang: Lang.ar));
    await tester.tap(find.byTooltip(const S(Lang.ar).knobsTitle));
    await tester.pumpAndSettle();
    expect(
      Directionality.of(tester.element(find.byType(KnobsPanel))),
      TextDirection.rtl,
    );
  });

  testWidgets('the knobs panel shows numbers in the chosen digits', (
    tester,
  ) async {
    await pumpApp(tester, PrototypeSettings()..setDigits(true));
    await openPanel(tester);
    expect(find.text('٢٤'), findsOneWidget); // corner radius
    expect(find.text('24'), findsNothing);
  });

  testWidgets('long-pressing the banner opens the panel too', (tester) async {
    await pumpApp(tester);
    await tester.longPress(find.byKey(topBarKey));
    await tester.pumpAndSettle();
    expect(find.byKey(knob('cardRadius')), findsOneWidget);
  });

  testWidgets('radius slider updates the card BorderRadius live', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(radius(tester), BorderRadius.circular(24));
    await openPanel(tester);
    tester.widget<Slider>(find.byKey(knob('cardRadius'))).onChanged!(30);
    await tester.pumpAndSettle();
    expect(radius(tester), BorderRadius.circular(30));
  });

  testWidgets('Arabic font knob changes the card title family', (tester) async {
    await pumpApp(tester);
    String family() => tester
        .widget<Text>(find.text('Dhuhr').first)
        .style!
        .fontFamily!
        .split('/')
        .last;
    expect(family(), 'IBM Plex Sans');
    await openPanel(tester);
    await tapKnob(tester, knob('font', 'Noto Naskh Arabic'));
    await tester.pumpAndSettle();
    expect(family(), 'Noto Serif');
    await tapKnob(tester, knob('locale', 'ar'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.text('الظهر').first).style!.fontFamily,
      'Noto Naskh Arabic',
    );
  });

  testWidgets('theme switch to dark changes the card surface', (tester) async {
    final st = await pumpApp(
      tester,
      PrototypeSettings()..themeMode = ThemeMode.light,
    );
    Color paper() => tester
        .widget<Material>(
          find
              .descendant(
                of: find.byType(CardShell),
                matching: find.byType(Material),
              )
              .first,
        )
        .color!;
    final light = paper();
    await openPanel(tester);
    await tapKnob(tester, knob('theme', 'dark'));
    await tester.pumpAndSettle();
    expect(st.themeMode, ThemeMode.dark);
    expect(paper(), isNot(light));
    expect(paper().computeLuminance(), lessThan(light.computeLuminance()));
  });

  testWidgets('card style knob switches glass and outline', (tester) async {
    await pumpApp(tester);
    await openPanel(tester);
    await tapKnob(tester, knob('cardStyle', 'glass'));
    await tester.pumpAndSettle();
    expect(find.byType(BackdropFilter), findsWidgets);
    await tapKnob(tester, knob('cardStyle', 'outline'));
    await tester.pumpAndSettle();
    final shape =
        tester
                .widget<Material>(
                  find
                      .descendant(
                        of: find.byType(CardShell),
                        matching: find.byType(Material),
                      )
                      .first,
                )
                .shape!
            as RoundedRectangleBorder;
    expect(shape.side.width, greaterThan(0));
  });

  test('glass keeps text contrast >= 4.5 over every sky, both themes', () {
    initEngineTimeZones();
    final day = fixtureClock.prayerDay(fixtureDay);
    final tokens = MizanTokens.defaults();
    final seen = <(Brightness, SkyPeriod)>{};
    for (final b in Brightness.values) {
      for (
        var t = day.start[PrayerId.fajr]!;
        t.isBefore(day.nextFajr);
        t = t.add(const Duration(minutes: 5))
      ) {
        final c = skyAt(t, day, brightness: b, intensity: 1, tokens: tokens);
        seen.add((b, skyPeriodAt(t, day)));
        for (final back in [
          c.top,
          c.bottom,
          Color.lerp(c.top, c.bottom, .5)!,
        ]) {
          final glass = Color.alphaBlend(
            c.surface.withValues(alpha: glassAlpha),
            back,
          );
          expect(contrast(c.onSurface, glass), greaterThanOrEqualTo(4.5));
          expect(contrast(c.onSurfaceMuted, glass), greaterThanOrEqualTo(4.5));
        }
      }
    }
    expect(seen, hasLength(2 * SkyPeriod.values.length));
  });

  testWidgets('density moves the card content: airy is looser than compact', (
    tester,
  ) async {
    final st = await pumpApp(tester);
    double inset() => tester
        .widget<Padding>(
          find
              .descendant(
                of: find.byType(CardShell),
                matching: find.byType(Padding),
              )
              .first,
        )
        .padding
        .resolve(TextDirection.ltr)
        .top;
    st.setKnobs(density: Density.compact);
    await tester.pumpAndSettle();
    final compact = inset();
    st.setKnobs(density: Density.airy);
    await tester.pumpAndSettle();
    expect(inset(), greaterThan(compact + 10));
  });

  testWidgets('motion speed scales durations and running animations', (
    tester,
  ) async {
    final slow = PrototypeSettings()..setKnobs(motionSpeed: .5);
    final fast = PrototypeSettings()..setKnobs(motionSpeed: 1.5);
    expect(slow.tokens.standard, const Duration(milliseconds: 560));
    expect(fast.tokens.standard, const Duration(milliseconds: 187));
    Future<Duration> skyDuration(PrototypeSettings st) async {
      await pumpApp(tester, st);
      return tester.widget<AnimatedContainer>(find.byKey(skyKey)).duration;
    }

    final d05 = await skyDuration(slow), d15 = await skyDuration(fast);
    expect(d05, const Duration(milliseconds: 960));
    expect(d15, const Duration(milliseconds: 320));
    expect(d05.inMicroseconds / d15.inMicroseconds, closeTo(3, .01));
    final ctx = tester.element(find.byKey(skyKey));
    expect(fast.tokens.motion(ctx, fast.tokens.quick).inMilliseconds, 107);
    // Reduce motion goes through motion(): the in-app animation stops.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    expect(await skyDuration(slow), Duration.zero);
  });

  testWidgets('sky intensity 0 is the neutral background, 1 the sky', (
    tester,
  ) async {
    final st = await pumpApp(
      tester,
      PrototypeSettings()..themeMode = ThemeMode.light,
    );
    List<Color> colors() =>
        ((tester
                            .widgetList<AnimatedContainer>(
                              find.byType(AnimatedContainer),
                            )
                            .firstWhere((c) => c.decoration is BoxDecoration)
                            .decoration!
                        as BoxDecoration)
                    .gradient!
                as LinearGradient)
            .colors;
    st.setKnobs(skyIntensity: 1);
    await tester.pumpAndSettle();
    final full = colors();
    st.setKnobs(skyIntensity: 0);
    await tester.pumpAndSettle();
    final flat = colors();
    final bg = st.tokens.palette(Brightness.light).background;
    expect(flat, [bg, bg]);
    expect(full, isNot(flat));
  });

  testWidgets('digits knob renders the time in the chosen script', (
    tester,
  ) async {
    final st = await pumpApp(tester);
    expect(find.text('12:00'), findsOneWidget);
    st.setDigits(true);
    await tester.pumpAndSettle();
    expect(find.text('١٢:٠٠'), findsOneWidget);
    expect(find.text('12:00'), findsNothing);
  });

  testWidgets('Export dialog shows valid JSON; Copy fills the clipboard', (
    tester,
  ) async {
    String? copied;
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await pumpApp(tester);
    await openPanel(tester);
    await tapKnob(tester, knob('export'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Docs/prototype/chosen-tokens.json'), findsOne);
    expect(find.byKey(knob('download')), findsNothing); // web only
    await tapKnob(tester, knob('copy'));
    await tester.pumpAndSettle();
    final json = jsonDecode(copied!) as Map<String, Object?>;
    expect(json.keys, containsAll(['tokens', 'knobs', 'exportedAt']));
    expect((json['knobs'] as Map)['locale'], 'en');
    expect(
      MizanTokens.fromJson((json['tokens'] as Map).cast()),
      MizanTokens.defaults(),
    );
    expect(
      find.byWidgetPredicate((w) => w is SelectableText && w.data == copied),
      findsOneWidget,
    );
  });

  test('S has Arabic for every panel string', () {
    for (final s in [const S(Lang.en), const S(Lang.ar)]) {
      expect(s.knobsTitle, isNotEmpty);
      expect(s.exportTokens, isNotEmpty);
    }
    expect(const S(Lang.ar).knobsTitle, isNot(const S(Lang.en).knobsTitle));
  });
}
