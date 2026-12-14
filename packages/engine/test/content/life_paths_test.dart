import 'dart:convert';
import 'dart:io';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

Map<String, Object?> _json(String f) =>
    (jsonDecode(File('../../assets/content/$f').readAsStringSync()) as Map)
        .cast();

String _fill(String t, Map<String, String> v) =>
    v.entries.fold(t, (s, e) => s.replaceAll('{${e.key}}', e.value));

void main() {
  test('life paths validate, are life, and are named by their id', () {
    for (final id in ['walking_steps', 'reading_pages', 'sleep_bedtime']) {
      final p = PathDef.fromJson(_json('paths/$id.json'));
      expect(p.id, id);
      expect(p.habitClass, HabitClass.life, reason: id);
      expect(p.validate(), isEmpty, reason: id);
    }
  });

  test('units and measures', () {
    PathDef p(String id) => PathDef.fromJson(_json('paths/$id.json'));
    expect(p('walking_steps').unit, 'steps');
    expect(p('reading_pages').unit, 'pages');
    expect(
      p(
        'reading_pages',
      ).rungs.every((r) => r.measure == RungMeasure.cumulative),
      isTrue,
    );
    expect(p('sleep_bedtime').unit, 'nights');
    expect(
      p('sleep_bedtime').rungs.every((r) => r.measure == RungMeasure.frequency),
      isTrue,
    );
  });

  test('custom-path copy fills every placeholder in en and ar', () {
    final c = CopyPack.fromJson({'paths': _json('copy/paths.json')});
    expect(c.validate(), isEmpty);
    final path = generateCustomPath(
      id: 'x',
      unit: 'visits',
      floor: 1,
      cadence: NaturalUnit.week,
    );
    for (final lang in ['en', 'ar']) {
      for (final r in path.rungs) {
        final t = _fill(c.customRung[lang]!, {
          'target': '${r.target.toInt()}',
          'unit': 'visits',
          'period': 'month',
        });
        expect(t, isNotEmpty);
        expect(t, isNot(contains('{')), reason: t);
        for (final s in r.steps) {
          final u = _fill(c.customStep[lang]!, {
            'target': '${s.target.toInt()}',
            'unit': 'visits',
          });
          expect(u, isNot(contains('{')), reason: u);
        }
      }
    }
  });

  test('copy has no shame words', () {
    final shame = RegExp(
      r"\b(late|overdue|missed out|don't break|at risk)\b|متأخر|فاتك|لا تقطع|تأخرت|خسرت",
      caseSensitive: false,
    );
    expect(
      shame.hasMatch(
        File('../../assets/content/copy/paths.json').readAsStringSync(),
      ),
      isFalse,
    );
  });
}
