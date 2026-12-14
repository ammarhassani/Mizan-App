import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

const _t = {'en': 'T', 'ar': 'ع'};

PresetPack _pack({Map<String, Object?>? extra}) => PresetPack.fromJson(
  {
    'presets': [
      {
        'id': 'water',
        'title': _t,
        'amountType': 'measure',
        'unit': 'ml',
        'target': 2000,
        'quickAdds': [250, 500],
        'critical': false,
        'tags': <String>[],
        'x-review': ['native-arabic'],
        ...?extra,
      },
    ],
  },
  {
    'presets': [
      {
        'id': 'wird',
        'title': _t,
        'habitClass': 'worshipVoluntary',
        'unit': 'pages',
        'floors': [1, 2],
        'suggestedAnchor': {'type': 'prayerEnd', 'prayer': 'fajr'},
        'pathId': 'quran_wird',
        'tags': ['quran'],
      },
    ],
  },
  {
    'presets': [
      {
        'id': 'doctor',
        'title': _t,
        'timed': true,
        'durationMinutes': 45,
        'reminderLeadMinutes': 60,
      },
    ],
  },
);

void main() {
  test('minimal presets parse and build valid items', () {
    final p = _pack();
    expect(p.validate(), isEmpty);
    final d = CivilDate(2026, 12, 14);
    for (final id in ['water', 'wird', 'doctor']) {
      final item = p.toItem(id, id: 'x-$id', startDate: d);
      expect(item.validate(), isEmpty, reason: id);
    }
    expect(p.toItem('wird', id: 'a', startDate: d).habitClass, isNotNull);
    expect(p.habits.single.pathId, 'quran_wird');
    expect(p.tasks.single.duration, const Duration(minutes: 45));
  });

  test('an unknown key throws', () {
    expect(() => _pack(extra: {'targt': 1}), throwsA(isA<FormatException>()));
  });

  test('an unknown preset id throws', () {
    expect(
      () => _pack().toItem('nope', id: 'a', startDate: CivilDate(2026, 1, 1)),
      throwsArgumentError,
    );
  });
}
