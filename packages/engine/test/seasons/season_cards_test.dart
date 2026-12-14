import 'dart:convert';
import 'dart:io';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  const loc = GeoLocation(24.7136, 46.6753, 'Asia/Riyadh');
  late DayClock clock;
  late SeasonPack pack;
  final none = EffectiveEvents([]);

  setUpAll(() {
    initEngineTimeZones();
    clock = DayClock(
      loc,
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
    pack = SeasonPack.fromJsonList([
      for (final n in ['weekly', 'monthly', 'annual'])
        for (final j
            in jsonDecode(
                  File(
                    '../../assets/content/seasons/$n.json',
                  ).readAsStringSync(),
                )
                as List)
          (j as Map).cast<String, Object?>(),
    ]);
  });

  List<SeasonCard> cards(
    CivilDate d, {
    DayClock? c,
    List<StatePeriod> periods = const [],
    EffectiveEvents? events,
  }) => seasonCardsFor(
    d,
    pack: pack,
    clock: c ?? clock,
    periods: periods,
    events: events ?? none,
  );

  Set<String> ids(List<SeasonCard> l) => {for (final c in l) c.defId};

  test('Tashriq suppresses Ayyam al-Beed on 13 Dhul Hijjah', () {
    const d = CivilDate(2027, 5, 19);
    expect(clock.hijriDaytime(d), const HijriDate(1448, 12, 13));
    expect(ids(cards(d)), isNot(contains('ayyam_al_beed')));
  });

  test('Eid al-Fitr: taper card, no fast card', () {
    final l = cards(const CivilDate(2027, 3, 9));
    expect(ids(l), contains('eid_taper'));
    expect(l.where((c) => c.isFast), isEmpty);
  });

  test('last ten nights appear from the Maghrib before', () {
    const d = CivilDate(2027, 2, 27);
    final c = cards(d).singleWhere((c) => c.defId == 'last_ten_night');
    expect(c.visibleFrom, clock.prayerDay(d).start[PrayerId.maghrib]);
    expect(c.hijri.day, 21);
    expect(
      ids(cards(const CivilDate(2027, 2, 26))),
      isNot(contains('last_ten_night')),
    );
  });

  SeasonPack everyDay() => SeasonPack([
    SeasonCardDef(
      id: 'every_day',
      layer: SeasonLayer.annual,
      trigger: HijriDaysTrigger(null, [for (var i = 1; i <= 30; i++) i]),
      isFast: true,
    ),
  ]);

  List<SeasonCard> everyDayOn(CivilDate d) => seasonCardsFor(
    d,
    pack: everyDay(),
    clock: clock,
    periods: const [],
    events: none,
  );

  test('no fast on 1 Shawwal, fast on 2 Shawwal', () {
    expect(clock.hijriDaytime(const CivilDate(2027, 3, 9)).day, 1);
    expect(everyDayOn(const CivilDate(2027, 3, 9)), isEmpty);
    expect(everyDayOn(const CivilDate(2027, 3, 10)), isNotEmpty);
  });

  test('Eid al-Adha and Tashriq forbid fasts; Arafah allowed', () {
    for (final day in [10, 11, 12, 13]) {
      final d = CivilDate(2027, 5, 6 + day);
      expect(clock.hijriDaytime(d).day, day);
      expect(everyDayOn(d), isEmpty, reason: '$day');
    }
    const arafahDay = CivilDate(2027, 5, 15);
    expect(clock.hijriDaytime(arafahDay).day, 9);
    final arafah = cards(arafahDay);
    expect(ids(arafah), contains('arafah'));
    expect(ids(arafah), isNot(contains('dhul_hijjah_ten')));
  });

  test('14 and 15 Dhul Hijjah still show ayyam_al_beed', () {
    for (final d in [
      const CivilDate(2027, 5, 20),
      const CivilDate(2027, 5, 21),
    ]) {
      expect(ids(cards(d)), contains('ayyam_al_beed'), reason: '$d');
    }
  });

  test('a Ramadan Monday shows ramadan_fast, not fast_monday', () {
    const d = CivilDate(2027, 2, 15);
    expect(d.weekday, DateTime.monday);
    expect(clock.hijriDaytime(d).month, 9);
    expect(
      [
        for (final c in cards(d))
          if (c.isFast) c.defId,
      ],
      ['ramadan_fast'],
    );
  });

  test('suhoor_monday shows from Maghrib on Sunday', () {
    const sun = CivilDate(2027, 4, 11);
    expect(sun.weekday, DateTime.sunday);
    expect(clock.hijriDaytime(sun.addDays(1)).month, 11);
    final c = cards(sun).singleWhere((c) => c.defId == 'suhoor_monday');
    expect(c.visibleFrom, clock.prayerDay(sun).start[PrayerId.maghrib]);
    expect(c.visibleUntil, clock.prayerDay(sun).nextFajr);
    expect(
      ids(cards(const CivilDate(2027, 4, 12))),
      isNot(contains('suhoor_monday')),
    );
  });

  test('no voluntary suhoor card before a Ramadan day (R86)', () {
    // 30 Sha'ban (the eve of Ramadan) and 7 Ramadan are Sundays.
    for (final sun in const [CivilDate(2027, 2, 7), CivilDate(2027, 2, 14)]) {
      expect(sun.weekday, DateTime.sunday);
      expect(clock.hijriDaytime(sun.addDays(1)).month, 9);
      expect(ids(cards(sun)), isNot(contains('suhoor_monday')), reason: '$sun');
    }
    expect(ids(cards(const CivilDate(2027, 2, 14))), contains('ramadan_fast'));
  });

  test('suhoor_monday stays before an Ayyam al-Beed Monday (R86)', () {
    const sun = CivilDate(2027, 8, 15);
    expect(sun.weekday, DateTime.sunday);
    expect(clock.hijriDaytime(sun.addDays(1)), const HijriDate(1449, 3, 14));
    expect(ids(cards(sun.addDays(1))), contains('ayyam_al_beed'));
    expect(ids(cards(sun)), contains('suhoor_monday'));
  });

  group('states', () {
    const mon = CivilDate(2027, 4, 12);
    StatePeriod p(StateType t) => StatePeriod(
      type: t,
      startUtc: DateTime.utc(2027, 4, 1),
      endUtc: DateTime.utc(2027, 4, 20),
    );
    test('excused hides, travelling marks optional', () {
      expect(mon.weekday, DateTime.monday);
      expect(ids(cards(mon)), contains('fast_monday'));
      expect(
        ids(cards(mon, periods: [p(StateType.excused)])),
        isNot(contains('fast_monday')),
      );
      final c = cards(
        mon,
        periods: [p(StateType.travelling)],
      ).singleWhere((c) => c.defId == 'fast_monday');
      expect(c.optional, isTrue);
    });
  });

  group('Sha\'ban guard (D5)', () {
    // 16 Sha'ban 1448 is Sunday 2027-01-24.
    const sun = CivilDate(2027, 1, 24), mon = CivilDate(2027, 1, 25);
    const thu = CivilDate(2027, 1, 28);
    LogEvent fasted(String id, CivilDate d) => clock.stamp(
      id: '$id ${d.toIso()}',
      at: tz.TZDateTime(
        tz.getLocation('Asia/Riyadh'),
        d.year,
        d.month,
        d.day,
        10,
      ),
      ref: ItemRef.season(id),
      kind: EventKind.done,
    );
    EffectiveEvents mondays(List<int> days) => EffectiveEvents([
      for (final d in days)
        fasted(
          'fast_monday',
          CivilDate(d > 20 ? 2026 : 2027, d > 20 ? 12 : 1, d),
        ),
    ]);

    test('no one starts the weekday fasts after mid-Sha\'ban', () {
      expect(clock.hijriDaytime(sun), const HijriDate(1448, 8, 16));
      expect(ids(cards(sun)), isNot(contains('suhoor_monday')));
      expect(ids(cards(mon)), isNot(contains('fast_monday')));
      expect(ids(cards(thu.addDays(-1))), isNot(contains('suhoor_thursday')));
      expect(ids(cards(thu)), isNot(contains('fast_thursday')));
      // Up to the middle of the month they show.
      expect(ids(cards(const CivilDate(2027, 1, 18))), contains('fast_monday'));
      expect(
        ids(cards(const CivilDate(2027, 1, 17))),
        contains('suhoor_monday'),
      );
    });

    test('one who already fasts that weekday keeps going', () {
      final e = mondays([4, 11]);
      expect(ids(cards(sun, events: e)), contains('suhoor_monday'));
      expect(ids(cards(mon, events: e)), contains('fast_monday'));
      // Through the last Monday of Sha'ban.
      expect(
        ids(cards(const CivilDate(2027, 2, 1), events: e)),
        contains('fast_monday'),
      );
      // Mondays say nothing about Thursdays.
      expect(ids(cards(thu, events: e)), isNot(contains('fast_thursday')));
    });

    test('an undone log does not count', () {
      final undone = clock.stamp(
        id: 'undo',
        at: tz.TZDateTime(tz.getLocation('Asia/Riyadh'), 2027, 1, 11, 11),
        ref: ItemRef.season('fast_monday'),
        kind: EventKind.undo,
        payload: {
          'eventId': 'fast_monday ${const CivilDate(2027, 1, 11).toIso()}',
        },
      );
      final e = EffectiveEvents([
        ...mondays([4, 11]).events,
        undone,
      ]);
      expect(ids(cards(mon, events: e)), isNot(contains('fast_monday')));
    });

    test('follows the Hijri offset', () {
      // Offset -1: Monday 2027-02-08 is 30 Sha'ban, not 1 Ramadan, and the
      // 28 days end at Monday 2027-01-25 (16 Sha'ban).
      final back = DayClock(
        loc,
        PrayerSettings.defaults(
          method: CalcMethod.ummAlQura,
        ).copyWith(hijriOffsetDays: -1),
      );
      const feb8 = CivilDate(2027, 2, 8);
      expect(back.hijriDaytime(feb8), const HijriDate(1448, 8, 30));
      expect(ids(cards(feb8, c: back)), isNot(contains('fast_monday')));
      expect(
        ids(cards(feb8, c: back, events: mondays([11, 18]))),
        contains('fast_monday'),
      );
      // Without the offset that day is Ramadan's.
      expect(
        ids(cards(feb8, events: mondays([11, 18]))),
        allOf(contains('ramadan_fast'), isNot(contains('fast_monday'))),
      );
    });

    test('once, or more than 28 days before, is not regular', () {
      expect(
        ids(cards(mon, events: mondays([11]))),
        isNot(contains('fast_monday')),
      );
      // 21 Dec is 34 days before 16 Sha'ban.
      expect(
        ids(cards(mon, events: mondays([21, 11]))),
        isNot(contains('fast_monday')),
      );
      expect(
        ids(cards(mon, events: mondays([28, 11]))),
        contains('fast_monday'),
      );
    });
  });

  test('kahf_friday runs from Friday Fajr to Friday Maghrib (D4)', () {
    const fri = CivilDate(2026, 12, 18);
    final pd = clock.prayerDay(fri);
    final kahf = cards(fri).singleWhere((c) => c.defId == 'kahf_friday');
    expect(kahf.visibleFrom, pd.start[PrayerId.fajr]);
    expect(kahf.visibleUntil, pd.start[PrayerId.maghrib]);
    // Regression guard (passed before D4 too): never from Thursday night.
    expect(ids(cards(fri.addDays(-1))), isNot(contains('kahf_friday')));
    // Regression guard: other day cards still run to the next Fajr.
    final fast = cards(
      const CivilDate(2026, 12, 14),
    ).singleWhere((c) => c.defId == 'fast_monday');
    expect(
      fast.visibleUntil,
      clock.prayerDay(const CivilDate(2026, 12, 14)).nextFajr,
    );
  });

  test('a Maghrib end is a day card\'s only (D4)', () {
    SeasonCardDef def({bool night = false}) => SeasonCardDef(
      id: 'k',
      layer: SeasonLayer.weekly,
      trigger: const WeekdayTrigger(DateTime.friday),
      night: night,
      untilMaghrib: true,
      title: const {'en': 'a', 'ar': 'b'},
      references: const ['x'],
    );
    expect(SeasonPack([def()]).validate(), isEmpty);
    expect(SeasonPack([def(night: true)]).validate(), isNotEmpty);
  });

  test('excused hides kahf_friday only when Quran is set aside (R81)', () {
    const fri = CivilDate(2026, 12, 18);
    expect(fri.weekday, DateTime.friday);
    final excused = StatePeriod(
      type: StateType.excused,
      startUtc: DateTime.utc(2026, 12, 17, 9),
    );
    DayClock withQuran(bool q) => DayClock(
      loc,
      PrayerSettings.defaults(
        method: CalcMethod.ummAlQura,
      ).copyWith(quranInExcused: q),
    );
    expect(pack.cards.singleWhere((c) => c.id == 'kahf_friday').tags, {
      kTagQuran,
    });
    expect(
      ids(cards(fri, c: withQuran(true), periods: [excused])),
      isNot(contains('kahf_friday')),
    );
    expect(
      ids(cards(fri, c: withQuran(false), periods: [excused])),
      contains('kahf_friday'),
    );
    expect(ids(cards(fri, c: withQuran(true))), contains('kahf_friday'));
    final prayer = SeasonPack([
      const SeasonCardDef(
        id: 'p',
        layer: SeasonLayer.weekly,
        trigger: WeekdayTrigger(DateTime.friday),
        tags: {kTagPrayer},
      ),
    ]);
    List<SeasonCard> onFri(List<StatePeriod> ps) => seasonCardsFor(
      fri,
      pack: prayer,
      clock: withQuran(false),
      periods: ps,
      events: none,
    );
    expect(onFri([excused]), isEmpty);
    expect(onFri(const []), hasLength(1));
  });

  test('shawwal_six disappears after 6 done', () {
    const d = CivilDate(2027, 3, 20);
    expect(clock.hijriDaytime(d).month, 10);
    LogEvent done(int i) => clock.stamp(
      id: 'e$i',
      at: tz.TZDateTime(clock.loc.zone, 2027, 3, 11 + i, 12),
      ref: const ItemRef.season('shawwal_six'),
      kind: EventKind.done,
    );
    expect(
      ids(
        cards(
          d,
          events: EffectiveEvents([for (var i = 0; i < 5; i++) done(i)]),
        ),
      ),
      contains('shawwal_six'),
    );
    expect(
      ids(
        cards(
          d,
          events: EffectiveEvents([for (var i = 0; i < 6; i++) done(i)]),
        ),
      ),
      isNot(contains('shawwal_six')),
    );
  });

  test('card JSON: unknown keys rejected, isFast and night required (R89)', () {
    Map<String, Object?> j() => {
      'id': 'k',
      'layer': 'weekly',
      'trigger': {'type': 'weekday', 'weekday': 5},
      'isFast': false,
      'night': false,
      'title': {'en': 'K', 'ar': 'ك'},
      'references': ['r'],
      'x-review': 'scholar',
    };
    expect(SeasonCardDef.fromJson(j()).id, 'k');
    expect(SeasonCardDef.fromJson(j()).untilMaghrib, isFalse);
    expect(
      SeasonCardDef.fromJson(j()..['untilMaghrib'] = true).untilMaghrib,
      isTrue,
    );
    expect(
      () => SeasonCardDef.fromJson(j()..['isfast'] = true),
      throwsFormatException,
    );
    expect(
      () => SeasonCardDef.fromJson(
        j()..['trigger'] = {'type': 'weekday', 'weekday': 5, 'day': 1},
      ),
      throwsFormatException,
    );
    expect(
      () => SeasonCardDef.fromJson(j()..remove('isFast')),
      throwsFormatException,
    );
    expect(
      () => SeasonCardDef.fromJson(j()..remove('night')),
      throwsFormatException,
    );
  });

  test('hijri offset shifts Ayyam al-Beed', () {
    const d = CivilDate(2027, 4, 19); // 12 Dhul Qadah
    expect(ids(cards(d)), isNot(contains('ayyam_al_beed')));
    final shifted = DayClock(
      loc,
      PrayerSettings.defaults(
        method: CalcMethod.ummAlQura,
      ).copyWith(hijriOffsetDays: 1),
    );
    expect(ids(cards(d, c: shifted)), contains('ayyam_al_beed'));
    final back = DayClock(
      loc,
      PrayerSettings.defaults(
        method: CalcMethod.ummAlQura,
      ).copyWith(hijriOffsetDays: -1),
    );
    expect(
      ids(cards(const CivilDate(2027, 4, 20), c: back)),
      isNot(contains('ayyam_al_beed')),
    );
    expect(
      ids(cards(const CivilDate(2027, 4, 21), c: back)),
      contains('ayyam_al_beed'),
    );
  });

  test('validate: a body line needs both languages', () {
    SeasonCardDef def(Map<String, String> body) => SeasonCardDef(
      id: 'a',
      layer: SeasonLayer.weekly,
      trigger: const WeekdayTrigger(DateTime.monday),
      title: const {'en': 'a', 'ar': 'b'},
      body: body,
      references: const ['x'],
    );
    expect(
      SeasonPack([
        def(const {'en': 'a', 'ar': 'b'}),
      ]).validate(),
      isEmpty,
    );
    expect(
      SeasonPack([
        def(const {'en': 'a'}),
      ]).validate(),
      isNotEmpty,
    );
  });

  test('validate rejects Friday fast, missing titles/refs, duplicates', () {
    SeasonCardDef def(
      String id, {
      bool fast = true,
      int wd = 5,
      Map<String, String>? title,
      List<String> refs = const ['x'],
    }) => SeasonCardDef(
      id: id,
      layer: SeasonLayer.weekly,
      trigger: WeekdayTrigger(wd),
      isFast: fast,
      title: title ?? const {'en': 'a', 'ar': 'b'},
      references: refs,
    );
    expect(SeasonPack([def('a')]).validate(), isNotEmpty);
    expect(SeasonPack([def('a', fast: false)]).validate(), isEmpty);
    expect(
      SeasonPack([
        def('a', wd: 1, title: const {'en': 'a'}),
      ]).validate(),
      isNotEmpty,
    );
    expect(
      SeasonPack([def('a', wd: 1, refs: const [])]).validate(),
      isNotEmpty,
    );
    expect(
      SeasonPack([def('a', wd: 1), def('a', wd: 1)]).validate(),
      isNotEmpty,
    );
  });

  group('fresh start', () {
    const habits = {'h'};
    LogEvent credit(CivilDate d) => clock.stamp(
      id: 'c${d.toIso()}',
      at: tz.TZDateTime(clock.loc.zone, d.year, d.month, d.day, 12),
      ref: const ItemRef.item('h'),
      kind: EventKind.done,
    );
    const day1 = CivilDate(2027, 3, 9);
    SeasonCard? fresh(
      CivilDate d,
      List<LogEvent> e, {
      List<StatePeriod> periods = const [],
    }) => freshStartCard(
      d,
      clock: clock,
      events: EffectiveEvents(e),
      periods: periods,
      habitIds: habits,
    );
    test('only lapsed users, only on Hijri day 1', () {
      final old = credit(const CivilDate(2027, 2, 1));
      expect(fresh(day1, [old])?.defId, 'fresh_start');
      expect(fresh(day1, [old, credit(const CivilDate(2027, 3, 5))]), isNull);
      expect(fresh(day1, []), isNull);
      expect(fresh(const CivilDate(2027, 3, 10), [old]), isNull);
    });
    test('a state period in the last 7 days is not a lapse (R82)', () {
      final credits = [
        for (var d = 1; d <= 27; d++) credit(CivilDate(2027, 2, d)),
      ];
      // Excused from 28 Feb until the morning of Hijri day 1.
      final excused = StatePeriod(
        type: StateType.excused,
        startUtc: DateTime.utc(2027, 2, 28, 9),
        endUtc: DateTime.utc(2027, 3, 9, 3),
      );
      expect(fresh(day1, credits, periods: [excused]), isNull);
      expect(fresh(day1, credits)?.defId, 'fresh_start');
    });
  });
}
