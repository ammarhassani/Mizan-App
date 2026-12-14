import 'dart:convert';
import 'dart:io';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

/// The shipped season pack on every Mizan day of Hijri years 1448–1449 in
/// Riyadh (Umm al-Qura), like `yearCheck` does for items (Review Focus 1).
void main() {
  late DayClock clock;
  late SeasonPack pack;
  late Map<String, SeasonCardDef> defs;
  late List<CivilDate> days;
  late Map<CivilDate, List<SeasonCard>> walk;

  List<SeasonCard> on(CivilDate d, EffectiveEvents e) =>
      seasonCardsFor(d, pack: pack, clock: clock, periods: const [], events: e);

  setUpAll(() {
    initEngineTimeZones();
    clock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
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
    defs = {for (final c in pack.cards) c.id: c};
    final end = civilOf(const HijriDate(1450, 1, 1));
    days = [
      for (
        var d = civilOf(const HijriDate(1448, 1, 1));
        d.compareTo(end) < 0;
        d = d.addDays(1)
      )
        d,
    ];
    final none = EffectiveEvents(const []);
    walk = {for (final d in days) d: on(d, none)};
  });

  CivilDate target(SeasonCard c) =>
      defs[c.defId]!.night ? c.mizanDay.addDays(1) : c.mizanDay;
  Iterable<SeasonCard> all() => walk.values.expand((l) => l);

  test('no fast card on a forbidden day', () {
    for (final c in all().where((c) => c.isFast)) {
      expect(fastForbidden(c.hijri), isFalse, reason: '${c.defId} ${c.hijri}');
    }
  });

  test('no lone-Friday fast', () {
    for (final c in all().where((c) => c.isFast)) {
      final weekly = defs[c.defId]!.trigger is WeekdayTrigger;
      expect(
        weekly && target(c).weekday == DateTime.friday,
        isFalse,
        reason: '${c.defId} ${c.mizanDay}',
      );
    }
  });

  test('at most one fast card per day', () {
    for (final MapEntry(key: d, value: l) in walk.entries) {
      for (final night in [false, true]) {
        expect(
          l.where((c) => c.isFast && defs[c.defId]!.night == night),
          hasLength(lessThanOrEqualTo(1)),
          reason: '$d night: $night',
        );
      }
    }
  });

  test('each card shows on exactly its days', () {
    bool friday(CivilDate d, HijriDate h) => d.weekday == DateTime.friday;
    final expected = <String, bool Function(CivilDate, HijriDate)>{
      'kahf_friday': friday,
      'jumuah': friday,
      'salawat_friday': friday,
      'monthly_recap': (d, h) => h.day == 1,
      // The night before each Ramadan day, so not the eve of Eid.
      'taraweeh': (d, h) => clock.hijriDaytime(d.addDays(1)).month == 9,
      'ramadan_khatma': (d, h) => h.month == 9,
      // From Maghrib on the eve: the takbir starts at sunset (fatwa 11941).
      'eid_fitr': (d, h) {
        final next = clock.hijriDaytime(d.addDays(1));
        return next.month == 10 && next.day == 1;
      },
      'eid_adha': (d, h) => h.month == 12 && h.day == 10,
    };
    for (final d in days) {
      final h = clock.hijriDaytime(d);
      final ids = {for (final c in walk[d]!) c.defId};
      expected.forEach((id, shows) {
        expect(ids.contains(id), shows(d, h), reason: '$id on $d ($h)');
      });
    }
    // Two Eids of each kind in two years.
    for (final id in ['eid_fitr', 'eid_adha']) {
      expect(all().where((c) => c.defId == id), hasLength(2), reason: id);
    }
  });

  test('Friday cards run from Fajr to Maghrib; taraweeh from Maghrib', () {
    for (final c in all()) {
      final pd = clock.prayerDay(c.mizanDay);
      final (from, until) = switch (c.defId) {
        'kahf_friday' ||
        'jumuah' ||
        'salawat_friday' => (PrayerId.fajr, PrayerId.maghrib),
        'taraweeh' => (PrayerId.maghrib, null),
        _ => (null, null),
      };
      if (from == null) continue;
      expect(c.visibleFrom, pd.start[from], reason: '${c.defId} ${c.mizanDay}');
      expect(
        c.visibleUntil,
        until == null ? pd.nextFajr : pd.start[until],
        reason: '${c.defId} ${c.mizanDay}',
      );
    }
  });

  test('Eid al-Fitr: the takbir the night before, one card on the morning', () {
    final eids = {'eid_fitr', 'eid_taper', 'eid_adha'};
    for (final y in [1448, 1449]) {
      final eid = civilOf(HijriDate(y, 10, 1));
      final eve = walk[eid.addDays(-1)]!.firstWhere(
        (c) => c.defId == 'eid_fitr',
      );
      final pd = clock.prayerDay(eid.addDays(-1));
      expect(eve.visibleFrom, pd.start[PrayerId.maghrib]);
      expect(eve.visibleUntil, pd.nextFajr);
      expect(
        [
          for (final c in walk[eid]!)
            if (eids.contains(c.defId)) c.defId,
        ],
        ['eid_taper'],
      );
    }
  });

  test('eid, jumuah, taraweeh and the khatma are never fasts', () {
    for (final id in [
      'eid_fitr',
      'eid_adha',
      'jumuah',
      'salawat_friday',
      'taraweeh',
      'ramadan_khatma',
      'monthly_recap',
    ]) {
      expect(defs[id]!.isFast, isFalse, reason: id);
    }
  });

  test('no prayer-tagged card opens in a disliked time', () {
    final prayerCards = all().where(
      (c) => defs[c.defId]!.tags.contains(kTagPrayer),
    );
    expect(prayerCards, isNotEmpty);
    for (final c in prayerCards) {
      final disliked = [
        ...clock.prayerDay(c.mizanDay).dislikedTimes,
        ...clock.prayerDay(c.mizanDay.addDays(1)).dislikedTimes,
      ];
      expect(
        disliked.any((w) => w.contains(c.visibleFrom)),
        isFalse,
        reason: '${c.defId} ${c.mizanDay}',
      );
    }
  });

  group('from 16 Sha\'ban (D5)', () {
    const weekly = {
      'fast_monday',
      'fast_thursday',
      'suhoor_monday',
      'suhoor_thursday',
    };
    bool afterMid(SeasonCard c) => c.hijri.month == 8 && c.hijri.day >= 16;

    test('no Monday/Thursday fast for a user without the history', () {
      final shown = all().where((c) => weekly.contains(c.defId));
      expect(shown.where((c) => c.hijri.month == 8), isNotEmpty);
      expect(shown.where(afterMid), isEmpty);
    });

    test('a user who already keeps them still sees them', () {
      final fasted = EffectiveEvents([
        for (final d in days)
          if (d.weekday == DateTime.monday || d.weekday == DateTime.thursday)
            clock.stamp(
              id: 'e ${d.toIso()}',
              at: tz.TZDateTime(clock.loc.zone, d.year, d.month, d.day, 10),
              ref: ItemRef.season(
                d.weekday == DateTime.monday ? 'fast_monday' : 'fast_thursday',
              ),
              kind: EventKind.done,
            ),
      ]);
      final lateDays = days.where((d) {
        final h = clock.hijriDaytime(d);
        return h.month == 8 && h.day >= 16;
      }).toList();
      expect(lateDays, isNotEmpty);
      for (final d in lateDays) {
        final ids = {for (final c in on(d, fasted)) c.defId};
        if (d.weekday == DateTime.monday) {
          expect(ids, contains('fast_monday'), reason: '$d');
        }
        if (d.weekday == DateTime.thursday) {
          expect(ids, contains('fast_thursday'), reason: '$d');
        }
      }
    });
  });

  test('fresh-start and scholars-differ copy exist in en and ar', () {
    final copy = CopyPack.fromJson({
      'seasons':
          (jsonDecode(
                    File(
                      '../../assets/content/copy/seasons.json',
                    ).readAsStringSync(),
                  )
                  as Map)
              .cast(),
    });
    for (final t in [copy.freshStart, copy.scholarsDiffer]) {
      expect(t['en'], isNotEmpty);
      expect(t['ar'], isNotEmpty);
    }
  });
}
