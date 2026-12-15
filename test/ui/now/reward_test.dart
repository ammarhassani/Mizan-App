import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/day_context_loader.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/design/clay/marks.dart';
import 'package:mizan/design/clay/slab.dart';
import 'package:mizan/design/tokens.dart';
import 'package:mizan/ui/now/now_screen.dart';
import 'package:mizan_engine/mizan_engine.dart';

import 'now_screen_test.dart' hide main;

/// 16:05: Asr prayed, the morning dose taken, the Doctor seen: Quran wird
/// (worship, on its path) is on the wall, the Gym (life) behind it.
List<LogEvent> afternoon([List<LogEvent>? base]) => [
  ...base ?? seed(),
  prayed(PrayerId.asr, at(14, 50)),
  took('metformin', 0, at(8, 10)),
  ev(at(16, 1), item('doctor'), EventKind.done, key: key(item('doctor'))),
];

/// The same, Quran done: the Gym is on the wall.
List<LogEvent> gymNext([List<LogEvent>? base]) => [
  ...afternoon(base),
  ev(at(16, 2), item('quran'), EventKind.done, key: key(item('quran'))),
];

/// [seed] with Quran last read on [last] December.
List<LogEvent> quranUntil(int last) => [
  for (final e in seed())
    if (e.ref != item('quran') || e.mizanDay.day <= last) e,
];

/// A user since [start] (by default 30 November, 14 days before 14
/// December); Isha prayed last night, so no welcome back stands before the
/// end card.
List<LogEvent> fortnight([CivilDate start = const CivilDate(2026, 11, 30)]) => [
  prayed(
    PrayerId.fajr,
    at(5, 10, y: start.year, mo: start.month, d: start.day),
    on: start,
  ),
  prayed(PrayerId.isha, at(19, 0, d: 13), on: const CivilDate(2026, 12, 13)),
];

Finder inMoment(Finder f) =>
    find.descendant(of: find.byKey(momentKey), matching: f);

Finder tick() =>
    find.byWidgetPredicate((w) => w is Mark && w.glyph == Glyph.tick);

String fact(String id, Map<String, String> args, {String lang = 'en'}) {
  var s = content.copy.facts[id]![lang]!;
  args.forEach((k, v) => s = s.replaceAll('{$k}', v));
  return s;
}

Future<void> setting(
  WidgetTester tester,
  Future<void> Function(SettingsRepository) write,
) async {
  await tester.runAsync(() => write(SettingsRepository(db)));
  await settle(tester);
}

/// Taps [f] and lets the write land, the moment just begun.
Future<void> act(WidgetTester tester, Finder f) async {
  await tester.tap(f);
  await land(tester);
}

