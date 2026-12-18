import 'package:flutter/widgets.dart' show Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/habit_stats.dart';
import 'package:mizan/design/clay/carved_squares.dart';
import 'package:mizan/design/tokens.dart';
import 'package:mizan/ui/menu_screen.dart';
import 'package:mizan/ui/now/now_screen.dart' show menuKey;
import 'package:mizan/ui/review/stats_screen.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../axioms/axiom_test.dart' show open, press, testAxiom;
import '../habits/habits_test.dart' show ar, en, statsOf, writeSettings;
import '../now/now_screen_test.dart' hide main;
import '../state/state_screen_test.dart' show words;
import 'muhasabah_test.dart' show excused, inSection, noScore;

final palette = MizanTokens.defaults().light;

Future<void> openStats(WidgetTester tester) =>
    open(tester, const StatsScreen());

List<bool> squares(WidgetTester tester, String id) => tester
    .widget<CarvedSquares>(inSection(habitKey(id), find.byType(CarvedSquares)))
    .cells;

tz.TZDateTime on(CivilDate d, int h, [int m = 0]) =>
    tz.TZDateTime(clock.loc.zone, d.year, d.month, d.day, h, m);

/// Duha, a Sunnah prayer (hidden while Excused), kept since October.
final duha = makeItem('duha', 'Duha', ItemKind.habit, anytimeDay).copyWith(
  startDate: const CivilDate(2026, 10, 1),
  habitClass: HabitClass.worshipVoluntary,
  tags: {kTagPrayer},
);

/// Done every day from 1 October to yesterday, but every fifth.
List<LogEvent> duhaDone() => [
  for (
    var d = const CivilDate(2026, 10, 1);
    d.compareTo(day) < 0;
    d = d.addDays(1)
  )
    if (d.day % 5 != 0)
      ev(on(d, 9), item('duha'), EventKind.done, key: key(item('duha'), 0, d)),
];

