import 'dart:convert';
import 'dart:io';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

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
    for (final lang in ['en', 'ar']) {
      expect(c.customRung[lang], contains('{period}'));
    }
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

  test('copy and life paths have no shame words', () {
    final shame = RegExp(
      r"\b(late|overdue|missed out|don't break|at risk)\b|متأخر|فاتك|لا تقطع|تأخرت|خسرت",
      caseSensitive: false,
    );
    for (final f in [
      'copy/paths.json',
      'paths/walking_steps.json',
      'paths/reading_pages.json',
      'paths/sleep_bedtime.json',
    ]) {
      expect(
        shame.hasMatch(File('../../assets/content/$f').readAsStringSync()),
        isFalse,
        reason: f,
      );
    }
  });

  test('no rung or step target exceeds what its period can hold', () {
    for (final f in Directory('../../assets/content/paths').listSync()) {
      if (f is! File || !f.path.endsWith('.json')) continue;
      final p = PathDef.fromJson(
        (jsonDecode(f.readAsStringSync()) as Map).cast(),
      );
      for (final r in p.rungs) {
        if (r.measure == RungMeasure.frequency) {
          final cap = switch (r.period) {
            NaturalUnit.week => 7,
            NaturalUnit.month => 28,
            NaturalUnit.hijriMonth => 29,
            _ => throw StateError('${p.id} ${r.id}: no period'),
          };
          expect(r.target, lessThanOrEqualTo(cap), reason: '${p.id} ${r.id}');
        }
        for (final s in r.steps) {
          expect(s.target, lessThanOrEqualTo(r.target), reason: p.id);
        }
      }
    }
  });

  group('rung 0 can be completed', () {
    late DayClock clock;
    late tz.Location rz;
    setUpAll(() {
      initEngineTimeZones();
      rz = tz.getLocation('Asia/Riyadh');
      clock = DayClock(
        const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
        PrayerSettings.defaults(method: CalcMethod.ummAlQura),
      );
    });

    for (final id in ['walking_steps', 'reading_pages', 'sleep_bedtime']) {
      test(id, () {
        final def = PathDef.fromJson(_json('paths/$id.json'));
        const start = CivilDate(2026, 11, 1);
        final item = Item(
          id: id,
          kind: ItemKind.habit,
          name: id,
          timings: const [AnytimeTiming(AnytimePeriod.day)],
          repeat: const DailyRepeat(),
          startDate: start,
          habitClass: HabitClass.life,
        );
        final r0 = def.rungs.first;
        final cumulative = r0.measure == RungMeasure.cumulative;
        // Frequency: every day for two weeks; cumulative: one big session.
        final evs = [
          for (var k = 0; k < (cumulative ? 1 : 14); k++)
            clock.stamp(
              id: '$id-\$k',
              at: tz.TZDateTime(rz, 2026, 11, 1 + k, 12),
              ref: ItemRef.item(id),
              kind: EventKind.done,
              amount: cumulative ? r0.target : null,
            ),
        ];
        final out = pathProgress(
          def,
          PathEnrollment(
            itemId: id,
            pathId: id,
            contentVersion: def.version,
            floor: def.floors.first,
            startedOn: start,
          ),
          item: ItemHistory(id, [ItemRevision(start, item)]),
          events: EffectiveEvents(evs),
          clock: clock,
          today: const CivilDate(2026, 11, 20),
        );
        expect(out.completedRungs, greaterThanOrEqualTo(1));
      });
    }
  });
}
