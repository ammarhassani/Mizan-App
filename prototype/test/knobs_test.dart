import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:mizan_prototype/cards/card_shell.dart';
import 'package:mizan_prototype/knobs_panel.dart';
import 'package:mizan_prototype/main.dart';
import 'package:mizan_prototype/now_screen.dart';
import 'package:mizan_prototype/scrubber.dart';
import 'package:mizan_prototype/strings.dart';
import 'package:mizan_prototype/tokens.dart';

import 'now_screen_test.dart' show loadContent, loadFonts;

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
    expect(find.bySemanticsLabel('Design knobs'), findsOneWidget);
    await tester.tap(find.byKey(knobsKey));
    await tester.pumpAndSettle();
  }

  Future<void> tapKnob(WidgetTester tester, Key k) async {
    await tester.ensureVisible(find.byKey(k));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(k));
  }

  TextDirection dir(WidgetTester tester) =>
      Directionality.of(tester.element(find.byKey(primaryKey)));

  /// The wall: what the Now screen's plumbing Scaffold paints.
  Color wall(WidgetTester tester) =>
      tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor!;

  test('tokens and the export payload survive a JSON round trip', () {
    final st = PrototypeSettings()
      ..setKnobs(
        arabicFont: 'Noto Naskh Arabic',
        density: Density.airy,
        wallTone: WallTone.redEarth,
        motionSpeed: 1.5,
        skyIntensity: 0.25,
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
      'wallTone': 'redEarth',
      'motionSpeed': 1.5,
      'skyIntensity': 0.25,
      'locale': 'ar',
      'digits': 'arabic',
      'theme': 'dark',
    });
    expect(payload['exportedAt'], '2026-12-14T00:00:00.000Z');
    // Plan 04 reads the chosen walls themselves, not just the tone's name.
    final tokens = (payload['tokens'] as Map).cast<String, Object?>();
    expect(
      (tokens['light'] as Map)['wall'],
      '#${WallTone.redEarth.light.toARGB32().toRadixString(16)}',
    );
    expect(tokens.keys, isNot(contains('cardRadius')));
    expect(tokens.keys, isNot(contains('cardStyle')));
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
    expect(find.bySemanticsLabel(const S(Lang.ar).knobsTitle), findsOneWidget);
    await tester.tap(find.byKey(knobsKey));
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
    expect(find.text('١٫٠٠'), findsOneWidget); // sky intensity
    expect(find.text('1.00'), findsNothing);
  });

  testWidgets('long-pressing the banner opens the panel too', (tester) async {
    await pumpApp(tester);
    await tester.longPress(find.byKey(topBarKey));
    await tester.pumpAndSettle();
    expect(find.byKey(knob('wallTone', 'mud')), findsOneWidget);
  });

  testWidgets('wall tone knob repaints the wall live, both themes', (
    tester,
  ) async {
    final st = await pumpApp(
      tester,
      PrototypeSettings()..themeMode = ThemeMode.light,
    );
    expect(wall(tester), WallTone.mud.light);
    await openPanel(tester);
    await tapKnob(tester, knob('wallTone', 'gypsum'));
    await tester.pumpAndSettle();
    expect(wall(tester), WallTone.gypsum.light);
    st.setTheme(ThemeMode.dark);
    await tester.pumpAndSettle();
    expect(wall(tester), WallTone.gypsum.dark);
  });

  testWidgets('the body font knob changes the text face; prayer names stay '
      'in the display face', (tester) async {
    await pumpApp(tester);
    String family(String text) => tester
        .widget<Text>(find.text(text).first)
        .style!
        .fontFamily!
        .split('/')
        .last;
    expect(family('Open until 14:47'), 'Readex Pro');
    expect(family('Dhuhr'), 'Reem Kufi');
    await openPanel(tester);
    await tapKnob(tester, knob('font', 'Noto Naskh Arabic'));
    await tester.pumpAndSettle();
    expect(family('Open until 14:47'), 'Noto Serif');
    expect(family('Dhuhr'), 'Reem Kufi');
    await tapKnob(tester, knob('locale', 'ar'));
    await tester.pumpAndSettle();
    expect(family('يمتد وقتها حتى ١٤:٤٧'), 'Noto Naskh Arabic');
    expect(family('الظهر'), 'Reem Kufi');
  });

  testWidgets('theme switch to dark turns the wall to night plaster', (
    tester,
  ) async {
    final st = await pumpApp(
      tester,
      PrototypeSettings()..themeMode = ThemeMode.light,
    );
    final light = wall(tester);
    await openPanel(tester);
    await tapKnob(tester, knob('theme', 'dark'));
    await tester.pumpAndSettle();
    expect(st.themeMode, ThemeMode.dark);
    expect(wall(tester), MizanTokens.defaults().dark.wall);
    expect(wall(tester).computeLuminance(), lessThan(light.computeLuminance()));
  });

  testWidgets('density moves the content: airy is looser than compact', (
    tester,
  ) async {
    final st = await pumpApp(tester);
    double inset() => tester.getTopLeft(find.byKey(headKey)).dy;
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

  testWidgets('sky intensity 0 is a bare recess, 1 the sky in the opening', (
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
    final bg = st.tokens.palette(Brightness.light).wallShade;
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