void main() {
  setUpAll(loadContentAndFonts);

  testAxiom('stats recompute only on change', (tester) async {
    await pump(
      tester,
      at(22, 0),
      items: [...fixture(), duha],
      events: [...seed(), ...duhaDone()],
    );
    await openStats(tester);
    final runs = habitStatsRuns;
    expect(runs, greaterThan(0));
    // Five minutes of ticks, no data change: nothing is recounted.
    for (var i = 0; i < 5; i++) {
      fake.advance(const Duration(minutes: 1));
      await settle(tester);
    }
    expect(habitStatsRuns, runs);
  });

  testAxiom('a habit: rolling consistency, 28 carved squares, the longest '
      'run, where it stands on its path', (tester) async {
    await pump(
      tester,
      at(22, 0),
      items: [...fixture(), duha],
      events: [...seed(), ...duhaDone()],
    );
    await openStats(tester);
    final s = statsOf(
      [...fixture(), duha],
      [...seed(), ...duhaDone()],
      'duha',
      day,
    ).c;
    expect(s.of, 28);
    expect(
      inSection(habitKey('duha'), find.text('${s.done} of the last 28 days')),
      findsOneWidget,
    );
    expect(squares(tester, 'duha'), hasLength(28));
    expect(squares(tester, 'duha').where((ok) => ok), hasLength(s.done));
    // Ink on the shade, nothing fainter (CLAUDE.md).
    final sq = tester.widget<CarvedSquares>(
      inSection(habitKey('duha'), find.byType(CarvedSquares)),
    );
    expect((sq.fill, sq.recess), (palette.ink, palette.wallShade));
    expect(
      inSection(
        habitKey('duha'),
        find.text('Longest run: ${s.longestRun} days'),
      ),
      findsOneWidget,
    );
    expect(
      inSection(habitKey('quran'), find.textContaining('step 3 of 4')),
      findsOneWidget,
    );
  });

  testAxiom('a run of none is not shown: no "Longest run: 0" (M1)', (
    tester,
  ) async {
    await pump(tester, at(22, 0));
    await openStats(tester);
    expect(
      inSection(habitKey('gym'), find.textContaining('Longest run')),
      findsNothing,
    );
    expect(
      inSection(habitKey('quran'), find.textContaining('Longest run')),
      findsOneWidget,
    );
  });

  testAxiom('Calm mode hides the runs', (tester) async {
    await pump(tester, at(22, 0));
    await openStats(tester);
    expect(find.textContaining('Longest run'), findsWidgets);
    await writeSettings(
      tester,
      (s) => s.saveNotificationPrefs(NotificationPrefs(calmMode: true)),
    );
    expect(find.textContaining('Longest run'), findsNothing);
    expect(find.textContaining('Current run'), findsNothing);
    expect(find.textContaining('of the last'), findsWidgets);
  });

  testAxiom('intake: amounts per day and consistency; a critical dose is a '
      'neutral log', (tester) async {
    await pump(
      tester,
      at(22, 0),
      events: [
        ...seed(),
        ev(at(9, 0, d: 13), item('water'), EventKind.amountAdded, amount: 3),
        ev(at(9, 0), item('water'), EventKind.amountAdded, amount: 1.5),
        ev(
          at(8, 1),
          item('metformin'),
          EventKind.doseSkipped,
          key: key(item('metformin')),
        ),
      ],
    );
    await openStats(tester);
    final water = intakeKey('water'), dose = intakeKey('metformin');
    expect(inSection(water, find.text('Monday: 1.5 L')), findsOneWidget);
    expect(inSection(water, find.text('Sunday: 3 L')), findsOneWidget);
    // Met on Sunday only; today is not judged before it is met.
    expect(
      inSection(water, find.text('1 of the last 13 days')),
      findsOneWidget,
    );
    expect(inSection(dose, find.text('Sunday 20:02: Taken')), findsOneWidget);
    expect(inSection(dose, find.text('Monday 08:01: Skipped')), findsOneWidget);
    expect(inSection(dose, find.textContaining('of the last')), findsNothing);
  });

  testAxiom('a weekly intake reads in weeks: "3 of the last 4 weeks"', (
    tester,
  ) async {
    final vit = makeItem(
      'vit',
      'Vitamin D3',
      ItemKind.intake,
      anytimeDay,
      repeat: const TimesPerRepeat(1, RepeatPeriod.week),
    ).copyWith(startDate: const CivilDate(2026, 11, 2));
    await pump(
      tester,
      at(22, 0),
      items: [...fixture(), vit],
      events: [
        ...seed(),
        // None the week of 30 November; this week not yet.
        for (final (mo, d) in [(11, 18), (11, 25), (12, 9)])
          ev(at(9, 0, mo: mo, d: d), item('vit'), EventKind.done),
      ],
    );
    await openStats(tester);
    expect(
      inSection(intakeKey('vit'), find.text('3 of the last 4 weeks')),
      findsOneWidget,
    );
  });

  testAxiom('commitments: hours this week and last, days changed; tasks done, '
      'appointments kept, rescheduled', (tester) async {
    final events = [
      ...seed(),
      ev(at(6, 0, d: 10), item('work'), EventKind.axiomOff),
      ev(at(16, 40), item('doctor'), EventKind.done, key: key(item('doctor'))),
      ev(
        at(9, 0),
        item('passport'),
        EventKind.done,
        key: key(item('passport')),
      ),
    ];
    await pump(tester, at(22, 0), events: events);
    await openStats(tester);
    final all = {
      for (final i in fixture())
        i.id: ItemHistory(i.id, [ItemRevision(i.startDate, i)]),
    };
    int hours(CivilDate from, CivilDate to) =>
        (axiomTime(
                  all['work']!,
                  from,
                  to,
                  clock: clock,
                  events: EffectiveEvents(events),
                ).inMinutes /
                60)
            .round();
    final week = day; // Monday: the week starts today
    final work = axiomKey('work');
    expect(
      inSection(work, find.text('This week: ${hours(week, day)} hours')),
      findsOneWidget,
    );
    expect(
      inSection(
        work,
        find.text(
          'Last week: ${hours(week.addDays(-7), week.addDays(-1))} hours',
        ),
      ),
      findsOneWidget,
    );
    expect(
      inSection(work, find.text('1 day changed in the last 4 weeks')),
      findsOneWidget,
    );
    expect(find.text('2 tasks done'), findsOneWidget);
    expect(find.text('1 appointment kept'), findsOneWidget);
    expect(find.text('0 rescheduled'), findsOneWidget);
  });

  testAxiom('season recaps: this Ramadan vs last Ramadan, and last month, '
      'in days kept only: never "of" a total, so Excused days cannot be '
      'counted back (R32)', (tester) async {
    final taraweeh = makeItem(
      'taraweeh',
      'Taraweeh',
      ItemKind.habit,
      anytimeDay,
    ).copyWith(startDate: const CivilDate(2025, 1, 1), tags: {kTagPrayer});
    CivilDate first(int y) => civilOf(HijriDate(y, 9, 1));
    final events = [
      ...seed(),
      for (final y in [1446, 1447])
        for (var i = 0; i < 29; i++)
          if (i % (y - 1440) != 0)
            ev(
              on(first(y).addDays(i), 21),
              item('taraweeh'),
              EventKind.done,
              key: key(item('taraweeh'), 0, first(y).addDays(i)),
            ),
      // Excused for five days of this Ramadan.
      excused(on(first(1447).addDays(10), 12)),
      excused(on(first(1447).addDays(14), 12), on(first(1447).addDays(14), 12)),
    ];
    final h = ItemHistory('taraweeh', [
      ItemRevision(taraweeh.startDate, taraweeh),
    ]);
    final units = consistencyUnits(
      h,
      day,
      events: EffectiveEvents(events),
      periods: statePeriodsFrom(EffectiveEvents(events)),
      clock: clock,
      all: {'taraweeh': h},
      weekStart: clock.settings.weekStart,
      quranInExcused: false,
    );
    final kept = {
      for (final y in [1446, 1447])
        y: hijriMonthRecap(units, y, 9, clock: clock),
    };
    expect(kept[1447]!.of, lessThan(29), reason: 'Excused days are left out');

    for (final (lang, l) in [('en', en), ('ar', ar)]) {
      await pump(
        tester,
        at(22, 0),
        items: [...fixture(), taraweeh],
        events: events,
        lang: lang,
      );
      await openStats(tester);
      final months = [for (var m = 1; m <= 12; m++) l.hijriMonth('m$m')];
      final recaps = [
        for (final w in words(tester))
          if (months.any(w.startsWith)) w,
      ];
      // This Ramadan, last Ramadan, and the Quran wird's last month.
      expect(recaps, hasLength(3), reason: '$recaps');
      for (final r in recaps) {
        expect(r, isNot(contains(lang == 'en' ? ' of ' : 'من')), reason: r);
      }
    }

    // English, in full.
    await pump(
      tester,
      at(22, 0),
      items: [...fixture(), taraweeh],
      events: events,
    );
    await openStats(tester);
    final k = habitKey('taraweeh');
    for (final y in [1446, 1447]) {
      expect(
        inSection(k, find.text('Ramadan $y: ${kept[y]!.done} days')),
        findsOneWidget,
      );
    }
    // Last month (Jumada al-Akhirah 1448): the Quran wird on 8 and 9
    // December. Taraweeh kept none, so it has no line for it.
    expect(
      inSection(habitKey('quran'), find.text('Jumada al-Akhirah 1448: 2 days')),
      findsOneWidget,
    );
    expect(inSection(k, find.textContaining('Jumada')), findsNothing);
    // The Quran wird began in December: no Ramadan of its own.
    expect(
      inSection(habitKey('quran'), find.textContaining('Ramadan')),
      findsNothing,
    );
  });

  testAxiom('wellbeing answers over time, never "Not now"', (tester) async {
    LogEvent answer(int mo, int d, String a) => ev(
      at(12, 0, mo: mo, d: d),
      const ItemRef.none(),
      EventKind.wellbeingCheck,
      payload: {'answer': a},
    );
    await pump(
      tester,
      at(22, 0),
      events: [
        ...seed(),
        answer(11, 2, 'helps'),
        answer(11, 30, 'later'),
        answer(12, 10, 'pressures'),
      ],
    );
    await openStats(tester);
    expect(
      inSection(
        wellbeingAnswersKey,
        find.text('Monday 2 November: Helping me'),
      ),
      findsOneWidget,
    );
    expect(
      inSection(
        wellbeingAnswersKey,
        find.text('Thursday 10 December: Pressuring me'),
      ),
      findsOneWidget,
    );
    expect(
      inSection(wellbeingAnswersKey, find.textContaining('Not now')),
      findsNothing,
    );
    expect(
      inSection(wellbeingAnswersKey, find.textContaining('30 November')),
      findsNothing,
    );
  });

  testAxiom('wellbeing: the last 12 answers; the year shown when it is not '
      'this one', (tester) async {
    LogEvent answer(int y, int mo, int d) => ev(
      at(12, 0, y: y, mo: mo, d: d),
      const ItemRef.none(),
      EventKind.wellbeingCheck,
      payload: {'answer': 'helps'},
    );
    await pump(
      tester,
      at(22, 0),
      events: [
        ...seed(),
        answer(2025, 11, 2),
        answer(2025, 11, 9),
        answer(2025, 12, 7),
        for (var mo = 1; mo <= 11; mo++) answer(2026, mo, 2),
      ],
    );
    await openStats(tester);
    Finder lines(Finder f) => inSection(wellbeingAnswersKey, f);
    expect(lines(find.byType(Text)), findsNWidgets(12));
    expect(lines(find.textContaining('November 2025')), findsNothing);
    expect(lines(find.textContaining('7 December 2025:')), findsOneWidget);
    expect(lines(find.textContaining('2 January:')), findsOneWidget);
    expect(lines(find.textContaining('2026')), findsNothing);
  });

  testAxiom('no composite score, no percentage, no shame word', (tester) async {
    await pump(
      tester,
      at(22, 0),
      items: [...fixture(), duha],
      events: [...seed(), ...duhaDone()],
    );
    await openStats(tester);
    for (final w in words(tester)) {
      expect(noScore.hasMatch(w), isFalse, reason: w);
      expect(badCopy(w), isFalse, reason: w);
    }
  });

  testAxiom('Excused days: no gap marker, no label, the same "of the last '
      '28" wording', (tester) async {
    final events = [
      ...seed(),
      ...duhaDone(),
      excused(at(12, 0, mo: 11, d: 20)),
      excused(at(12, 0, mo: 11, d: 28), at(12, 0, mo: 11, d: 28)),
      excused(at(5, 0)),
    ];
    final s = statsOf([...fixture(), duha], events, 'duha', day).c;
    expect(s.of, 28);
    await pump(tester, at(22, 0), items: [...fixture(), duha], events: events);
    await openStats(tester);
    expect(
      inSection(habitKey('duha'), find.text('${s.done} of the last 28 days')),
      findsOneWidget,
    );
    // The squares are the 28 that count: no blank for an Excused day.
    expect(squares(tester, 'duha'), hasLength(28));
    expect(squares(tester, 'duha').where((ok) => ok), hasLength(s.done));
  });

  testAxiom('Menu, then Stats, opens it', (tester) async {
    await pump(tester, at(22, 0));
    await press(tester, find.byKey(menuKey));
    expect(find.byType(MenuScreen), findsOneWidget);
    await press(tester, find.text('Stats'));
    expect(find.byType(StatsScreen), findsOneWidget);
  });
}
