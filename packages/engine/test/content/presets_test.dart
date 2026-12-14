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

  PresetPack habit(Map<String, Object?> j) => PresetPack.fromJson(
    {'presets': []},
    {
      'presets': [
        {
          'id': 'h',
          'title': _t,
          'habitClass': 'life',
          'unit': 'rakahs',
          'floors': [2],
          'suggestedAnchor': {'type': 'prayerStart', 'prayer': 'dhuhr'},
          ...j,
        },
      ],
    },
    {'presets': []},
  );

  test('a habit preset\'s amount type: measure unless set (tick)', () {
    final d = CivilDate(2026, 12, 14);
    expect(
      habit({}).toItem('h', id: 'x', startDate: d).amountType,
      AmountType.measure,
    );
    final tick = habit({'amountType': 'tick'});
    expect(tick.habits.single.amountType, AmountType.tick);
    final i = tick.toItem('h', id: 'x', startDate: d);
    expect(i.amountType, AmountType.tick);
    expect(i.validate(), isEmpty);
    expect(tick.validate(), isEmpty);
    expect(() => habit({'amountType': 'tik'}), throwsArgumentError);
  });

  test('a habit preset can set timings, repeat, target, quick-adds and '
      'references', () {
    const at = {'type': 'prayerStart', 'prayer': 'dhuhr'};
    final p = habit({
      'unit': 'steps',
      'floors': [3, 4, 5],
      'target': 6000,
      'quickAdds': [1000],
      'repeat': {'type': 'timesPer', 'count': 3, 'period': 'week'},
      'timings': [
        {
          'type': 'window',
          'start': {'type': 'anchorOffset', 'anchor': at, 'offsetMinutes': 5},
          'end': {'type': 'anchorOffset', 'anchor': at, 'offsetMinutes': 60},
        },
      ],
      'references': ['Muslim 728'],
    });
    final item = p.toItem('h', id: 'x', startDate: CivilDate(2026, 12, 14));
    expect(item.target, 6000);
    expect(item.quickAdds, [1000]);
    expect(item.repeat, const TimesPerRepeat(3, RepeatPeriod.week));
    expect(item.timings, [
      const WindowTiming(
        AnchorOffsetRef(
          PrayerStartAnchor(PrayerId.dhuhr),
          Duration(minutes: 5),
        ),
        AnchorOffsetRef(
          PrayerStartAnchor(PrayerId.dhuhr),
          Duration(minutes: 60),
        ),
      ),
    ]);
    expect(p.habits.single.references, ['Muslim 728']);
    // Defaults: the first floor, the floors, daily, after the anchor.
    final d = habit({}).toItem('h', id: 'x', startDate: CivilDate(2026, 1, 1));
    expect(d.target, 2);
    expect(d.quickAdds, [2]);
    expect(d.repeat, const DailyRepeat());
    expect(d.timings, [
      const AfterEventTiming(PrayerStartAnchor(PrayerId.dhuhr)),
    ]);
  });

  test('a worship habit preset needs a path or its own references', () {
    expect(
      habit({
        'tags': ['prayer'],
      }).validate(),
      ['h: worship presets need a pathId or references'],
    );
    expect(habit({'habitClass': 'worshipVoluntary'}).validate(), hasLength(1));
    expect(
      habit({
        'tags': ['prayer'],
        'references': ['Muslim 728'],
      }).validate(),
      isEmpty,
    );
    expect(
      habit({
        'tags': ['prayer'],
        'pathId': 'rawatib',
      }).validate(),
      isEmpty,
    );
    expect(
      () => habit({'references': 'Muslim 728'}),
      throwsA(isA<TypeError>()),
    );
    expect(
      () => habit({
        'references': [728],
      }),
      throwsA(isA<TypeError>()),
    );
  });

  group('a per-floor map (R5)', () {
    const d = CivilDate(2026, 12, 14);
    Map<String, Object?> at(String prayer) => {
      'type': 'afterEvent',
      'anchor': {'type': 'prayerStart', 'prayer': prayer},
      'offsetMinutes': 0,
    };
    final timings = [at('fajr'), at('dhuhr'), at('isha')];
    PresetPack mapped(List<Object?> floors) =>
        habit({'floors': floors, 'timings': timings});

    test('each floor may set the repeat and pick timings', () {
      final p = mapped([
        {
          'floor': 1,
          'timings': [0],
          'repeat': {'type': 'timesPer', 'count': 1, 'period': 'week'},
        },
        {
          'floor': 2,
          'timings': [0, 2],
        },
        3,
      ]);
      expect(p.validate(), isEmpty);
      expect(p.habits.single.floors, [1, 2, 3]);
      Item on([double? f]) => p.toItem('h', id: 'x', startDate: d, floor: f);
      // The first floor by default.
      expect(on(), on(1));
      expect(on().timings, [
        const AfterEventTiming(PrayerStartAnchor(PrayerId.fajr)),
      ]);
      expect(on().repeat, const TimesPerRepeat(1, RepeatPeriod.week));
      expect(on().target, 1);
      expect(on(2).timings, [
        const AfterEventTiming(PrayerStartAnchor(PrayerId.fajr)),
        const AfterEventTiming(PrayerStartAnchor(PrayerId.isha)),
      ]);
      expect(on(2).repeat, const DailyRepeat());
      expect(on(2).target, 2);
      // A plain floor keeps every timing.
      expect(on(3).timings, hasLength(3));
      expect(() => on(4), throwsArgumentError);
    });

    test('strict keys; indexes in range, unique and not empty', () {
      expect(
        () => mapped([
          {
            'floor': 1,
            'timing': [0],
          },
        ]),
        throwsA(isA<FormatException>()),
      );
      List<String> errors(List<int> picked) => mapped([
        {'floor': 1, 'timings': picked},
      ]).validate();
      expect(errors([3]), [contains('timing index')]);
      expect(errors([0, 0]), [contains('timing index')]);
      expect(errors([]), [contains('timing index')]);
      expect(errors([2, 0]), isEmpty);
    });
  });

  test('an unknown preset id throws', () {
    expect(
      () => _pack().toItem('nope', id: 'a', startDate: CivilDate(2026, 1, 1)),
      throwsArgumentError,
    );
  });
}
