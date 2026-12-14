import 'dart:convert';
import 'dart:io';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

void main() {
  test('every path content file parses, validates and has both languages', () {
    final files = Directory('../../assets/content/paths')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList();
    expect(files, isNotEmpty);
    for (final f in files) {
      final def = PathDef.fromJson(
        (jsonDecode(f.readAsStringSync()) as Map).cast(),
      );
      expect(def.validate(), isEmpty, reason: f.path);
      expect(f.uri.pathSegments.last, '${def.id}.json');
      for (final t in [
        def.title,
        for (final r in def.rungs) ...[
          r.title,
          for (final s in r.steps) s.title,
        ],
      ]) {
        expect(t['en'], isNotEmpty, reason: '${f.path}: $t');
        expect(t['ar'], isNotEmpty, reason: '${f.path}: $t');
      }
    }
  });

  test('season content files parse and validate', () {
    final files = Directory('../../assets/content/seasons')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList();
    expect(files, isNotEmpty);
    final pack = SeasonPack.fromJsonList([
      for (final f in files)
        for (final j in jsonDecode(f.readAsStringSync()) as List)
          (j as Map).cast<String, Object?>(),
    ]);
    expect(pack.cards, isNotEmpty);
    expect(pack.validate(), isEmpty);
  });
}
