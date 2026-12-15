import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/l10n_ext.dart' show prayerWord;
import 'package:mizan/design/tokens.dart';
import 'package:mizan/l10n/app_localizations.dart';
import 'package:mizan/ui/day/plan.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../now/now_screen_test.dart' hide main;

final en = lookupAppLocalizations(const Locale('en'));
final ar = lookupAppLocalizations(const Locale('ar'));

Item habit(String id, Timing timing) =>
    makeItem(id, id, ItemKind.habit, [timing]);

/// Riyadh's Monday planned at [h]:[m]: the fixture with [more] items (an
/// item of the same id replaces the fixture's) and [events] after the seed.
DayPlan planned({
  AppLocalizations? l10n,
  bool arabicDigits = false,
  List<Item> more = const [],
  List<LogEvent> events = const [],
  int h = 12,
  int m = 0,
}) {
  final items = {
    for (final i in [...fixture(), ...more]) i.id: i,
  };
  return planDay(
    DayContext(
      clock: clock,
      mizanDay: day,
      items: {
        for (final i in items.values)
          i.id: ItemHistory(i.id, [ItemRevision(i.startDate, i)]),
      },
      events: EffectiveEvents([...seed(), ...events]),
      seasons: const SeasonPack([]),
    ),
    now: at(h, m),
    l10n: l10n ?? en,
    arabicDigits: arabicDigits,
  );
}

/// [id]'s line and the period it is in.
(DayPeriod, DayLine) find(DayPlan p, Object id) => [
  for (final period in p.periods)
    for (final l in period.lines)
      if (l.id == id) (period, l),
].single;

List<(Object, DayLine)> axioms(DayPlan p) => [
  for (final period in p.periods)
    for (final l in period.lines)
      if (l.kind == MizanKind.axiom) (period.id, l),
];

String hm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

PrayerDay pd() => clock.prayerDay(day);
LogEvent state(Map<String, Object?> payload) => ev(
  at(5, 30),
  const ItemRef.none(),
  EventKind.stateStarted,
  payload: payload,
);