void main() {
  setUpAll(loadContentAndFonts);

  group('the reward moment', () {
    testNow('a worship habit: "Alhamdulillah" and one fact, gone by '
        'rewardMs (900)', (tester) async {
      expect(MizanTokens.defaults().rewardMs, 900);
      await pump(tester, at(16, 5), events: afternoon(), bundle: noSeasons);
      await act(tester, find.widgetWithText(Slab, 'Done'));
      expect(inMoment(find.text('Alhamdulillah')), findsOneWidget);
      final words = tester
          .widgetList<Text>(inMoment(find.byType(Text)))
          .map((t) => t.data)
          .toList();
      // Quran wird reaches step 3 of 4 on One juz today.
      expect(words, [
        'Alhamdulillah',
        fact('stepReached', {'step': '3', 'of': '4'}),
      ]);
      await tester.pump(const Duration(milliseconds: 450));
      expect(inMoment(find.text('Alhamdulillah')), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 450));
      expect(find.byKey(momentKey), findsNothing);
      expect(find.text('Alhamdulillah'), findsNothing);

      // The fact stays as one quiet line above the next card (REVIEW 8),
      // until the next action.
      await settle(tester);
      expect(find.text('Gym'), findsOneWidget);
      expect(textOf(tester, factKey), words[1]);
      expect(
        tester.getRect(find.byKey(factKey)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byKey(cardKey)).top),
      );
      await tap(tester, find.text('Snooze'));
      expect(find.byKey(factKey), findsNothing);
    });

    testNow('a language switch takes the fact line away, never left in '
        'the old language (M11)', (tester) async {
      await pump(tester, at(16, 5), events: gymNext(), bundle: noSeasons);
      await act(tester, find.widgetWithText(Slab, 'Done'));
      await settle(tester);
      expect(find.byKey(factKey), findsOneWidget);
      await setting(tester, (s) => s.saveLanguageCode('ar'));
      expect(find.text('Gym'), findsNothing); // the wall moved on in Arabic
      expect(find.byKey(factKey), findsNothing);
    });

    testNow('a life habit: one fact from the fact copy, no Alhamdulillah', (
      tester,
    ) async {
      await pump(tester, at(16, 5), events: gymNext(), bundle: noSeasons);
      expect(find.text('Gym'), findsOneWidget);
      await act(tester, find.widgetWithText(Slab, 'Done'));
      expect(
        inMoment(find.text(fact('countSinceMonth', {'n': '1'}))),
        findsOneWidget,
      );
      expect(find.text('Alhamdulillah'), findsNothing);
      await settle(tester);
      expect(textOf(tester, factKey), fact('countSinceMonth', {'n': '1'}));

      await pump(
        tester,
        at(16, 5),
        events: gymNext(),
        bundle: noSeasons,
        lang: 'ar',
        arabicDigits: true,
      );
      await act(tester, find.widgetWithText(Slab, 'تم'));
      expect(
        inMoment(find.text(fact('countSinceMonth', {'n': '١'}, lang: 'ar'))),
        findsOneWidget,
      );
    });

    testNow('a life habit with no fact: a tick only', (tester) async {
      final noFacts = ContentBundle(
        seasons: const SeasonPack([]),
        paths: content.paths,
        presets: content.presets,
      );
      await pump(tester, at(16, 5), events: gymNext(), bundle: noFacts);
      await act(tester, find.widgetWithText(Slab, 'Done'));
      expect(inMoment(tick()), findsOneWidget);
      expect(inMoment(find.byType(Text)), findsNothing);
      expect(find.bySemanticsLabel('Logged'), findsOneWidget);
      await settle(tester);
      expect(find.byKey(factKey), findsNothing);
    });

    for (final (name, now, events, label) in [
      ('a critical dose', at(8, 5), seed, 'Taken'),
      (
        'a task',
        at(16, 5),
        () => [
          ...seed(),
          prayed(PrayerId.asr, at(14, 50)),
          took('metformin', 0, at(8, 10)),
        ],
        'Done',
      ),
      (
        'a timed intake',
        at(17, 10),
        () => [
          ...seed(),
          prayed(PrayerId.maghrib, at(17, 8)),
          took('metformin', 0, at(8, 10)),
          ev(
            at(16, 31),
            item('doctor'),
            EventKind.done,
            key: key(item('doctor')),
          ),
          ev(at(16, 40), item('gym'), EventKind.done, key: key(item('gym'))),
        ],
        'Done',
      ),
    ]) {
      testNow('$name: a tick only', (tester) async {
        await pump(tester, now, events: events(), bundle: noSeasons);
        await act(tester, find.widgetWithText(Slab, label));
        expect(inMoment(tick()), findsOneWidget);
        expect(inMoment(find.byType(Text)), findsNothing);
        await settle(tester);
        expect(find.byKey(factKey), findsNothing);
      });
    }

    testNow('a timed card\'s "Log part" that reaches the target is a '
        'completion, as on the list (R15)', (tester) async {
      final reading =
          makeItem('reading', 'Reading', ItemKind.habit, const [
            AfterEventTiming(PrayerStartAnchor(PrayerId.isha)),
          ]).copyWith(
            amountType: AmountType.measure,
            unit: 'pages',
            target: 10,
            quickAdds: const [1, 4],
          );
      final shake =
          makeItem('shake', 'Shake', ItemKind.intake, const [
            FixedTiming(ClockRef(18, 0)),
          ]).copyWith(
            amountType: AmountType.measure,
            unit: 'ml',
            target: 500,
            quickAdds: const [250],
          );
      LogEvent part(String id, double amount) => ev(
        at(18, 41),
        item(id),
        EventKind.partial,
        key: key(item(id)),
        amount: amount,
      );
      for (final (name, i, logged, add, moment) in [
        ('a life habit, 6 + 1 of 10 pages', reading, 6.0, '+1 page', null),
        (
          'a life habit, 6 + 4 of 10 pages',
          reading,
          6.0,
          '+4 pages',
          fact('countSinceMonth', {'n': '1'}),
        ),
        ('an intake, 250 + 250 of 500 ml', shake, 250.0, '+250 ml', 'tick'),
      ]) {
        await pump(
          tester,
          at(18, 45),
          items: [i],
          events: [
            prayed(PrayerId.maghrib, at(17, 10)),
            prayed(PrayerId.isha, at(18, 40)),
            part(i.id, logged),
          ],
          bundle: noSeasons,
        );
        await tap(tester, find.text('Log part'));
        await act(tester, find.text(add));
        expect((await last(tester)).kind, EventKind.partial, reason: name);
        switch (moment) {
          case null:
            expect(find.byKey(momentKey), findsNothing, reason: name);
          case 'tick':
            expect(inMoment(tick()), findsOneWidget, reason: name);
          case final words:
            expect(inMoment(find.text(words)), findsOneWidget, reason: name);
        }
        await settle(tester);
        // At the target the card leaves the wall: a counted day stops
        // prompting, intake too (R18).
        expect(
          find.text(i.name),
          moment == null ? findsOneWidget : findsNothing,
          reason: name,
        );
      }
    });

    testNow('a prayer: a tick only, after its opening closes', (tester) async {
      await pump(
        tester,
        at(12, 0),
        events: [...seed(), took('metformin', 0, at(8, 1))],
      );
      await tester.tap(find.byKey(primaryKey));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1)); // the opening closes
      await land(tester);
      expect((await last(tester)).ref, prayer(PrayerId.dhuhr));
      expect(inMoment(tick()), findsOneWidget);
      expect(inMoment(find.byType(Text)), findsNothing);
    });

    testNow('informational season cards get a tick; a worship one '
        'Alhamdulillah (R14)', (tester) async {
      final first = at(12, 0, y: 2027, mo: 1, d: 9); // 1 Sha'ban 1448
      await pump(
        tester,
        first,
        items: const [],
        events: [
          prayed(
            PrayerId.dhuhr,
            at(11, 55, y: 2027, mo: 1, d: 9),
            on: clock.mizanDayOf(first),
          ),
        ],
      );
      expect(find.text('A new month begins'), findsOneWidget);
      await act(tester, find.widgetWithText(Slab, 'Done'));
      expect(inMoment(tick()), findsOneWidget);
      expect(find.text('Alhamdulillah'), findsNothing);
      await settle(tester);

      // Monday after Fajr: Fast Monday.
      await pump(
        tester,
        at(5, 30),
        events: [...seed(), prayed(PrayerId.fajr, at(5, 10))],
      );
      await act(tester, find.byKey(primaryKey));
      // The seed's 06:00 pick sorts after a 05:30 log: look for it.
      expect(
        (await logged(tester)).map((e) => e.ref),
        contains(const ItemRef.season('fast_monday')),
      );
      expect(inMoment(find.text('Alhamdulillah')), findsOneWidget);
    });

    group('welcome back: the warmest moment, no count of the gap', () {
      testNow('worship: "Welcome back. Alhamdulillah."', (tester) async {
        await pump(
          tester,
          at(16, 5),
          events: afternoon(quranUntil(11)),
          bundle: noSeasons,
        );
        expect(find.text('New day. Bismillah.'), findsNothing);
        await act(tester, find.widgetWithText(Slab, 'Done'));
        final head = inMoment(find.text('Welcome back. Alhamdulillah.'));
        expect(head, findsOneWidget);
        expect(inMoment(find.text('Alhamdulillah')), findsNothing);
        // A fact may carry its own count; the welcome never counts the gap.
        expect(
          tester.widget<Text>(head).data,
          isNot(contains(RegExp('[0-9٠-٩]'))),
        );
      });

      testNow('life: "Welcome back."', (tester) async {
        await pump(
          tester,
          at(16, 5),
          events: gymNext([
            ...seed(),
            // Wednesday; Thursday, a workday, it was due and not done.
            ev(
              at(17, 0, d: 9),
              item('gym'),
              EventKind.done,
              key: key(item('gym'), 0, const CivilDate(2026, 12, 9)),
            ),
          ]),
          bundle: noSeasons,
        );
        await act(tester, find.widgetWithText(Slab, 'Done'));
        expect(inMoment(find.text('Welcome back.')), findsOneWidget);
        expect(find.text('Alhamdulillah'), findsNothing);
      });

      testNow('a gap is a due day missed: a rest day of "3 a week" is none '
          '(R13)', (tester) async {
        List<Item> quranBy(RepeatRule r) => [
          for (final i in fixture())
            i.id == 'quran' ? i.copyWith(repeat: r) : i,
        ];
        List<LogEvent> readOn(List<int> days) => afternoon([
          for (final e in seed())
            if (e.ref != item('quran')) e,
          for (final d in days)
            ev(
              at(15, 0, d: d),
              item('quran'),
              EventKind.done,
              key: key(item('quran'), 0, CivilDate(2026, 12, d)),
            ),
        ]);
        const thrice = TimesPerRepeat(3, RepeatPeriod.week);
        for (final (name, repeat, days, back) in [
          (
            '3 a week, last week kept, resting since',
            thrice,
            [8, 9, 10],
            false,
          ),
          ('3 a week, last week left short', thrice, [10], true),
          (
            'daily, not read since Thursday',
            const DailyRepeat(),
            [8, 9, 10],
            true,
          ),
        ]) {
          await pump(
            tester,
            at(16, 5),
            items: quranBy(repeat),
            events: readOn(days),
            bundle: noSeasons,
          );
          await act(tester, find.widgetWithText(Slab, 'Done'));
          expect(
            inMoment(find.text('Welcome back. Alhamdulillah.')),
            back ? findsOneWidget : findsNothing,
            reason: name,
          );
          expect(
            inMoment(find.text('Alhamdulillah')),
            back ? findsNothing : findsOneWidget,
            reason: name,
          );
          await settle(tester);
        }
      });

      testNow('days covered by a state period are no gap: back from '
          'Excused, no welcome back (R17)', (tester) async {
        // A voluntary prayer, hidden while excused; done on Wednesday.
        final duha = makeItem(
          'duha',
          'Duha',
          ItemKind.habit,
          const [WindowTiming(ClockRef(9, 0), ClockRef(11, 30))],
          habitClass: HabitClass.worshipVoluntary,
        ).copyWith(tags: {kTagPrayer});
        LogEvent excused(EventKind k, int d) => ev(
          at(k == EventKind.stateStarted ? 5 : 18, 0, d: d),
          const ItemRef.none(),
          k,
          payload: {'type': 'excused'},
        );
        final base = [
          ev(
            at(9, 30, d: 9),
            item('duha'),
            EventKind.done,
            key: key(item('duha'), 0, const CivilDate(2026, 12, 9)),
          ),
          // Last night: no welcome back card before it.
          prayed(
            PrayerId.isha,
            at(19, 0, d: 13),
            on: const CivilDate(2026, 12, 13),
          ),
        ];
        for (final (name, periods, back) in [
          (
            'excused Thursday to Sunday',
            [
              excused(EventKind.stateStarted, 10),
              excused(EventKind.stateEnded, 13),
            ],
            false,
          ),
          (
            'excused Thursday to Saturday, Sunday missed',
            [
              excused(EventKind.stateStarted, 10),
              excused(EventKind.stateEnded, 12),
            ],
            true,
          ),
          ('no period, four days missed', <LogEvent>[], true),
        ]) {
          await pump(
            tester,
            at(9, 30),
            items: [duha],
            events: [...base, ...periods],
            bundle: noSeasons,
          );
          expect(find.text('Duha'), findsOneWidget, reason: name);
          await act(tester, find.widgetWithText(Slab, 'Done'));
          expect(
            inMoment(find.text('Welcome back. Alhamdulillah.')),
            back ? findsOneWidget : findsNothing,
            reason: name,
          );
          expect(
            inMoment(find.text('Alhamdulillah')),
            back ? findsNothing : findsOneWidget,
            reason: name,
          );
          await settle(tester);
        }
      });

      testNow('done yesterday is no gap', (tester) async {
        await pump(tester, at(16, 5), events: afternoon(), bundle: noSeasons);
        await act(tester, find.widgetWithText(Slab, 'Done'));
        expect(inMoment(find.textContaining('Welcome back')), findsNothing);
      });
    });
  });

  group('haptics', () {
    late List<String> felt;
    void listen(WidgetTester tester) {
      felt = [];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            felt.add(call.arguments as String);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
    }

    const done = 'HapticFeedbackType.mediumImpact',
        aside = 'HapticFeedbackType.selectionClick';

    testNow('each outcome type always fires the same haptic', (tester) async {
      listen(tester);
      await pump(tester, at(16, 5), events: afternoon(), bundle: noSeasons);
      await tap(tester, find.widgetWithText(Slab, 'Done')); // a habit
      await tap(tester, find.text('Snooze'));
      expect(felt, [done, aside]);

      for (final (label, kind) in [('Taken', done), ('Skipped', aside)]) {
        felt.clear();
        await pump(tester, at(8, 5));
        await tap(tester, find.widgetWithText(Slab, label));
        expect(felt, [kind], reason: label);
      }
    });

    testNow('none when haptics is off', (tester) async {
      listen(tester);
      await pump(tester, at(16, 5), events: afternoon(), bundle: noSeasons);
      await setting(tester, (s) => s.saveHaptics(false));
      await tap(tester, find.widgetWithText(Slab, 'Done'));
      await tap(tester, find.text('Snooze'));
      // Both at 16:05: the log's order between them is arbitrary.
      expect(
        (await logged(tester)).map((e) => e.kind),
        containsAll([EventKind.done, EventKind.snoozed]),
      );
      expect(felt, isEmpty);
    });
  });

  group('Calm mode', () {
    Future<void> calm(WidgetTester tester) => setting(
      tester,
      (s) => s.saveNotificationPrefs(
        NotificationPrefs.defaults().copyWith(calmMode: true),
      ),
    );

    testNow('no reward animation, no fact line', (tester) async {
      await pump(tester, at(16, 5), events: afternoon(), bundle: noSeasons);
      await calm(tester);
      await act(tester, find.widgetWithText(Slab, 'Done'));
      expect((await last(tester)).ref, item('quran'));
      expect(find.byKey(momentKey), findsNothing);
      await settle(tester);
      expect(find.text('Gym'), findsOneWidget);
      expect(find.byKey(factKey), findsNothing);
    });

    testNow('critical intake is unchanged', (tester) async {
      await pump(tester, at(8, 5));
      await calm(tester);
      expect(find.text('Metformin'), findsOneWidget);
      expect(
        find.descendant(of: find.byKey(cardKey), matching: accentSlabs()),
        findsOneWidget,
      );
      for (final a in ['Taken', 'Skipped', 'Not sure']) {
        expect(find.widgetWithText(Slab, a), findsOneWidget);
      }
    });
  });

  group('the wellbeing check', () {
    const question = 'Is Mizan helping you or pressuring you?';

    testNow('on the end card: two plain slabs; the answer is logged', (
      tester,
    ) async {
      for (final (label, answer) in [
        ('Helping me', 'helps'),
        ('Pressuring me', 'pressures'),
        ('Not now', 'later'), // gates it as an answer does (R16)
      ]) {
        await pump(
          tester,
          at(8, 5),
          items: const [],
          events: fortnight(),
          bundle: noSeasons,
        );
        expect(find.text('Done until Dhuhr, 11:48'), findsOneWidget);
        expect(find.text(question), findsOneWidget);
        expect(
          find.descendant(of: find.byKey(cardKey), matching: accentSlabs()),
          findsNothing,
        );
        await tap(tester, find.widgetWithText(Slab, label));
        final e = await last(tester);
        expect(e.kind, EventKind.wellbeingCheck);
        expect(e.payload, {'answer': answer});
        expect(find.text(question), findsNothing);
      }
    });

    testNow('never again within 28 days, answered or "Not now"', (
      tester,
    ) async {
      // Answered on 14 December; Isha prayed the night before each check,
      // so no welcome back stands before the end card.
      for (final (answer, d, shown) in [
        ('helps', 10, false),
        ('helps', 11, true),
        ('later', 10, false),
        ('later', 11, true),
      ]) {
        await pump(
          tester,
          at(8, 5, y: 2027, mo: 1, d: d), // 27, then 28 days on
          items: const [],
          events: [
            ev(
              at(9, 0),
              const ItemRef.none(),
              EventKind.wellbeingCheck,
              payload: {'answer': answer},
            ),
            prayed(
              PrayerId.isha,
              at(19, 0, y: 2027, mo: 1, d: d - 1),
              on: CivilDate(2027, 1, d - 1),
            ),
          ],
          bundle: noSeasons,
        );
        expect(find.textContaining('Done until Dhuhr'), findsOneWidget);
        expect(
          find.text(question),
          shown ? findsOneWidget : findsNothing,
          reason: '$answer, $d January',
        );
      }
    });

    testNow('not for a new user: the first event 14 days old (R16)', (
      tester,
    ) async {
      // Since 1 December: 13 days.
      await pump(
        tester,
        at(8, 5),
        items: const [],
        events: fortnight(const CivilDate(2026, 12, 1)),
        bundle: noSeasons,
      );
      expect(find.text('Done until Dhuhr, 11:48'), findsOneWidget);
      expect(find.text(question), findsNothing);
    });

    testNow('only if the setting is on', (tester) async {
      await pump(
        tester,
        at(8, 5),
        items: const [],
        events: fortnight(),
        bundle: noSeasons,
      );
      await setting(tester, (s) => s.saveWellbeingCheck(false));
      expect(find.text('Done until Dhuhr, 11:48'), findsOneWidget);
      expect(find.text(question), findsNothing);
    });

    testNow('only on the end card', (tester) async {
      await pump(
        tester,
        at(12, 0),
        items: const [],
        events: fortnight(),
        bundle: noSeasons,
      );
      expect(find.text('Dhuhr'), findsOneWidget);
      expect(find.text(question), findsNothing);
    });
  });

  testNow('copy scan: the moments and the question, in both languages', (
    tester,
  ) async {
    for (final lang in ['en', 'ar']) {
      for (final (now, items, events, done) in [
        (at(16, 5), null, afternoon(quranUntil(11)), true),
        (at(16, 5), null, gymNext(), true),
        (at(8, 5), const <Item>[], fortnight(), false), // the question
      ]) {
        await pump(
          tester,
          now,
          items: items,
          events: events,
          lang: lang,
          arabicDigits: true,
          bundle: noSeasons,
        );
        if (done) await act(tester, find.byKey(primaryKey));
        for (final t in tester.widgetList<Text>(find.byType(Text))) {
          final s = t.data ?? t.textSpan?.toPlainText() ?? '';
          expect(badCopy(s), isFalse, reason: s);
          expect(s, isNot(contains('·')));
        }
        await settle(tester);
      }
    }
  });
}
