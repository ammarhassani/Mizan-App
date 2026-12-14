import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mizan_engine/mizan_engine.dart';

import 'fixture.dart';
import 'now_screen.dart';
import 'scrubber.dart';
import 'strings.dart';
import 'tokens.dart';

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
  runApp(const PrototypeApp());
}

class PrototypeApp extends StatelessWidget {
  const PrototypeApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Mizan prototype',
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    home: const _Home(),
  );
}

// ponytail: one tokens instance until the knobs panel (Task 5) owns it.
final _tokens = MizanTokens.defaults();

ThemeData _theme(Brightness b) => ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: _tokens.palette(b).kinds[MizanKind.prayer]!,
    brightness: b,
  ),
  fontFamily: _tokens.latinFont,
  fontFamilyFallback: [_tokens.arabicFont],
);

class _Home extends StatefulWidget {
  const _Home();
  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  final s = ScrubberState();

  // ponytail: `?lang=ar` on web until Task 5's live switch.
  final lang = Uri.base.queryParameters['lang'] == 'ar' ? Lang.ar : Lang.en;

  @override
  Widget build(BuildContext context) =>
      NowScreen(state: s, tokens: _tokens, lang: lang, bottom: ScrubberBar(s));
}