void main() {
  test('periods: Fajr, sunrise, Dhuhr, Asr, Maghrib, and the night as one', () {
    final p = planned();
    expect(p.periods.map((x) => x.id), [
      PrayerId.fajr,
      'sunrise',
      PrayerId.dhuhr,
      PrayerId.asr,
      PrayerId.maghrib,
      PrayerId.isha,
    ]);
    expect(p.periods.last.at, pd().start[PrayerId.isha]);
    // Every line sits in its period, in time order.
    for (final (i, period) in p.periods.indexed) {
      final end = i + 1 < p.periods.length
          ? p.periods[i + 1].at
          : pd().nextFajr;
      for (final (j, l) in period.lines.indexed) {
        expect(l.at.isBefore(period.at), isFalse, reason: '${l.id}');
        expect(l.at.isBefore(end), isTrue, reason: '${l.id}');
        if (j > 0) expect(l.at.isBefore(period.lines[j - 1].at), isFalse);
      }
    }
  });

  test('each item falls in the period between the prayers around it', () {
    final p = planned();
    for (final (id, period) in [
      (key(item('metformin')), 'sunrise'),
      (key(item('vitamin_d')), 'sunrise'),
      (key(item('quran')), PrayerId.asr),
      (key(item('doctor')), PrayerId.asr),
      (key(item('gym')), PrayerId.asr),
      (key(item('qiyam')), PrayerId.isha),
      (key(item('metformin'), 1), PrayerId.isha),
    ]) {
      expect(find(p, id).$1.id, period, reason: id);
    }
    // A task at its own time, not its reminder an hour before.
    expect(find(p, key(item('doctor'))).$2.at, at(16, 30));
    // Anytime items are Today's list's, not the day's lines.
    for (final id in ['creatine', 'water', 'passport']) {
      expect(
        p.periods.expand((x) => x.lines).where((l) => l.id == key(item(id))),
        isEmpty,
      );
    }
    // Each item line carries its occurrence; an axiom piece has none.
    expect(find(p, key(item('quran'))).$2.occurrence?.ref, item('quran'));
    expect(axioms(p).first.$2.occurrence, isNull);
  });

  test('Work is parted by Dhuhr and Asr: three pieces, a prayer between', () {
    final work = axioms(planned());
    expect(work.map((w) => w.$1), ['sunrise', PrayerId.dhuhr, PrayerId.asr]);
    expect(work.map((w) => hm(w.$2.at)), ['07:00', '12:08', '15:07']);
    expect(work.map((w) => w.$2.until), [
      'until Dhuhr',
      'until Asr',
      'until 16:00',
    ]);
  });

  test('two overlapping commitments are each parted by the prayer: two '
      'pieces each, starting together', () {
    final p = planned(
      more: [
        makeItem('work', 'Work', ItemKind.axiom, const [
          WindowTiming(ClockRef(8, 0), ClockRef(14, 0)),
        ]),
        makeItem('course', 'Course', ItemKind.axiom, const [
          WindowTiming(ClockRef(8, 0), ClockRef(13, 0)),
        ]),
      ],
    );
    final pieces = axioms(p);
    expect(pieces.map((x) => (x.$1, x.$2.name, hm(x.$2.at))), [
      ('sunrise', 'Work', '08:00'),
      ('sunrise', 'Course', '08:00'),
      (PrayerId.dhuhr, 'Work', '12:08'),
      (PrayerId.dhuhr, 'Course', '12:08'),
    ]);
    expect(pieces.map((x) => x.$2.until), [
      'until Dhuhr',
      'until Dhuhr',
      'until 14:00',
      'until 13:00',
    ]);
  });

  test('a break set away from the prayer parts the day at the break', () {
    final work = axioms(
      planned(
        more: [
          makeItem('work', 'Work', ItemKind.axiom, const [
            WindowTiming(ClockRef(7, 0), ClockRef(16, 0)),
          ], repeat: const WeekdaysRepeat({1, 2, 3, 4})).copyWith(
            details: const {
              'breakAt': {'dhuhr': '12:30'},
            },
          ),
        ],
      ),
    );
    // 07:00 until 12:30 (not "until Dhuhr"), then 12:50 after the break.
    expect(work.map((w) => hm(w.$2.at)), ['07:00', '12:50', '15:07']);
    expect(work.first.$2.until, 'until 12:30');
    expect(work[1].$1, PrayerId.dhuhr);
  });

  test('the night is one period, and after midnight is still this day', () {
    final p = planned(
      more: [habit('tahajjud', const FixedTiming(ClockRef(2, 0)))],
    );
    final (period, line) = find(p, key(item('tahajjud')));
    expect(period.id, PrayerId.isha);
    expect(line.at, at(2, 0, d: 15));
    final still = find(p, 'stillDay');
    expect(still.$1, period);
    expect(still.$2.name, 'Night, still Monday');
    expect(
      find(planned(l10n: ar), 'stillDay').$2.name,
      'الليل، وما زال يوم الإثنين',
    );
    expect(
      period.lines.indexOf(line),
      greaterThan(period.lines.indexOf(still.$2)),
    );
  });

  test("the chosen ends are named in their periods, Asr's and Isha's", () {
    final p = planned();
    final asr = find(p, 'asrEnd'), isha = find(p, 'ishaEnd');
    expect(asr.$1.id, PrayerId.asr);
    expect(asr.$2.at, pd().asrChosenEnd);
    expect(asr.$2.name, "Asr's chosen time ends");
    expect(asr.$2.kind, isNull); // a quiet marker, not an item
    expect(isha.$1.id, PrayerId.isha);
    expect(isha.$2.at, pd().midnight);
    expect(
      find(planned(l10n: ar), 'ishaEnd').$2.name,
      'ينتهي وقت العشاء المختار',
    );
    expect(p.chosenEnds, [pd().asrChosenEnd, pd().midnight]);
  });

  test('spans say where they end, in either language and digits', () {
    final duha = habit(
      'duha',
      const WindowTiming(
        AnchorOffsetRef(SunriseAnchor(), Duration(minutes: 15)),
        AnchorOffsetRef(
          PrayerStartAnchor(PrayerId.dhuhr),
          Duration(minutes: -10),
        ),
      ),
    );
    final p = planned(more: [duha]);
    final a = planned(l10n: ar, arabicDigits: true, more: [duha]);
    expect(find(p, key(item('duha'))).$1.id, 'sunrise');
    expect(find(p, key(item('duha'))).$2.until, 'until 11:38');
    expect(find(a, key(item('duha'))).$2.until, 'حتى ١١:٣٨');
    expect(find(p, key(item('qiyam'))).$2.until, 'until Fajr');
    expect(find(a, key(item('qiyam'))).$2.until, 'حتى الفجر');
    expect(find(p, key(item('vitamin_d'))).$2.until, 'until 11:00');
    expect(find(p, key(item('metformin'))).$2.until, isNull); // a moment
  });

  test(
    "on the road prayers combine; staying, the windows are a resident's",
    () {
      // An item after Dhuhr runs to the end of Dhuhr's window: Asr's start at
      // home, Maghrib's when Dhuhr and Asr combine.
      final rawatib = habit(
        'rawatib',
        const AfterEventTiming(PrayerStartAnchor(PrayerId.dhuhr)),
      );
      LogEvent trip(String mode) =>
          state({'type': 'travelling', 'travelMode': mode});
      String? until(List<LogEvent> events) => find(
        planned(more: [rawatib], events: events),
        key(item('rawatib')),
      ).$2.until;
      expect(until(const []), 'until Asr');
      expect(until([trip('staying')]), 'until Asr');
      expect(until([trip('road')]), 'until Maghrib');
      // The Dhuhr period holds it either way; Asr still parts the day.
      final road = planned(more: [rawatib], events: [trip('road')]);
      expect(find(road, key(item('rawatib'))).$1.id, PrayerId.dhuhr);
      expect(road.periods.map((p) => p.id), contains(PrayerId.asr));
    },
  );

  test("anytime occurrences are recorded for Today's list", () {
    final p = planned();
    expect(
      p.anytime,
      containsAll([
        key(item('creatine')),
        key(item('water')),
        key(item('passport')),
      ]),
    );
    expect(p.anytime, isNot(contains(key(item('doctor')))));
  });

  test('done lines are marked done', () {
    final p = planned(
      events: [
        ev(
          at(9, 0),
          item('vitamin_d'),
          EventKind.done,
          key: key(item('vitamin_d')),
        ),
      ],
    );
    expect(find(p, key(item('vitamin_d'))).$2.done, isTrue);
    expect(find(p, key(item('doctor'))).$2.done, isFalse);
  });

  test('done by the engine\'s counted-day rule, as on Now: amounts that '
      'reach the target, and every timing of a credited habit', () {
    final pages = habit(
      'pages',
      const WindowTiming(ClockRef(9, 0), ClockRef(10, 0)),
    ).copyWith(amountType: AmountType.count, unit: 'pages', target: 4);
    final tasbih = makeItem('tasbih', 'Tasbih', ItemKind.habit, const [
      AfterEventTiming(PrayerStartAnchor(PrayerId.fajr)),
      AfterEventTiming(PrayerStartAnchor(PrayerId.dhuhr)),
    ]).copyWith(amountType: AmountType.count, unit: 'times', target: 33);
    final p = planned(
      more: [pages, tasbih],
      events: [
        for (final m in [10, 20])
          ev(
            at(9, m),
            item('pages'),
            EventKind.partial,
            key: key(item('pages')),
            amount: 2,
          ),
        ev(
          at(5, 30),
          item('tasbih'),
          EventKind.done,
          key: key(item('tasbih')),
          amount: 33,
        ),
      ],
    );
    expect(find(p, key(item('pages'))).$2.done, isTrue);
    expect(find(p, key(item('tasbih'))).$2.done, isTrue);
    expect(find(p, key(item('tasbih'), 1)).$2.done, isTrue);
  });

  test('a dose answered Skipped or Not sure is answered, not done', () {
    final p = planned(
      events: [
        ev(
          at(8, 30),
          item('metformin'),
          EventKind.doseSkipped,
          key: key(item('metformin')),
        ),
      ],
    );
    final line = find(p, key(item('metformin'))).$2;
    expect(line.done, isFalse);
    expect(line.answer, EventKind.doseSkipped);
    expect(find(p, key(item('metformin'), 1)).$2.answer, isNull);
  });

  test('every item line knows its item; a commitment piece its commitment', () {
    final p = planned();
    expect(find(p, key(item('quran'))).$2.itemId, 'quran');
    expect(axioms(p).first.$2.itemId, 'work');
    expect(find(p, 'asrEnd').$2.itemId, isNull);
  });

  test('a moved occurrence sits at its new time', () {
    final p = planned(
      events: [
        ev(
          at(12, 0),
          item('quran'),
          EventKind.moved,
          key: key(item('quran')),
          payload: const {'start': '16:10'},
        ),
      ],
    );
    expect(find(p, key(item('quran'))).$2.at, at(16, 10));
  });

  test('an excused day: prayers are neutral, no chosen ends; work stays', () {
    final plain = planned(),
        p = planned(
          events: [
            state({'type': 'excused'}),
          ],
        );
    for (final period in plain.periods) {
      expect(period.neutral, isFalse);
    }
    for (final period in p.periods.where((x) => x.prayer != null)) {
      expect(period.neutral, isTrue, reason: '${period.id}');
    }
    expect(p.chosenEnds, isEmpty);
    expect(
      p.periods.expand((x) => x.lines).where((l) => l.id == 'asrEnd'),
      isEmpty,
    );
    // Work's gaps are a workplace fact: three pieces still, ending at
    // times, not at prayers.
    expect(axioms(p).map((w) => w.$2.until), [
      'until 11:48',
      'until 14:47',
      'until 16:00',
    ]);
    // Nothing names a prayer, in either language.
    final names = [
      for (final l in [en, ar])
        for (final p in PrayerId.values) prayerWord(l, p),
    ];
    for (final l10n in [en, ar]) {
      final x = planned(
        l10n: l10n,
        events: [
          state({'type': 'excused'}),
        ],
      );
      for (final line in x.periods.expand((p) => p.lines)) {
        for (final n in names) {
          expect(
            '${line.name} ${line.until}',
            isNot(contains(n)),
            reason: '${line.id}',
          );
        }
      }
    }
  });

  test('shifted moves every time in a timing by the same amount', () {
    const by = Duration(minutes: 30);
    expect(
      shifted(const FixedTiming(ClockRef(23, 45), duration: by), by),
      const FixedTiming(ClockRef(0, 15), duration: by),
    );
    expect(
      shifted(
        const WindowTiming(
          ClockRef(8, 0),
          AnchorOffsetRef(PrayerStartAnchor(PrayerId.dhuhr), Duration.zero),
        ),
        -by,
      ),
      const WindowTiming(
        ClockRef(7, 30),
        AnchorOffsetRef(
          PrayerStartAnchor(PrayerId.dhuhr),
          Duration(minutes: -30),
        ),
      ),
    );
    expect(
      shifted(const AfterEventTiming(PrayerStartAnchor(PrayerId.asr)), by),
      const AfterEventTiming(PrayerStartAnchor(PrayerId.asr), offset: by),
    );
  });
}
