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

  test('suhoor_monday shows from Maghrib on Sunday', () {
    const sun = CivilDate(2027, 2, 21);
    expect(sun.weekday, DateTime.sunday);
    final c = cards(sun).singleWhere((c) => c.defId == 'suhoor_monday');
    expect(c.visibleFrom, clock.prayerDay(sun).start[PrayerId.maghrib]);
    expect(c.visibleUntil, clock.prayerDay(sun).nextFajr);
    expect(
      ids(cards(const CivilDate(2027, 2, 22))),
      isNot(contains('suhoor_monday')),
    );
  });

  group('states', () {
    const mon = CivilDate(2027, 4, 5);
    StatePeriod p(StateType t) => StatePeriod(
      type: t,
      startUtc: DateTime.utc(2027, 4, 1),
      endUtc: DateTime.utc(2027, 4, 10),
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

  test('hijri offset shifts Ayyam al-Beed', () {
    const d = CivilDate(2027, 2, 19); // 12 Ramadan
    expect(ids(cards(d)), isNot(contains('ayyam_al_beed')));
    final shifted = DayClock(
      loc,
      PrayerSettings.defaults(
        method: CalcMethod.ummAlQura,
      ).copyWith(hijriOffsetDays: 1),
    );
    expect(ids(cards(d, c: shifted)), contains('ayyam_al_beed'));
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
    SeasonCard? fresh(CivilDate d, List<LogEvent> e) => freshStartCard(
      d,
      clock: clock,
      events: EffectiveEvents(e),
      habitIds: habits,
    );
    test('only lapsed users, only on Hijri day 1', () {
      final old = credit(const CivilDate(2027, 2, 1));
      expect(fresh(day1, [old])?.defId, 'fresh_start');
      expect(fresh(day1, [old, credit(const CivilDate(2027, 3, 5))]), isNull);
      expect(fresh(day1, []), isNull);
      expect(fresh(const CivilDate(2027, 3, 10), [old]), isNull);
    });
  });
}
