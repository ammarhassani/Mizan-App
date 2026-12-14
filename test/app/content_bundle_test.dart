import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/day_context_loader.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<Object?> json(String dir) => [
    for (final f in Directory(dir).listSync().whereType<File>())
      if (f.path.endsWith('.json')) jsonDecode(f.readAsStringSync()),
  ];

  test('ContentBundle.load reads every season and path asset', () async {
    final b = await ContentBundle.load(rootBundle);
    expect(b.seasons.cards.map((c) => c.id).toSet(), {
      for (final l in json('assets/content/seasons'))
        for (final j in l as List) (j as Map)['id'],
    });
    expect(b.seasons.validate(), isEmpty);
    expect(b.paths.keys.toSet(), {
      for (final j in json('assets/content/paths')) (j as Map)['id'],
    });
    expect(b.paths.values.every((p) => p.validate().isEmpty), isTrue);
    expect(b.presets.validate(), isEmpty);
    expect(b.presets.intake, isNotEmpty);
    expect(b.presets.habits, isNotEmpty);
    expect(b.presets.tasks, isNotEmpty);
    expect(b.copy.validate(), isEmpty);
  });
}
