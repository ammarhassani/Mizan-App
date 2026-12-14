import 'dart:convert';
import 'dart:io';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

import 'year_check.dart';

PathDef load(String id) => PathDef.fromJson(
  (jsonDecode(File('../../assets/content/paths/$id.json').readAsStringSync())
          as Map)
      .cast(),
);

void main() {
  const ids = [
    'qiyam',
    'rawatib',
    'duha',
    'adhkar_morning',
    'adhkar_evening',
    'tasbih_after_prayer',
    'fast_mon_thu',
    'ayyam_al_beed_path',
  ];

  test('every worship path parses, validates and is named by its id', () {
    for (final id in ids) {
      final p = load(id);
      expect(p.id, id);
      expect(p.habitClass, HabitClass.worshipVoluntary, reason: id);
      expect(p.validate(), isEmpty, reason: id);
    }
  });

  test('fast_mon_thu can never be set past alternate days', () {
    final c = load('fast_mon_thu').ceilings;
    expect(c.maxUnitsPer, 1);
    expect(c.perDays, 2);
    expect(c.allows(7), isFalse, reason: 'a daily fast');
    expect(c.allows(4), isFalse, reason: 'more than every other day');
  });

  test('rawatib floors never exceed 12 a day', () {
    final p = load('rawatib');
    expect(p.ceilings.maxDailyAmount, 12);
    expect(p.floors.every((f) => f <= 12), isTrue);
    expect(p.ceilings.allows(13), isFalse);
  });

  test('the White Days count per Hijri month (R6)', () {
    expect(load('ayyam_al_beed_path').rungs.map((r) => r.period).toSet(), {
      NaturalUnit.hijriMonth,
    });
  });

  test('tasbih cites both forms: 33/33/34 and 33×3 + tahlil (R7)', () {
    expect(load('tasbih_after_prayer').references, [
      'Muslim 596',
      'Muslim 597',
    ]);
  });

  test('qiyam climbs 2 rak\'ahs, then 10, 100 and 1,000 verses '
      '(Abu Dawud 1398)', () {
    final p = load('qiyam');
    expect(p.references, contains('Abu Dawud 1398'));
    expect(p.floors, [10, 100, 1000]);
    expect([for (final r in p.rungs) r.target], [3, 100, 1000, 10000]);
  });

  group('year check', () {
    Item habit(String id, Timing t, RepeatRule r, Set<String> tags) => Item(
      id: id,
      kind: ItemKind.habit,
      name: id,
      timings: [t],
      repeat: r,
      startDate: civilOf(const HijriDate(1447, 12, 1)),
      habitClass: HabitClass.worshipVoluntary,
      tags: tags,
    );
    List<String> check(List<Item> items) => yearCheck([
      for (final i in items) ItemHistory(i.id, [ItemRevision(i.startDate, i)]),
    ]);

    test('flags a voluntary prayer at sunrise + 5 min', () {
      final bad = check([
        habit(
          'sunrise_prayer',
          const FixedTiming(
            AnchorOffsetRef(SunriseAnchor(), Duration(minutes: 5)),
          ),
          const DailyRepeat(),
          {kTagPrayer},
        ),
      ]);
      expect(bad, isNotEmpty);
      expect(bad.every((v) => v.contains('disliked time')), isTrue);
    });

    // Task 5 put the Eid/Tashriq guard into `isDueOn`, so a fast due on
    // 1 Shawwal never reaches an occurrence: the check stays as a net.
    test('a fast due on 1 Shawwal is held back by the engine', () {
      final first = habit(
        'first_of_month_fast',
        const AnytimeTiming(AnytimePeriod.day),
        const MonthlyHijriRepeat({1}),
        {kTagFast},
      );
      expect(check([first]), isEmpty);
      final clock = DayClock(
        const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
        PrayerSettings.defaults(method: CalcMethod.ummAlQura),
      );
      bool due(int month) => isDueOn(
        ItemHistory(first.id, [ItemRevision(first.startDate, first)]),
        civilOf(HijriDate(1448, month, 1)),
        clock: clock,
        events: EffectiveEvents(const []),
        all: const {},
        weekStart: DateTime.saturday,
      );
      expect(due(10), isFalse);
      expect(due(11), isTrue);
    });

    // R8: the Fajr Sunnah is prayed after dawn, before the obligatory prayer
    // (Muslim 723), so it alone may start in [Fajr, sunrise).
    Item atFajr(
      String id,
      Set<String> tags, {
      AnchorRef anchor = const PrayerStartAnchor(PrayerId.fajr),
      int minutes = 10,
    }) => habit(
      id,
      FixedTiming(AnchorOffsetRef(anchor, Duration(minutes: minutes))),
      const DailyRepeat(),
      tags,
    );

    test('flags an untagged prayer at Fajr + 10 min', () {
      expect(
        check([
          atFajr('dawn_prayer', {kTagPrayer}),
        ]),
        isNotEmpty,
      );
    });

    test('passes the Fajr Sunnah at Fajr + 10 min', () {
      expect(
        check([
          atFajr('fajr_sunnah', {kTagPrayer, kTagFajrSunnah}),
        ]),
        isEmpty,
      );
    });

    test('flags the Fajr Sunnah at sunrise + 5 min', () {
      expect(
        check([
          atFajr(
            'fajr_sunnah',
            {kTagPrayer, kTagFajrSunnah},
            anchor: const SunriseAnchor(),
            minutes: 5,
          ),
        ]),
        isNotEmpty,
      );
    });

    test('passes a prayer after Isha and a fast on the 14th', () {
      expect(
        check([
          habit(
            'night_prayer',
            const AfterEventTiming(PrayerStartAnchor(PrayerId.isha)),
            const DailyRepeat(),
            {kTagPrayer, kTagNight},
          ),
          habit(
            'mid_month_fast',
            const AnytimeTiming(AnytimePeriod.day),
            const MonthlyHijriRepeat({14}),
            {kTagFast},
          ),
        ]),
        isEmpty,
      );
    });
  });
}
