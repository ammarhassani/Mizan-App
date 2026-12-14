import 'dart:convert';
import 'dart:io';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

Map<String, Object?> seedJson(String name) =>
    (jsonDecode(
              File('../../assets/content/paths/$name.json').readAsStringSync(),
            )
            as Map)
        .cast();

List<double> targets(RungDef r) => [for (final s in r.steps) s.target];

void main() {
  test('quran wird seed parses and validates', () {
    final q = PathDef.fromJson(seedJson('quran_wird'));
    expect(q.validate(), isEmpty);
    expect(q.id, 'quran_wird');
    expect(q.habitClass, HabitClass.worshipVoluntary);
    expect(q.unit, 'pages');
    expect(q.floors, [1, 2, 10]);
    expect(q.ceilings.maxDailyAmount, 201);
    expect(q.references, ['Abu Dawud 1394', 'Bukhari 5052']);
    expect(q.tags, {'quran'});
    expect(q.title, {'en': 'Quran wird', 'ar': 'ورد القرآن'});
    expect([for (final r in q.rungs) r.target], [20, 60, 120, 302, 604]);
    expect(q.rungs.every((r) => r.measure == RungMeasure.cumulative), isTrue);
    expect(targets(q.rungs[0]), [5, 10, 15, 20]);
    expect(targets(q.rungs[3]), [76, 151, 227, 302]); // quarters, rounded up
  });

  test('gym visits seed parses and validates', () {
    final g = PathDef.fromJson(seedJson('gym_visits'));
    expect(g.validate(), isEmpty);
    expect(g.habitClass, HabitClass.life);
    expect(g.unit, 'visits');
    expect(g.floors, [1, 2, 4]);
    expect([for (final r in g.rungs) r.target], [4, 8, 12, 15]);
    expect(g.rungs.every((r) => r.measure == RungMeasure.frequency), isTrue);
    expect(g.rungs.every((r) => r.period == NaturalUnit.month), isTrue);
    expect(targets(g.rungs[0]), [1, 2, 3, 4]);
    expect(targets(g.rungs[3]), [4, 8, 12, 15]);
  });

  test('PathDef survives a JSON string round trip (R85)', () {
    for (final def in [
      PathDef.fromJson(seedJson('quran_wird')),
      PathDef.fromJson(seedJson('gym_visits')),
      generateCustomPath(
        id: 'c',
        unit: 'visits',
        floor: 1,
        cadence: NaturalUnit.week,
      ),
    ]) {
      final json = def.toJson();
      final back = PathDef.fromJson(
        jsonDecode(jsonEncode(json)) as Map<String, Object?>,
      );
      expect(back.toJson(), json);
      expect(back.validate(), def.validate());
    }
  });

  test('a floor of 250 pages breaks the khatma ceiling', () {
    final j = seedJson('quran_wird')..['floors'] = [1, 2, 250];
    expect(PathDef.fromJson(j).validate(), contains(contains('ceiling')));
  });

  test('Dawud ceiling: over 3.5 fasts a week or 15 a month is rejected', () {
    Map<String, Object?> fasting(List<num> floors) => {
      ...seedJson('gym_visits'),
      'habitClass': 'worshipVoluntary',
      'references': ['Bukhari 1131'],
      'unit': 'fasts',
      'floors': floors,
      'ceilings': {'maxUnitsPer': 1, 'perDays': 2},
    };
    expect(PathDef.fromJson(fasting([1, 2, 3])).validate(), isEmpty);
    expect(
      PathDef.fromJson(fasting([1, 2, 4])).validate(),
      contains(contains('ceiling')),
    );
    final j = fasting([1, 2, 3]);
    final last = (j['rungs'] as List).last;
    last['target'] = 16;
    (last['steps'] as List).last['target'] = 16;
    expect(PathDef.fromJson(j).validate(), contains(contains('ceiling')));
  });

  test('validation rules', () {
    List<String> errs(void Function(Map<String, Object?> j) edit) {
      final j = seedJson('quran_wird');
      edit(j);
      return PathDef.fromJson(j).validate();
    }

    expect(errs((j) => j['floors'] = [1]), isNotEmpty);
    expect(errs((j) => j['floors'] = [1, 2, 3, 4]), isNotEmpty);
    expect(errs((j) => j['floors'] = [2, 1]), isNotEmpty);
    expect(errs((j) => j['references'] = []), isNotEmpty); // worship
    expect(errs((j) => j['title'] = {'en': 'Quran wird'}), isNotEmpty);
    expect(errs((j) => (j['rungs'] as List).first['target'] = 21), isNotEmpty);
    expect(
      errs((j) => ((j['rungs'] as List).first['steps'] as List).swap(0, 1)),
      isNotEmpty,
    );
    // A life path needs no references.
    expect(
      errs((j) {
        j['habitClass'] = 'life';
        j['references'] = [];
      }),
      isEmpty,
    );
  });

  test('unknown keys are rejected, x-review allowed (R89)', () {
    expect(
      PathDef.fromJson(seedJson('quran_wird')..['x-review'] = 'scholar').id,
      'quran_wird',
    );
    expect(
      () => PathDef.fromJson(seedJson('quran_wird')..['ceiling'] = {}),
      throwsFormatException,
    );
    final rung = seedJson('gym_visits');
    (rung['rungs'] as List).first['targt'] = 4;
    expect(() => PathDef.fromJson(rung), throwsFormatException);
    final step = seedJson('gym_visits');
    ((step['rungs'] as List).first['steps'] as List).first['note'] = '';
    expect(() => PathDef.fromJson(step), throwsFormatException);
    final ceiling = seedJson('quran_wird');
    (ceiling['ceilings'] as Map)['maxDaily'] = 1;
    expect(() => PathDef.fromJson(ceiling), throwsFormatException);
  });

  test('quran and fast worship paths need a Sunnah ceiling (R89)', () {
    List<String> errs(Map<String, Object?> j) => PathDef.fromJson(j).validate();
    expect(
      errs(seedJson('quran_wird')..remove('ceilings')),
      contains(contains('ceiling')),
    );
    expect(
      errs(seedJson('quran_wird')..['ceilings'] = {}),
      contains(contains('ceiling')),
    );
    final fast = {
      ...seedJson('gym_visits'),
      'habitClass': 'worshipVoluntary',
      'references': ['Bukhari 1131'],
      'tags': ['fast'],
      // Gym's top floor (4 a week) is over the fast ceiling of 3.5.
      'floors': [1, 2, 3],
    };
    expect(errs(fast), contains(contains('ceiling')));
    expect(
      errs({
        ...fast,
        'ceilings': {'maxUnitsPer': 1, 'perDays': 2},
      }),
      isEmpty,
    );
    // A life path needs none.
    expect(errs(seedJson('gym_visits')), isEmpty);
  });

  test(
    'frequency rungs may count per Hijri month, under the same cap (R6)',
    () {
      Map<String, Object?> hijri(num target) {
        final j = {
          ...seedJson('gym_visits'),
          'ceilings': {'maxUnitsPer': 1, 'perDays': 2},
          'floors': [1, 2, 3],
        };
        final last = (j['rungs'] as List).last;
        last['period'] = 'hijriMonth';
        last['target'] = target;
        (last['steps'] as List).last['target'] = target;
        return j;
      }

      expect(PathDef.fromJson(hijri(15)).validate(), isEmpty);
      expect(
        PathDef.fromJson(hijri(16)).validate(),
        contains(contains('ceiling')),
      );
      final day = seedJson('gym_visits');
      (day['rungs'] as List).first['period'] = 'day';
      expect(PathDef.fromJson(day).validate(), contains(contains('period')));
    },
  );

  test('unknown enum names throw FormatException', () {
    expect(
      () => PathDef.fromJson(seedJson('quran_wird')..['habitClass'] = 'fard'),
      throwsFormatException,
    );
    final j = seedJson('gym_visits');
    (j['rungs'] as List).first['period'] = 'year';
    expect(() => PathDef.fromJson(j), throwsFormatException);
  });

  test('custom path: monthly ladders with quarter steps', () {
    final daily = generateCustomPath(
      id: 'c1',
      unit: 'walks',
      floor: 1,
      cadence: NaturalUnit.day,
    );
    expect(daily.validate(), isEmpty);
    expect(daily.habitClass, HabitClass.life);
    expect(daily.floors, [1, 2]);
    expect(
      [for (final r in daily.rungs) r.id],
      ['r0', 'r1', 'r2', 'r3', 'r4', 'r5'],
    );
    expect([for (final r in daily.rungs) r.target], [8, 12, 16, 20, 24, 28]);
    expect(daily.rungs.every((r) => r.period == NaturalUnit.month), isTrue);
    expect(targets(daily.rungs[0]), [2, 4, 6, 8]);

    final weekly = generateCustomPath(
      id: 'c2',
      unit: 'visits',
      floor: 1,
      cadence: NaturalUnit.week,
    );
    expect(weekly.validate(), isEmpty);
    expect([for (final r in weekly.rungs) r.target], [4, 8, 12, 15]);
    expect(targets(weekly.rungs[0]), [1, 2, 3, 4]);
    expect(targets(weekly.rungs[3]), [4, 8, 12, 15]);
    expect(
      [
        for (final r in generateCustomPath(
          id: 'c3',
          unit: 'x',
          floor: 1,
          cadence: NaturalUnit.month,
        ).rungs)
          r.target,
      ],
      [4, 8, 12, 15],
    );
  });
}

extension on List {
  void swap(int a, int b) {
    final t = this[a];
    this[a] = this[b];
    this[b] = t;
  }
}
