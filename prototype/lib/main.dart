import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import 'fixture.dart';
import 'scrubber.dart';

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
  Widget build(BuildContext context) =>
      MaterialApp(title: 'Mizan prototype', home: const _Home());
}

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
      return Scaffold(
        appBar: AppBar(title: Text('Now ${_hm(s.now)}')),
        body: ListView(
          children: [
            for (final c in q.cards)
              ListTile(title: Text(c.ref.key), subtitle: Text(c.level.name)),
          ],
        ),
        bottomNavigationBar: _Scrubber(s),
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
