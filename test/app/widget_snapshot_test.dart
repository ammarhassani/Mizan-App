import 'dart:convert';

import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/l10n_ext.dart' show prayerWord;
import 'package:mizan/app/widget_snapshot.dart';
import 'package:mizan/design/tokens.dart';
import 'package:mizan/l10n/app_localizations.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../ui/now/now_screen_test.dart' show badCopy;

// The owner's Riyadh day, Umm al-Qura: Fajr 05:06, Dhuhr 11:48, Asr 14:47,
// Maghrib 17:06, Isha 18:36.
const day = CivilDate(2026, 12, 14);
const from = CivilDate(2026, 12, 1);

/// Every string in a snapshot's JSON.
Iterable<String> words(Object? j) => switch (j) {
  String s => [s],
  Map m => m.values.expand(words),
  List l => l.expand(words),
  _ => const [],
};

void main() {
  late DayClock clock;
  setUpAll(() {
    initEngineTimeZones();
    clock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
  });
  tz.TZDateTime at(int h, int m) =>
      tz.TZDateTime(clock.loc.zone, day.year, day.month, day.day, h, m);

  Item item(
    String id,
    ItemKind kind,
    Timing timing, {
    bool critical = false,
    bool named = false,
  }) => Item(
    id: id,
    kind: kind,
    name: 'Name $id',
    timings: [timing],
    repeat: const DailyRepeat(),
    startDate: from,
    critical: critical,
    showNameOnLockScreen: named,
    habitClass: kind == ItemKind.habit ? HabitClass.life : null,
  );
  const anytime = AnytimeTiming(AnytimePeriod.day);

  LogEvent excused() => clock.stamp(
    id: 'x',
    at: at(5, 30),
    ref: const ItemRef.none(),
    kind: EventKind.stateStarted,
    payload: const {'type': 'excused'},
  );

  /// The snapshot at [now], as the native widgets read it (through JSON).
  Map<String, Object?> snap(
    tz.TZDateTime now,
    List<Item> items, {
    List<LogEvent> events = const [],
    String lang = 'en',
    bool arabicDigits = false,
  }) {
    DayContext ctx(CivilDate d) => DayContext(
      clock: clock,
      mizanDay: d,
      items: {
        for (final i in items) i.id: ItemHistory(i.id, [ItemRevision(from, i)]),
      },
      events: EffectiveEvents(events),
      seasons: const SeasonPack([]),
    );
    final today = clock.mizanDayOf(now);
    final s = buildWidgetSnapshot(
      now: now,
      today: ctx(today),
      tomorrow: ctx(today.addDays(1)),
      l: lookupAppLocalizations(Locale(lang)),
      arabicDigits: arabicDigits,
      tokens: MizanTokens.defaults(),
    );
    return (jsonDecode(jsonEncode(s.toJson())) as Map).cast();
  }

  List<Map<String, Object?>> list(Map<String, Object?> s, String k) => [
    for (final e in s[k] as List) (e as Map).cast<String, Object?>(),
  ];
  int ms(tz.TZDateTime t) => t.millisecondsSinceEpoch;

  test('prayer wins the overlap', () {
    final s = snap(at(12, 0), [
      item('walk', ItemKind.habit, const FixedTiming(ClockRef(11, 55))),
      // Starts before Dhuhr and runs into it.
      item('early', ItemKind.habit, const FixedTiming(ClockRef(11, 30))),
    ]);
    final next = list(s, 'next');
    expect(next.length, lessThanOrEqualTo(8));
    final covering = next.where(
      (e) =>
          (e['from'] as int) <= ms(at(12, 0)) &&
          ms(at(12, 0)) < (e['until'] as int),
    );
    expect(covering.first['kind'], 'prayer');
    expect(covering.first['title'], 'Dhuhr');
    expect(covering.first['action'], isNull);
    expect([for (final e in covering) e['title']], contains('Name walk'));
    // Before Dhuhr opens, the habit that started first covers 11:40.
    final early = list(
      snap(at(11, 40), [
        item('early', ItemKind.habit, const FixedTiming(ClockRef(11, 30))),
      ]),
      'next',
    );
    expect(
      early.firstWhere((e) => (e['from'] as int) <= ms(at(11, 40)))['title'],
      'Name early',
    );
  });

  test('critical intake has no Done and no name', () {
    for (final named in [false, true]) {
      final s = snap(at(12, 0), [
        item(
          'met',
          ItemKind.intake,
          const FixedTiming(ClockRef(13, 0)),
          critical: true,
          named: named,
        ),
        // Measured, with quick-adds: still no add on a dose.
        item(
          'iron',
          ItemKind.intake,
          anytime,
          critical: true,
          named: named,
        ).copyWith(
          amountType: AmountType.measure,
          unit: 'L',
          target: 2,
          quickAdds: const [0.25],
        ),
      ]);
      final dose = list(s, 'next').firstWhere((e) => e['kind'] == 'intake');
      expect(dose['title'], named ? 'Name met' : 'Reminder');
      expect(dose['action'], isNull);
      final row = list(s, 'today').single;
      expect(row['title'], named ? 'Name iron' : 'Reminder');
      expect(row['action'], isNull);
      expect(row['add'], isNull);
    }
  });

  test('a dose stays unnamed behind an anchor', () {
    for (final named in [false, true]) {
      final s = snap(
        at(12, 0),
        [
          item(
            'met',
            ItemKind.intake,
            const FixedTiming(ClockRef(8, 0)),
            critical: true,
            named: named,
          ),
          item(
            'walk',
            ItemKind.habit,
            const AfterEventTiming(ItemDoneAnchor('met')),
          ),
        ],
        events: [
          clock.stamp(
            id: 'd',
            at: at(11, 0),
            ref: const ItemRef.item('met'),
            kind: EventKind.done,
            occurrenceKey: occurrenceKey(const ItemRef.item('met'), day, 0),
          ),
        ],
      );
      final walk = list(s, 'next').firstWhere((e) => e['title'] == 'Name walk');
      if (named) {
        expect(walk['when'], contains('Name met'));
      } else {
        expect(walk['when'], '11:00');
        expect(words(s).where((w) => w.contains('Name met')), isEmpty);
      }
    }
  });

  test('anytime items stay in today', () {
    final s = snap(at(12, 0), [
      item('quran', ItemKind.habit, anytime),
      item('walk', ItemKind.habit, const FixedTiming(ClockRef(13, 0))),
    ]);
    expect([for (final e in list(s, 'today')) e['title']], ['Name quran']);
    final titles = [for (final e in list(s, 'next')) e['title']];
    expect(titles, contains('Name walk'));
    expect(titles, isNot(contains('Name quran')));
  });

  test('today is capped', () {
    final s = snap(at(12, 0), [
      for (var i = 0; i < 7; i++) item('h$i', ItemKind.habit, anytime),
    ]);
    expect(list(s, 'today'), hasLength(5));
    expect(s['todayMore'], 2);
    expect((s['strings'] as Map)['more'], 'and 2 more');
  });

  test('actions use the widget URI scheme', () {
    final water = Item(
      id: 'water',
      kind: ItemKind.intake,
      name: 'Water',
      timings: const [anytime],
      repeat: const DailyRepeat(),
      startDate: from,
      amountType: AmountType.measure,
      unit: 'L',
      target: 2,
      quickAdds: const [0.25, 0.5],
    );
    final s = snap(at(12, 0), [
      water,
      item('quran', ItemKind.habit, anytime),
      item('walk', ItemKind.habit, const FixedTiming(ClockRef(13, 0))),
    ]);
    final rows = {for (final r in list(s, 'today')) r['title']: r};
    final done = Uri.parse(rows['Name quran']!['action'] as String);
    expect('${done.scheme}://${done.host}${done.path}', 'mizan://widget/done');
    expect(done.queryParameters, {
      'item': 'quran',
      'occ': occurrenceKey(const ItemRef.item('quran'), day, 0),
      'day': '2026-12-14',
    });
    expect(rows['Water']!['action'], isNull); // an amount, not a tick
    final add = (rows['Water']!['add'] as Map).cast<String, Object?>();
    expect(add['label'], '+250 ml');
    final uri = Uri.parse(add['uri'] as String);
    expect(uri.path, '/add');
    expect(uri.queryParameters, {
      'item': 'water',
      'amount': '0.25',
      'day': '2026-12-14',
    });
    final walk = list(s, 'next').firstWhere((e) => e['title'] == 'Name walk');
    expect(
      Uri.parse(walk['action'] as String).queryParameters['occ'],
      occurrenceKey(const ItemRef.item('walk'), day, 0),
    );
  });

  test('excused names no prayer', () {
    for (final lang in ['en', 'ar']) {
      final s = snap(
        at(12, 0),
        [
          item(
            'adhkar',
            ItemKind.habit,
            const AfterEventTiming(PrayerStartAnchor(PrayerId.asr)),
          ),
        ],
        events: [excused()],
        lang: lang,
      );
      expect(s['prayer'], isNull);
      final next = list(s, 'next');
      expect(next.where((e) => e['kind'] == 'prayer'), isEmpty);
      final when =
          next.firstWhere((e) => e['title'] == 'Name adhkar')['when'] as String;
      expect(when, isNotEmpty);
      // No lateness, loss or score word anywhere on the widget either.
      expect(words(s).where(badCopy), isEmpty);
      for (final code in ['en', 'ar']) {
        final l = lookupAppLocalizations(Locale(code));
        for (final p in PrayerId.values) {
          expect(when, isNot(contains(prayerWord(l, p))), reason: when);
        }
        expect(when, isNot(contains(l.jumuah)), reason: when);
      }
    }
  });

  test('arabic and digits', () {
    final items = [
      item('walk', ItemKind.habit, const FixedTiming(ClockRef(13, 0))),
      item(
        'adhkar',
        ItemKind.habit,
        const AfterEventTiming(PrayerStartAnchor(PrayerId.asr)),
      ),
    ];
    final en = snap(at(12, 0), items);
    expect(en['rtl'], isFalse);
    // The native countdown checks the device's digits against this (R10).
    expect(en['arabicDigits'], isFalse);
    expect((en['prayer'] as Map)['when'], '14:47');
    final ar = snap(at(12, 0), items, lang: 'ar', arabicDigits: true);
    expect(ar['rtl'], isTrue);
    expect(ar['arabicDigits'], isTrue);
    expect((ar['prayer'] as Map)['when'], '١٤:٤٧');
    final l = lookupAppLocalizations(const Locale('ar'));
    expect((ar['strings'] as Map)['done'], l.done);
    expect((ar['strings'] as Map)['next'], l.widgetNext);
    expect((ar['prayer'] as Map)['name'], l.prayerAsr);
    final next = list(ar, 'next');
    expect(next, isNotEmpty);
    for (final e in next) {
      expect(e['when'] as String, isNot(matches(RegExp('[0-9]'))));
    }
    expect(ar['hijri'] as String, isNot(matches(RegExp('[0-9]'))));
    expect(ar['hijri'] as String, isNotEmpty);
  });

  test('the next prayer is named as its card is: Jumu\'ah on a Friday', () {
    final l = lookupAppLocalizations(const Locale('en'));
    final friday = tz.TZDateTime(clock.loc.zone, 2026, 12, 18, 10, 0);
    final s = snap(friday, const []);
    final prayer = (s['prayer'] as Map).cast<String, Object?>();
    expect(prayer['name'], l.jumuah);
    final card = list(
      s,
      'next',
    ).firstWhere((e) => e['kind'] == 'prayer' && e['from'] == prayer['at']);
    expect(card['title'], l.jumuah);
    expect(prayer['when'], card['when']);
    // Any other day, Dhuhr.
    final monday = (snap(at(10, 0), const [])['prayer'] as Map);
    expect(monday['name'], l.prayerDhuhr);
  });

  test('palette comes from tokens', () {
    final s = snap(at(12, 0), const []);
    final t = MizanTokens.defaults();
    final p = (s['palette'] as Map).cast<String, Map>();
    expect(p['light']!['ink'], t.light.ink.toARGB32());
    expect(p['dark']!['ink'], t.dark.ink.toARGB32());
    expect(p['dark']!['wall'], t.dark.wall.toARGB32());
    expect(p['light']!['onAccent'], t.light.onAccent.toARGB32());
  });

  test('validUntil', () {
    final now = at(12, 0);
    final s = snap(now, [
      item('walk', ItemKind.habit, const FixedTiming(ClockRef(13, 0))),
    ]);
    expect(s['v'], 1);
    expect(s['builtAt'], ms(now));
    expect(
      s['validUntil'] as int,
      lessThanOrEqualTo(ms(now) + const Duration(hours: 24).inMilliseconds),
    );
    expect(s['validUntil'] as int, greaterThan(ms(now)));
    // Nothing past is ever "next".
    for (final e in list(s, 'next')) {
      expect(e['until'] as int, greaterThan(ms(now)));
    }
  });

  test(
    'today holds until its Mizan day ends, the Hijri date until Maghrib',
    () {
      tz.TZDateTime maghrib(CivilDate d) =>
          clock.prayerDay(d).start[PrayerId.maghrib]!;
      final noon = snap(at(12, 0), const []);
      expect(noon['todayUntil'], ms(clock.mizanDayWindow(day).end));
      expect(noon['hijriUntil'], ms(maghrib(day)));
      // After Maghrib (17:06) the date is the next one's, until the next.
      expect(
        snap(at(20, 0), const [])['hijriUntil'],
        ms(maghrib(day.addDays(1))),
      );
      // At 03:00 the Mizan day is still the 13th: it ends at this Fajr.
      final night = snap(at(3, 0), const []);
      expect(night['todayUntil'], ms(clock.mizanDayWindow(day).start));
      expect(night['hijriUntil'], ms(maghrib(day)));
    },
  );

  test("tomorrow's cards have no Done: before Fajr it could only be stale", () {
    final s = snap(at(22, 0), [
      item('walk', ItemKind.habit, const FixedTiming(ClockRef(8, 0))),
    ]);
    final tomorrow = tz.TZDateTime(clock.loc.zone, 2026, 12, 15, 8);
    final walk = list(s, 'next').singleWhere(
      (e) => e['title'] == 'Name walk' && e['from'] == ms(tomorrow),
    );
    expect(walk['action'], isNull);
    // Today's still has its Done.
    final morning = snap(at(7, 0), [
      item('walk', ItemKind.habit, const FixedTiming(ClockRef(8, 0))),
    ]);
    expect(
      list(
        morning,
        'next',
      ).firstWhere((e) => e['title'] == 'Name walk')['action'],
      isNotNull,
    );
  });
}
