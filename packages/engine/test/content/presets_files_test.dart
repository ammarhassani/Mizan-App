import 'dart:convert';
import 'dart:io';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';
import 'package:timezone/timezone.dart' as tz;

import 'year_check.dart';

const _root = '../../assets/content';

Map<String, Object?> _json(String f) =>
    (jsonDecode(File('$_root/$f').readAsStringSync()) as Map).cast();

PathDef _path(String id) => PathDef.fromJson(_json('paths/$id.json'));

void main() {
  initEngineTimeZones();
  final clock = DayClock(
    const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
    PrayerSettings.defaults(method: CalcMethod.ummAlQura),
  );
  final pack = PresetPack.fromJson(
    _json('presets/intake.json'),
    _json('presets/habits.json'),
    _json('presets/tasks.json'),
  );
  final start = civilOf(const HijriDate(1447, 12, 1));
  Item item(String id) => pack.toItem(id, id: id, startDate: start);
  HabitPreset habit(String id) => pack.habits.firstWhere((p) => p.id == id);
  ItemHistory history(Item i) => ItemHistory(i.id, [ItemRevision(start, i)]);

  /// The habit at floor [f] of its path, by the preset's per-floor map
  /// (R5, R9, R16).
  Item atFloor(String id, double f) =>
      pack.toItem(id, id: id, startDate: start, floor: f);
  const supplements = [
    'creatine',
    'vitamin_d',
    'omega_3',
    'magnesium',
    'protein_shake',
    'iron',
    'zinc',
    'vitamin_c',
    'vitamin_b12',
    'multivitamin',
    'collagen',
    'probiotic',
    'calcium',
    'folic_acid',
    'electrolytes',
  ];

  test('every preset builds a valid item (Review Focus 4)', () {
    expect(pack.validate(), isEmpty);
    for (final id in [
      for (final p in pack.intake) p.id,
      for (final p in pack.habits) p.id,
      for (final p in pack.tasks) p.id,
    ]) {
      final i = item(id);
      expect(i.validate(), isEmpty, reason: id);
      if (i.critical) expect(i.kind, ItemKind.intake, reason: id);
    }
    for (final p in pack.intake) {
      if (p.amountType == AmountType.measure) {
        expect(p.unit, isNotNull, reason: p.id);
      }
    }
  });

  test('water, supplements and medicines', () {
    final water = pack.intake.firstWhere((p) => p.id == 'water');
    expect(water.amountType, AmountType.measure);
    expect(water.unit, 'ml');
    expect(water.target, 3000);
    expect(water.quickAdds, [250, 500]);
    expect(water.critical, isFalse);
    expect({
      for (final p in pack.intake) p.id,
    }, containsAll([...supplements, 'medicine']));
    for (final id in supplements) {
      final p = pack.intake.firstWhere((p) => p.id == id);
      expect(p.critical, isFalse, reason: id);
      expect(p.unit, isNotNull, reason: id);
      // No dose advice: the user sets their own amount.
      expect(p.target, isNull, reason: id);
      expect(p.quickAdds, isEmpty, reason: id);
    }
    final medicines = pack.intake.where((p) => p.critical).toList();
    expect(medicines.map((p) => p.id), contains('medicine'));
    expect(pack.intake.firstWhere((p) => p.id == 'medicine').unit, 'pill');
    expect(
      {for (final p in medicines) p.unit},
      {'pill', 'ml', 'mg', 'drop', 'puff', 'injection'},
    );
    for (final p in medicines) {
      expect(p.target, isNull, reason: '${p.id}: no dose advice');
      expect(p.quickAdds, isEmpty, reason: '${p.id}: no dose advice');
      expect(item(p.id).showNameOnLockScreen, isFalse, reason: p.id);
    }
  });

  test('tasks: common errands and appointments', () {
    expect(pack.tasks.length, greaterThanOrEqualTo(12));
    expect(
      {for (final t in pack.tasks) t.id},
      containsAll([
        'doctor_appointment',
        'dentist_appointment',
        'bank_visit',
        'passport_renewal',
        'car_service',
        'groceries',
        'pay_bills',
      ]),
    );
    for (final t in pack.tasks) {
      // Timed tasks carry a length and a reminder; errands carry neither.
      expect(t.duration != null, t.timed, reason: t.id);
      expect(t.reminderLead != null, t.timed, reason: t.id);
    }
  });

  test('one habit preset per path, with the path\'s floors (R9)', () {
    final pathIds = {
      for (final f in Directory('$_root/paths').listSync())
        f.uri.pathSegments.last.replaceAll('.json', ''),
    };
    final byPath = {
      for (final p in pack.habits)
        if (p.pathId != null) p.pathId!: p,
    };
    expect(byPath.keys.toSet(), pathIds);
    expect(
      pack.habits.where((p) => p.pathId != null),
      hasLength(pathIds.length),
    );
    for (final MapEntry(key: id, value: p) in byPath.entries) {
      final path = _path(id);
      expect(p.floors, path.floors, reason: id);
      expect(p.habitClass, path.habitClass, reason: id);
      expect(p.tags, containsAll(path.tags), reason: id);
    }
  });

  test('frequency floors map to the repeat (R9, R11)', () {
    Item i(String id) => item(habit(id).id);
    for (final id in ['adhkar_morning', 'adhkar_evening']) {
      expect(i(id).repeat, const TimesPerRepeat(3, RepeatPeriod.week));
      expect(i(id).target, 1, reason: id);
    }
    expect(i('gym_visits').repeat, const TimesPerRepeat(1, RepeatPeriod.week));
    expect(
      i('sleep_bedtime').repeat,
      const TimesPerRepeat(3, RepeatPeriod.week),
    );
    expect(i('fast_mon_thu').repeat, const WeekdaysRepeat({DateTime.monday}));
    expect(i('ayyam_al_beed_path').repeat, const MonthlyHijriRepeat({13}));
    expect(
      naturalUnitOf(i('ayyam_al_beed_path').repeat),
      NaturalUnit.hijriMonth,
    );
    final walk = i('walking_steps');
    expect(walk.unit, 'steps');
    expect(walk.target, 6000);
    expect(walk.amountType, AmountType.measure);
    expect(walk.repeat, const TimesPerRepeat(3, RepeatPeriod.week));
    expect(walk.details['pathId'], 'walking_steps');
    // Per-day paths: the first floor is the day's amount.
    for (final id in ['quran_wird', 'rawatib', 'duha', 'reading_pages']) {
      expect(i(id).repeat, const DailyRepeat(), reason: id);
      expect(i(id).target, habit(id).floors.first, reason: id);
    }
  });

  test('on a frequency path the repeat holds the first floor (R9, R16)', () {
    int countOf(RepeatRule r) => switch (r) {
      TimesPerRepeat(:final count) => count,
      WeekdaysRepeat(:final weekdays) => weekdays.length,
      MonthlyHijriRepeat(:final days) => days.length,
      _ => throw StateError('$r has no count'),
    };
    final checked = <String>[];
    for (final p in pack.habits) {
      if (p.pathId == null) continue;
      final path = _path(p.pathId!);
      if (!path.rungs.every((r) => r.measure == RungMeasure.frequency)) {
        continue;
      }
      checked.add(p.id);
      expect(countOf(item(p.id).repeat), path.floors.first, reason: p.id);
      expect(item(p.id).repeat, atFloor(p.id, path.floors.first).repeat);
      for (final f in path.floors) {
        expect(countOf(atFloor(p.id, f).repeat), f, reason: '${p.id} $f');
      }
    }
    expect(checked.toSet(), {
      'adhkar_morning',
      'adhkar_evening',
      'fast_mon_thu',
      'ayyam_al_beed_path',
      'gym_visits',
      'walking_steps',
      'sleep_bedtime',
    });
  });

  group('every path finishes at its top floor within 120 days', () {
    // A Saturday, the default week start; the 120 days hold Ramadan 1448.
    const from = CivilDate(2027, 1, 2);
    final until = from.addDays(120);
    for (final p in pack.habits.where((p) => p.pathId != null)) {
      test(p.id, () {
        final def = _path(p.pathId!);
        final top = atFloor(p.id, def.floors.last);
        final h = ItemHistory(p.id, [ItemRevision(from, top)]);
        final rz = tz.getLocation('Asia/Riyadh');
        final evs = <LogEvent>[];
        for (var d = from; d.compareTo(until) < 0; d = d.addDays(1)) {
          if (isDueOn(
            h,
            d,
            clock: clock,
            events: EffectiveEvents(evs),
            all: {h.id: h},
            weekStart: clock.settings.weekStart,
          )) {
            evs.add(
              clock.stamp(
                id: 'e$d',
                at: tz.TZDateTime(rz, d.year, d.month, d.day, 21),
                ref: ItemRef.item(h.id),
                kind: EventKind.done,
                amount: top.target,
              ),
            );
          }
        }
        final out = pathProgress(
          def,
          PathEnrollment(
            itemId: h.id,
            pathId: def.id,
            contentVersion: def.version,
            floor: def.floors.last,
            startedOn: from,
          ),
          item: h,
          events: EffectiveEvents(evs),
          clock: clock,
          today: until.addDays(-1),
        );
        expect(out.complete, isTrue, reason: '$out after ${evs.length} logs');
      });
    }
  });

  group('a floor sets the cards; done, they stop (R5)', () {
    const day = CivilDate(2027, 3, 1);
    const fajr = PrayerId.fajr, dhuhr = PrayerId.dhuhr;
    const maghrib = PrayerId.maghrib, isha = PrayerId.isha;
    for (final (id, floors) in [
      (
        'tasbih_after_prayer',
        // Fajr first; then the evening prayers, most often at home; then all.
        {
          1: [fajr],
          3: [fajr, maghrib, isha],
          5: PrayerId.values,
        },
      ),
      (
        'rawatib',
        // The Fajr Sunnah; then the four before Dhuhr; then all twelve.
        {
          2: [fajr],
          6: [fajr, dhuhr],
          12: [fajr, dhuhr, maghrib, isha],
        },
      ),
    ]) {
      for (final MapEntry(key: f, value: prayers) in floors.entries) {
        test('$id at floor $f', () {
          final h = history(atFloor(id, f.toDouble()));
          final pd = clock.prayerDay(day);
          final events = <LogEvent>[];
          final ref = ItemRef.item(id);
          List<String> cards(tz.TZDateTime now) => [
            for (final c in buildNowQueue(
              now,
              DayContext(
                clock: clock,
                mizanDay: day,
                items: {id: h},
                events: EffectiveEvents(events),
                seasons: const SeasonPack([]),
              ),
            ).cards)
              if (c.ref == ref) c.occurrenceKey,
          ];
          bool counted() => creditedOn(h, day, EffectiveEvents(events), clock);

          expect(
            [
              for (final o in expandOccurrences(
                day,
                items: [h],
                clock: clock,
                events: EffectiveEvents(const []),
                weekStart: clock.settings.weekStart,
              ))
                o.start,
            ],
            [for (final p in prayers) pd.start[p]],
          );
          for (final (i, p) in prayers.indexed) {
            final now = pd.start[p]!.add(const Duration(minutes: 1));
            expect(cards(now), [occurrenceKey(ref, day, i)], reason: '$p');
            expect(counted(), isFalse, reason: 'before $p');
            events.add(
              clock.stamp(
                id: 'e$i',
                at: now,
                ref: ref,
                kind: EventKind.done,
                occurrenceKey: occurrenceKey(ref, day, i),
              ),
            );
          }
          expect(counted(), isTrue);
          for (final p in PrayerId.values) {
            expect(
              cards(pd.start[p]!.add(const Duration(minutes: 2))),
              isEmpty,
              reason: '$p',
            );
          }
        });
      }
    }
  });

  test('gym\'s top floor reaches 15 visits in a 28-day February', () {
    const feb = CivilDate(2027, 2, 1), mar = CivilDate(2027, 3, 1);
    final rz = tz.getLocation('Asia/Riyadh');
    final def = _path('gym_visits');
    (int, PathProgress) month(Item gym) {
      final h = history(gym);
      final evs = <LogEvent>[];
      for (var d = feb; d.compareTo(mar) < 0; d = d.addDays(1)) {
        if (isDueOn(
          h,
          d,
          clock: clock,
          events: EffectiveEvents(evs),
          all: {h.id: h},
          weekStart: DateTime.monday,
        )) {
          evs.add(
            clock.stamp(
              id: 'g$d',
              at: tz.TZDateTime(rz, d.year, d.month, d.day, 21),
              ref: ItemRef.item(h.id),
              kind: EventKind.done,
            ),
          );
        }
      }
      return (
        evs.length,
        pathProgress(
          def,
          PathEnrollment(
            itemId: h.id,
            pathId: def.id,
            contentVersion: def.version,
            floor: def.floors.last,
            startedOn: feb,
          ),
          item: h,
          events: EffectiveEvents(evs),
          clock: clock,
          today: mar.addDays(-1),
        ),
      );
    }

    final top = atFloor('gym_visits', 4);
    expect(top.repeat, const TimesPerRepeat(4, RepeatPeriod.week));
    final (visits, progress) = month(top);
    expect(visits, greaterThanOrEqualTo(15));
    expect(progress.complete, isTrue);
    final (three, _) = month(
      top.copyWith(repeat: const TimesPerRepeat(3, RepeatPeriod.week)),
    );
    expect(three, lessThan(15));
  });

  test('yes/no habits are ticks; the rest are measures', () {
    const ticks = {
      'fast_mon_thu',
      'ayyam_al_beed_path',
      'adhkar_morning',
      'adhkar_evening',
      'gym_visits',
      'sleep_bedtime',
      'suhoor',
      'iftar',
    };
    for (final p in pack.habits) {
      expect(
        item(p.id).amountType,
        ticks.contains(p.id) ? AmountType.tick : AmountType.measure,
        reason: p.id,
      );
    }
  });

  test('White Days at floor 3 complete "all three" through due days (R15)', () {
    final def = _path('ayyam_al_beed_path');
    final rz = tz.getLocation('Asia/Riyadh');
    // Rabi' al-Awwal 1449 holds no forbidden day.
    final from = civilOf(const HijriDate(1449, 3, 1));
    final to = civilOf(const HijriDate(1449, 4, 1));
    PathProgress run(Set<int> days, double floor) {
      final h = history(
        item('ayyam_al_beed_path').copyWith(repeat: MonthlyHijriRepeat(days)),
      );
      final events = EffectiveEvents([
        for (var d = from; d.compareTo(to) < 0; d = d.addDays(1))
          if (isDueOn(
            h,
            d,
            clock: clock,
            events: EffectiveEvents(const []),
            all: {h.id: h},
            weekStart: DateTime.saturday,
          ))
            clock.stamp(
              id: 'b$d',
              at: tz.TZDateTime(rz, d.year, d.month, d.day, 12),
              ref: ItemRef.item(h.id),
              kind: EventKind.done,
            ),
      ]);
      expect(events.events, hasLength(days.length));
      return pathProgress(
        def,
        PathEnrollment(
          itemId: h.id,
          pathId: def.id,
          contentVersion: def.version,
          floor: floor,
          startedOn: from,
        ),
        item: h,
        events: events,
        clock: clock,
        today: to.addDays(-1),
      );
    }

    expect(run({13, 14, 15}, 3).complete, isTrue);
    expect(run({13}, 1).completedRungs, 1);
    // The 13th of Dhul Hijjah is Tashriq: held back, the 14th is not.
    final at3 = history(
      item(
        'ayyam_al_beed_path',
      ).copyWith(repeat: const MonthlyHijriRepeat({13, 14, 15})),
    );
    bool due(int day) => isDueOn(
      at3,
      civilOf(HijriDate(1448, 12, day)),
      clock: clock,
      events: EffectiveEvents(const []),
      all: {at3.id: at3},
      weekStart: DateTime.saturday,
    );
    expect(due(13), isFalse);
    expect(due(14), isTrue);
  });

  test('no voluntary fast is due in Ramadan; suhoor and iftar are', () {
    final monThu = history(
      item('fast_mon_thu').copyWith(
        repeat: const WeekdaysRepeat({DateTime.monday, DateTime.thursday}),
      ),
    );
    final beed = history(
      item(
        'ayyam_al_beed_path',
      ).copyWith(repeat: const MonthlyHijriRepeat({13, 14, 15})),
    );
    final suhoor = history(item('suhoor'));
    final iftar = history(item('iftar'));
    bool due(ItemHistory h, CivilDate d) => isDueOn(
      h,
      d,
      clock: clock,
      events: EffectiveEvents(const []),
      all: {h.id: h},
      weekStart: DateTime.saturday,
    );
    for (final y in [1448, 1449]) {
      final eid = civilOf(HijriDate(y, 10, 1));
      for (
        var d = civilOf(HijriDate(y, 9, 1));
        d.compareTo(eid) < 0;
        d = d.addDays(1)
      ) {
        expect(due(monThu, d), isFalse, reason: 'Mon/Thu on $d');
        expect(due(beed, d), isFalse, reason: 'White Days on $d');
        expect(due(iftar, d), isTrue, reason: 'iftar on $d');
        // Suhoor serves the next day's fast (R19).
        expect(due(suhoor, d.addDays(-1)), isTrue, reason: 'suhoor for $d');
      }
      // After Ramadan the voluntary fasts come back.
      expect(due(beed, civilOf(HijriDate(y, 10, 13))), isTrue);
    }
  });

  test('a morning make-up credits a night wird only (Muslim 747)', () {
    expect(habit('qiyam').tags, contains(kTagNight));
    const missed = CivilDate(2027, 3, 1);
    final at = clock
        .prayerDay(missed.addDays(1))
        .start[PrayerId.fajr]!
        .add(const Duration(hours: 2));
    bool madeUp(String id) => creditedOn(
      history(item(id)),
      missed,
      EffectiveEvents([
        clock.stamp(
          id: 'm',
          at: at,
          ref: ItemRef.item(id),
          kind: EventKind.madeUp,
          payload: {'targetMizanDay': missed.toIso()},
        ),
      ]),
      clock,
    );
    expect(madeUp('qiyam'), isTrue);
    // Isha-anchored, but not a night wird.
    for (final id in ['sleep_bedtime', 'rawatib', 'sunnah_isha']) {
      expect(madeUp(id), isFalse, reason: id);
    }
  });

  test('tasbih stays while Excused; a Sunnah prayer hides (R10)', () {
    final excused = [
      StatePeriod(
        type: StateType.excused,
        startUtc: DateTime.utc(2027, 3, 1),
        endUtc: DateTime.utc(2027, 3, 8),
      ),
    ];
    Coverage cover(String id) => coverageForItem(
      item(id),
      const CivilDate(2027, 3, 3),
      excused,
      clock,
      quranInExcused: true,
    );
    expect(cover('tasbih_after_prayer'), Coverage.none);
    expect(cover('sunnah_fajr'), Coverage.hidden);
  });

  group('prayer anchors', () {
    const day = CivilDate(2027, 3, 1);
    List<Occurrence> occ(String id) => expandOccurrences(
      day,
      items: [history(atFloor(id, habit(id).floors.last))],
      clock: clock,
      events: EffectiveEvents(const []),
      weekStart: DateTime.saturday,
    );

    test('the Fajr Sunnah: tagged, and inside [Fajr, sunrise) (R4, R8)', () {
      expect(habit('sunnah_fajr').tags, {kTagPrayer, kTagFajrSunnah});
      final pd = clock.prayerDay(day);
      final o = occ('sunnah_fajr').single;
      expect(o.start, pd.start[PrayerId.fajr]);
      expect(o.end, pd.sunrise);
    });

    test('the four before Dhuhr start once Dhuhr has come in (R4)', () {
      final o = occ('sunnah_dhuhr_before').single;
      expect(o.start, clock.prayerDay(day).start[PrayerId.dhuhr]);
      final dhuhrTimings = atFloor('rawatib', 12).timings.where(
        (t) =>
            t is AfterEventTiming &&
            t.anchor == const PrayerStartAnchor(PrayerId.dhuhr),
      );
      expect(dhuhrTimings, hasLength(1));
    });

    test('Duha: half an hour after sunrise to half an hour before Dhuhr '
        '(R5)', () {
      final pd = clock.prayerDay(day);
      final o = occ('duha').single;
      expect(o.start, pd.sunrise.add(const Duration(minutes: 30)));
      expect(
        o.end,
        pd.start[PrayerId.dhuhr]!.subtract(const Duration(minutes: 30)),
      );
      expect(pd.dislikedTimes.any((w) => w.contains(o.start!)), isFalse);
    });

    test('tasbih follows each prayer and stays while Excused (R10)', () {
      expect(habit('tasbih_after_prayer').tags, isNot(contains(kTagPrayer)));
      final pd = clock.prayerDay(day);
      expect(
        [for (final o in occ('tasbih_after_prayer')) o.start],
        [for (final p in PrayerId.values) pd.start[p]],
      );
    });

    test('suhoor before Fajr and iftar at Maghrib, Ramadan fasts', () {
      expect(habit('suhoor').tags, {kTagFast, kTagRamadan});
      expect(habit('iftar').tags, {kTagFast, kTagRamadan});
      const fajr = PrayerStartAnchor(PrayerId.fajr);
      expect(item('suhoor').timings, [
        const WindowTiming(
          AnchorOffsetRef(fajr, Duration(minutes: -30)),
          AnchorOffsetRef(fajr, Duration.zero),
        ),
      ]);
      expect(item('iftar').timings, [
        const AfterEventTiming(PrayerStartAnchor(PrayerId.maghrib)),
      ]);
    });
  });

  test('nawafil and fasting habits pass the year check (Review Focus 1)', () {
    // Every floor: its repeat and its timings (R5, R15, R16).
    final worship = [
      for (final p in pack.habits)
        if (p.habitClass == HabitClass.worshipVoluntary ||
            p.tags.any(const {kTagPrayer, kTagFast}.contains))
          for (final f in p.floors)
            history(atFloor(p.id, f).copyWith(id: '${p.id}@$f')),
    ];
    expect(worship.length, greaterThanOrEqualTo(25));
    expect(yearCheck(worship), isEmpty);
    // Polar night and midnight sun: Duha and the disliked times there.
    expect(
      yearCheck(
        worship,
        at: tromso,
        settings: PrayerSettings.defaults(method: CalcMethod.muslimWorldLeague),
      ),
      isEmpty,
    );
  });

  group('fast_mon_thu', () {
    // Floor 2, both weekdays, so every Eid Monday and Thursday is tested.
    final monThu = history(atFloor('fast_mon_thu', 2));
    bool fasts(CivilDate d, {List<LogEvent> events = const []}) =>
        expandOccurrences(
          d,
          items: [monThu],
          clock: clock,
          events: EffectiveEvents(events),
          weekStart: DateTime.saturday,
        ).isNotEmpty;

    test('no fast on an Eid or Tashriq Monday or Thursday', () {
      final hits = <CivilDate>[];
      for (final y in [1448, 1449]) {
        for (final (m, days) in [
          (10, [1]),
          (12, [10, 11, 12, 13]),
        ]) {
          for (final dd in days) {
            final d = civilOf(HijriDate(y, m, dd));
            if (d.weekday == DateTime.monday ||
                d.weekday == DateTime.thursday) {
              hits.add(d);
              expect(fasts(d), isFalse, reason: '$d');
            }
          }
        }
      }
      expect(hits, isNotEmpty, reason: 'the years must test the guard');
    });

    test('none from 16 Sha\'ban without that fasting history (D5)', () {
      for (final y in [1448, 1449]) {
        final mid = civilOf(HijriDate(y, 8, 16));
        final ramadan = civilOf(HijriDate(y, 9, 1));
        for (var d = mid; d.compareTo(ramadan) < 0; d = d.addDays(1)) {
          expect(fasts(d), isFalse, reason: '$d');
        }
        // Two Mon/Thu fasts logged in the 28 days before: the habit stays.
        final rz = tz.getLocation('Asia/Riyadh');
        final kept = [
          for (var d = mid.addDays(-28); d.compareTo(mid) < 0; d = d.addDays(1))
            if (d.weekday == DateTime.monday || d.weekday == DateTime.thursday)
              clock.stamp(
                id: 'k$d',
                at: tz.TZDateTime(rz, d.year, d.month, d.day, 12),
                ref: const ItemRef.item('fast_mon_thu'),
                kind: EventKind.done,
              ),
        ];
        var next = mid;
        while (next.weekday != DateTime.monday &&
            next.weekday != DateTime.thursday) {
          next = next.addDays(1);
        }
        expect(fasts(next, events: kept), isTrue, reason: '$next');
      }
    });
  });

  test('every preset title is in Arabic and English', () {
    final arabic = RegExp('[\u0621-\u064A]');
    for (final f in ['intake', 'habits', 'tasks']) {
      for (final p
          in (_json('presets/$f.json')['presets'] as List).cast<Map>()) {
        final t = p['title'] as Map;
        expect(t['en'], isNotEmpty, reason: '${p['id']}');
        expect(
          arabic.hasMatch(t['ar'] as String),
          isTrue,
          reason: '${p['id']}',
        );
      }
    }
  });
}
