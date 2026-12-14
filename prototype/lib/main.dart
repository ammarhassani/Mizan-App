import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mizan_engine/mizan_engine.dart';

import 'package:timezone/timezone.dart' as tz;

import 'fixture.dart';
import 'knobs_panel.dart';
import 'now_screen.dart';
import 'scrubber.dart';
import 'strings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initEngineTimeZones();
  final assets = (await AssetManifest.loadFromAssetBundle(
    rootBundle,
  )).listAssets();
  Future<List<Map<String, Object?>>> load(String dir) async => [
    for (final a in assets)
      if (a.startsWith(dir) && a.endsWith('.json'))
        for (final j in switch (jsonDecode(await rootBundle.loadString(a))) {
          final List l => l,
          final j => [j],
        })
          (j as Map).cast<String, Object?>(),
  ];
  fixtureSeasons = SeasonPack.fromJsonList(
    await load('assets/content/seasons/'),
  );
  fixturePaths = {
    for (final j in await load('assets/content/paths/'))
      for (final p in [PathDef.fromJson(j)]) p.id: p,
  };
  final q = Uri.base.queryParameters;
  runApp(PrototypeApp(settings: settingsFromUrl(q), state: stateFromUrl(q)));
}

/// Initial values from the URL, for screenshots:
/// `?lang=ar&theme=dark&t=12:00` (and `&welcome=1` for welcome back).
PrototypeSettings settingsFromUrl(Map<String, String> q) => PrototypeSettings(
  lang: q['lang'] == 'ar' ? Lang.ar : Lang.en,
  themeMode: ThemeMode.values.asNameMap()[q['theme']] ?? ThemeMode.system,
);

ScrubberState stateFromUrl(Map<String, String> q) {
  final s = ScrubberState();
  if (q['welcome'] == '1') s.events = fixtureAwayEvents();
  final hm = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(q['t'] ?? '');
  if (hm != null) {
    s.setTime(
      tz.TZDateTime(
        fixtureClock.loc.zone,
        2026,
        12,
        14,
        int.parse(hm[1]!),
        int.parse(hm[2]!),
      ),
    );
  }
  return s;
}

class PrototypeApp extends StatelessWidget {
  const PrototypeApp({super.key, required this.settings, required this.state});
  final PrototypeSettings settings;
  final ScrubberState state;

  /// Plumbing only: brightness, the wall under every route, the text face,
  /// and no splashes. Nothing on the Now screen is a Material component.
  ThemeData _theme(Brightness b) {
    final t = settings.tokens, ar = settings.lang == Lang.ar;
    final p = t.palette(b);
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.accent,
        brightness: b,
        primary: p.accent,
        onPrimary: p.onAccent,
        surface: p.wall,
        onSurface: p.ink,
      ),
      scaffoldBackgroundColor: p.wall,
      splashFactory: NoSplash.splashFactory,
      fontFamily: ar ? t.arabicFont : t.latinFont,
      fontFamilyFallback: [ar ? t.latinFont : t.arabicFont],
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) => MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mizan prototype',
      // App-level too, so sheets and dialogs mirror in Arabic.
      locale: Locale(settings.lang.name),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      themeMode: settings.themeMode,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: Builder(
        builder: (context) => NowScreen(
          state: state,
          tokens: settings.tokens,
          lang: settings.lang,
          arabicDigits: settings.arabicDigits,
          bottom: ScrubberBar(state, tokens: settings.tokens),
          onKnobs: () => showKnobs(context, settings),
        ),
      ),
    ),
  );
}
