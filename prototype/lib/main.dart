import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import 'fixture.dart';
import 'scrubber.dart';
import 'sky.dart';
import 'tokens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  initEngineTimeZones();
  final assets = (await AssetManifest.loadFromAssetBundle(
    rootBundle,
  )).listAssets();
  fixtureSeasons = SeasonPack.fromJsonList([
    for (final a in assets)
      if (a.startsWith('assets/content/seasons/') && a.endsWith('.json'))
        for (final j in jsonDecode(await rootBundle.loadString(a)) as List)
          (j as Map).cast<String, Object?>(),
  ]);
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

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: s,
    builder: (context, _) {
      final q = s.queue;
      final sky = skyAt(
        s.now,
        fixtureClock.prayerDay(fixtureClock.mizanDayOf(s.now)),
        brightness: Theme.of(context).brightness,
        intensity: _tokens.skyIntensity,
        tokens: _tokens,
      );
      // Text never sits on the sky: only on surfaces.
      Widget surface(Widget child) => Material(
        color: sky.surface,
        borderRadius: BorderRadius.circular(_tokens.cardRadius),
        clipBehavior: Clip.antiAlias,
        child: child,
      );
      return Scaffold(
        body: AnimatedContainer(
          duration: _tokens.motion(context, _tokens.slow),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topCenter,
              end: AlignmentDirectional.bottomCenter,
              colors: [sky.top, sky.bottom],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsetsDirectional.all(_tokens.space(4)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: surface(
                      ListView(
                        shrinkWrap: true,
                        children: [
                          ListTile(
                            textColor: sky.onSurface,
                            title: Text(
                              'Now ${_hm(s.now)}',
                              style: TextStyle(
                                fontSize: _tokens.title.size,
                                height: _tokens.title.latinHeight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          for (final c in q.cards)
                            ListTile(
                              textColor: sky.onSurface,
                              title: Text(c.ref.key),
                              subtitle: Text(c.level.name),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: _tokens.space(3)),
                  surface(_Scrubber(s)),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

String _hm(tz.TZDateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

class _Scrubber extends StatelessWidget {
  const _Scrubber(this.s);
  final ScrubberState s;

  @override
  Widget build(BuildContext context) {
    final w = s.window;
    final minutes = w.end.difference(w.start).inMinutes;
    final at = s.now.difference(w.start).inMinutes.clamp(0, minutes - 1);
    return SafeArea(
      child: Row(
        children: [
          Expanded(
            child: Slider(
              max: (minutes - 1).toDouble(),
              value: at.toDouble(),
              label: _hm(s.now),
              onChanged: (v) => s.setTime(
                tz.TZDateTime.from(
                  w.start.add(Duration(minutes: v.round())),
                  w.start.location,
                ),
              ),
            ),
          ),
          IconButton(icon: const Icon(Icons.restart_alt), onPressed: s.reset),
        ],
      ),
    );
  }
}
