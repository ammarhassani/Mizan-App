import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:mizan_engine/mizan_engine.dart';

/// Bundled season cards and path definitions.
class ContentBundle {
  final SeasonPack seasons;
  final Map<String, PathDef> paths;
  const ContentBundle({required this.seasons, required this.paths});

  /// Reads every JSON under `assets/content/seasons/` (each an array of
  /// cards) and `assets/content/paths/` (one path each).
  static Future<ContentBundle> load(AssetBundle bundle) async {
    final assets = (await AssetManifest.loadFromAssetBundle(
      bundle,
    )).listAssets();
    Future<List<Object?>> read(String dir) => Future.wait([
      for (final a in assets)
        if (a.startsWith(dir) && a.endsWith('.json'))
          bundle.loadString(a).then(jsonDecode),
    ]);
    final seasons = await read('assets/content/seasons/');
    final paths = [
      for (final j in await read('assets/content/paths/'))
        PathDef.fromJson((j as Map).cast()),
    ];
    return ContentBundle(
      seasons: SeasonPack.fromJsonList([
        for (final l in seasons)
          for (final j in l as List) (j as Map).cast<String, Object?>(),
      ]),
      paths: {for (final p in paths) p.id: p},
    );
  }
}

/// Builds a [DayContext] for any Mizan day from in-memory snapshots: the
/// complete effective history (R80) and every item history. Synchronous:
/// loading a day touches no table.
class DayContextLoader {
  final DayClock clock;
  final Map<String, ItemHistory> items;
  final EffectiveEvents events;
  final SeasonPack seasons;
  const DayContextLoader({
    required this.clock,
    required this.items,
    required this.events,
    required this.seasons,
  });

  DayContext load(CivilDate mizanDay) => DayContext(
    clock: clock,
    mizanDay: mizanDay,
    items: items,
    events: events,
    seasons: seasons,
  );
}
