import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/day_context_loader.dart';
import 'package:mizan/data/repos/enrollment_repository.dart';
import 'package:mizan/data/repos/item_repository.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/design/clay/slab.dart';
import 'package:mizan/l10n/app_localizations.dart';
import 'package:mizan/ui/editor/item_editor.dart';
import 'package:mizan/ui/editor/stop_link.dart';
import 'package:mizan/ui/habits/enroll_screen.dart';
import 'package:mizan/ui/habits/habit_library.dart';
import 'package:mizan/ui/habits/habit_screen.dart';
import 'package:mizan/ui/now/now_screen.dart' show menuKey;
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../axioms/axiom_test.dart' hide main;
import '../editor/item_editor_test.dart' show save, toSave, typeName;
import '../now/now_screen_test.dart' hide main;
import '../now/reward_test.dart' show act, fact, inMoment;

final en = lookupAppLocalizations(const Locale('en'));
final ar = lookupAppLocalizations(const Locale('ar'));

Finder slabWith(String text) =>
    find.ancestor(of: find.text(text), matching: find.byType(Slab));
bool sunk(WidgetTester tester, String text) =>
    tester.widget<Slab>(slabWith(text)).sunk ?? false;

Future<Map<String, ItemHistory>> stored(WidgetTester tester) async =>
    (await tester.runAsync(() => ItemRepository(db).loadAll()))!;
Future<Map<String, PathEnrollment>> enrolledNow(WidgetTester tester) async =>
    (await tester.runAsync(() => EnrollmentRepository(db).all()))!;
Future<void> writeSettings(
  WidgetTester tester,
  Future<void> Function(SettingsRepository) w,
) async {
  await tester.runAsync(() => w(SettingsRepository(db)));
  await settle(tester);
}

/// Done every day from [first] to the day before [until], at 16:00: after
/// Asr, before Maghrib, in Riyadh all winter.
List<LogEvent> daily(
  String id,
  CivilDate first,
  CivilDate until, {
  double? amount,
}) => [
  for (var d = first; d.compareTo(until) < 0; d = d.addDays(1))
    ev(
      tz.TZDateTime(clock.loc.zone, d.year, d.month, d.day, 16),
      item(id),
      EventKind.done,
      key: key(item(id), 0, d),
      amount: amount,
    ),
];

Item get quran => fixture().firstWhere((i) => i.id == 'quran');

/// The Quran wird kept since late October: every day for a month.
Item get steadyQuran =>
    quran.copyWith(startDate: const CivilDate(2026, 10, 25));
const steadySince = CivilDate(2026, 11, 14);
Map<String, PathEnrollment> steadyOnPath() => {
  'quran': const PathEnrollment(
    itemId: 'quran',
    pathId: 'quran_wird',
    contentVersion: 1,
    floor: 1,
    startedOn: CivilDate(2026, 11, 15),
  ),
};

/// Everything the habit screen reads, for [items] and [events] on [today].
({Consistency c, int onTime, ItemHistory h}) statsOf(
  List<Item> items,
  List<LogEvent> events,
  String id,
  CivilDate today,
) {
  final all = {
    for (final i in items)
      i.id: ItemHistory(i.id, [ItemRevision(i.startDate, i)]),
  };
  final e = EffectiveEvents(events);
  final args = (
    events: e,
    periods: statePeriodsFrom(e),
    clock: clock,
    all: all,
    weekStart: clock.settings.weekStart,
    quranInExcused: clock.settings.quranInExcused,
  );
  return (
    c: consistencyFor(
      all[id]!,
      today,
      events: args.events,
      periods: args.periods,
      clock: args.clock,
      all: args.all,
      weekStart: args.weekStart,
      quranInExcused: args.quranInExcused,
    ),
    onTime: onTimeUnits(
      all[id]!,
      today,
      events: args.events,
      periods: args.periods,
      clock: args.clock,
      all: args.all,
      weekStart: args.weekStart,
      quranInExcused: args.quranInExcused,
    ),
    h: all[id]!,
  );
}

/// A daily yes/no life habit after Asr, on the path generated for it
/// (rungs of 8, 12, … days a month).
Item stretch() => makeItem('stretch', 'Stretch', ItemKind.habit, const [
  AfterEventTiming(PrayerStartAnchor(PrayerId.asr)),
]);
Map<String, PathEnrollment> stretchOnPath({
  CivilDate startedOn = const CivilDate(2026, 12, 1),
}) => {
  'stretch': PathEnrollment(
    itemId: 'stretch',
    pathId: kCustomPath,
    contentVersion: 1,
    floor: 1,
    startedOn: startedOn,
  ),
};

void main() {
  setUpAll(loadContentAndFonts);

  testWidgets('the if-then plan words its anchor as the shared helper does: '
      '"After sunrise", not "After Sunrise"', (tester) async {
    late String plan;
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('en'),
        delegates: AppLocalizations.localizationsDelegates,
        child: Builder(
          builder: (context) {
            plan = planWords(
              context,
              content.paths['duha']!,
              makeItem('duha', 'Duha', ItemKind.habit, const [
                AfterEventTiming(SunriseAnchor()),
              ]),
              2,
              const {},
            );
            return const SizedBox();
          },
        ),
      ),
    );
    expect(plan, startsWith('After sunrise, '));
  });

  group('pure', () {
    test('a floor change keeps the preset and applies its repeat', () {
      final gym = content.presets
          .toItem('gym_visits', id: 'g', startDate: day)
          .copyWith(
            name: 'My gym',
            details: {'pathId': 'gym_visits', 'presetId': 'gym_visits'},
          );
      final up = atFloor(gym, 2, content.presets)!;
      expect(up.repeat, const TimesPerRepeat(2, RepeatPeriod.week));
      expect(up.name, 'My gym');
      expect(up.details['presetId'], 'gym_visits');
      expect(up.details['pathId'], 'gym_visits');
    });

    test('a habit on a path without its preset id finds it by path', () {
      final up = atFloor(quran, 2, content.presets, pathId: 'quran_wird')!;
      expect(up.target, 2);
      expect(up.details['presetId'], 'quran_wird');
      expect(up.timings, quran.timings);
    });

    test('a custom habit: its count a week, or its amount; a bare tick has '
        'no floor to change', () {
      final weekly = makeItem(
        'w',
        'Run',
        ItemKind.habit,
        anytimeDay,
        repeat: const TimesPerRepeat(3, RepeatPeriod.week),
      );
      expect(
        atFloor(weekly, 6, content.presets)!.repeat,
        const TimesPerRepeat(6, RepeatPeriod.week),
      );
      expect(atFloor(weekly, 8, content.presets), isNull);
      final pages = makeItem(
        'p',
        'Read',
        ItemKind.habit,
        anytimeDay,
      ).copyWith(amountType: AmountType.measure, unit: 'pages', target: 5);
      expect(atFloor(pages, 10, content.presets)!.target, 10);
      expect(
        atFloor(
          makeItem('t', 'Tick', ItemKind.habit, anytimeDay),
          2,
          content.presets,
        ),
        isNull,
      );
    });

    test('a custom path comes back from its enrollment', () {
      final weekly = makeItem(
        'w',
        'Run',
        ItemKind.habit,
        anytimeDay,
        repeat: const TimesPerRepeat(3, RepeatPeriod.week),
      );
      const e = PathEnrollment(
        itemId: 'w',
        pathId: kCustomPath,
        contentVersion: 1,
        floor: 3,
        startedOn: day,
      );
      final p = pathOf(content, e, weekly)!;
      expect(p.floors, [3, 6]);
      expect([for (final r in p.rungs) r.target], [4, 8, 12, 15]);
      expect(customFloor(weekly), 3);
    });
  });

  group('library', () {
    for (final lang in ['en', 'ar']) {
      testAxiom('every path in $lang, Worship then Life, and your own habit', (
        tester,
      ) async {
        final l = lang == 'en' ? en : ar;
        await pump(
          tester,
          at(8, 5),
          items: const [],
          enrollments: const {},
          lang: lang,
        );
        await open(tester, const HabitLibrary());
        double y(Finder f) => tester.getTopLeft(f).dy;
        final worship = find.text(l.classWorship),
            life = find.text(l.classLife);
        expect(worship, findsOneWidget);
        expect(life, findsOneWidget);
        for (final p in content.paths.values) {
          final f = find.text(p.title[lang]!);
          expect(f, findsOneWidget, reason: p.id);
          final isWorship = p.habitClass == HabitClass.worshipVoluntary;
          expect(y(f) > y(worship), isTrue, reason: p.id);
          expect(y(f) < y(life), isWorship, reason: p.id);
        }
        expect(find.text(l.ownHabit), findsOneWidget);
        for (final w in tester.widgetList<Text>(find.byType(Text))) {
          expect(badCopy(w.data ?? ''), isFalse, reason: w.data);
        }
      });
    }

    testAxiom('the menu leads to the library; a habit leads to its screen', (
      tester,
    ) async {
      await pump(tester, at(8, 5));
      await press(tester, find.byKey(menuKey));
      await press(tester, find.text('Habits'));
      expect(find.byType(HabitLibrary), findsOneWidget);
      await press(tester, find.byKey(habitRowKey('quran')));
      expect(find.byType(HabitScreen), findsOneWidget);
    });

    testAxiom('your own habit: the editor, then a path made for it', (
      tester,
    ) async {
      await pump(tester, at(8, 5), items: const [], enrollments: const {});
      await open(tester, const HabitLibrary());
      await press(tester, find.text('Your own habit'));
      expect(find.byType(ItemEditor), findsOneWidget);
      expect(
        tester.widget<ItemEditor>(find.byType(ItemEditor)).kind,
        ItemKind.habit,
      );
      await typeName(tester, 'Stretch');
      await toSave(tester);
      await save(tester);
      await settle(tester);
      final h = (await stored(tester)).values.single;
      final e = (await enrolledNow(tester))[h.id]!;
      expect(e.pathId, kCustomPath);
      expect(e.contentVersion, 1);
      expect(e.floor, 1);
      expect(e.startedOn, day);
      await open(tester, HabitScreen(h.id));
      // A daily habit's custom path: its first rung, from the copy.
      expect(find.text('8 days a month, step 1 of 4'), findsOneWidget);
    });
  });

  group('enrolling', () {
    testAxiom('the smallest floor first; the if-then sentence; Save makes '
        'the habit and its enrollment', (tester) async {
      await pump(tester, at(8, 5), items: const [], enrollments: const {});
      final def = content.paths['quran_wird']!;
      await open(tester, EnrollScreen(def));
      expect(sunk(tester, '1 page'), isTrue);
      expect(sunk(tester, '2 pages'), isFalse);
      expect(sunk(tester, '10 pages'), isFalse);
      await press(tester, find.text('After Fajr'));
      expect(find.text('After Fajr, I will read 1 page'), findsOneWidget);
      for (final w in tester.widgetList<Text>(find.byType(Text))) {
        expect(badCopy(w.data ?? ''), isFalse, reason: w.data);
      }
      await press(tester, find.text('2 pages'));
      expect(sunk(tester, '2 pages'), isTrue);
      expect(find.text('After Fajr, I will read 2 pages'), findsOneWidget);
      await press(tester, find.byKey(enrollSaveKey));
      expect(find.byType(EnrollScreen), findsNothing);
      final h = (await stored(tester)).values.single;
      final i = h.latest;
      expect(i.kind, ItemKind.habit);
      expect(i.name, 'Quran wird');
      expect(i.target, 2);
      expect(i.timings, const [
        AfterEventTiming(PrayerStartAnchor(PrayerId.fajr)),
      ]);
      expect(i.details['presetId'], 'quran_wird');
      final e = (await enrolledNow(tester))[h.id]!;
      expect(e.pathId, 'quran_wird');
      expect(e.contentVersion, def.version);
      expect(e.floor, 2);
      expect(e.startedOn, day);
      expect(await logged(tester), hasLength(seed().length)); // no event
    });

    testAxiom('a frequency path\'s floors are its repeat: times a week, or '
        'days', (tester) async {
      await pump(tester, at(8, 5), items: const [], enrollments: const {});
      await open(tester, EnrollScreen(content.paths['gym_visits']!));
      expect(sunk(tester, 'once a week'), isTrue);
      expect(find.text('2 times a week'), findsOneWidget);
      expect(find.text('4 times a week'), findsOneWidget);
      expect(find.text('I will go to the gym once a week'), findsOneWidget);
      await pump(tester, at(8, 5), items: const [], enrollments: const {});
      await open(tester, EnrollScreen(content.paths['fast_mon_thu']!));
      expect(sunk(tester, 'on Monday'), isTrue);
      expect(find.text('I will fast on Monday'), findsOneWidget);
      // A fast is not anchored to a prayer.
      expect(find.text('After Fajr'), findsNothing);
      await press(tester, find.text('on Monday, Thursday'));
      await press(tester, find.byKey(enrollSaveKey));
      final i = (await stored(tester)).values.single.latest;
      expect(i.repeat, const WeekdaysRepeat({1, 4}));
    });

    testAxiom('head start: an existing habit\'s real history, from '
        'pathProgress', (tester) async {
      await pump(tester, at(8, 5), enrollments: const {});
      final def = content.paths['quran_wird']!;
      final p = pathProgress(
        def,
        PathEnrollment(
          itemId: 'quran',
          pathId: def.id,
          contentVersion: def.version,
          floor: 1,
          startedOn: day,
        ),
        item: ItemHistory('quran', [ItemRevision(from, quran)]),
        events: EffectiveEvents(seed()),
        clock: clock,
        today: day,
      );
      expect(p.rungValue, 14); // the seed's week of pages
      await open(tester, EnrollScreen(def));
      expect(find.text("You've already done 14 of 20"), findsOneWidget);
      await press(tester, find.byKey(enrollSaveKey));
      // The habit itself joins the path: no second Quran wird.
      final items = await stored(tester);
      expect(items, hasLength(fixture().length));
      expect((await enrolledNow(tester))['quran']!.pathId, 'quran_wird');
    });

    testAxiom('no history, no head start', (tester) async {
      await pump(tester, at(8, 5), items: const [], enrollments: const {});
      await open(tester, EnrollScreen(content.paths['quran_wird']!));
      expect(find.textContaining('already done'), findsNothing);
    });

    testAxiom('2x Arabic at 360x640: Save is reachable', (tester) async {
      await pump(
        tester,
        at(8, 5),
        items: const [],
        enrollments: const {},
        lang: 'ar',
        scale: 2,
        size: const Size(360, 640),
      );
      await open(tester, EnrollScreen(content.paths['tasbih_after_prayer']!));
      await press(tester, find.byKey(enrollSaveKey));
      expect(find.byType(EnrollScreen), findsNothing);
      expect(
        (await enrolledNow(tester)).values.single.pathId,
        'tasbih_after_prayer',
      );
    });
  });

  group('habit screen', () {
    testAxiom('rolling consistency, reserves, runs, rung and step; near the '
        'end, what remains at the floor', (tester) async {
      await pump(tester, at(8, 5));
      await open(tester, const HabitScreen('quran'));
      final s = statsOf(fixture(), seed(), 'quran', day);
      String days(int n) => en.unitSpan('day', n, '$n');
      // Thirteen days since 1 December, the last six kept.
      expect(s.c.of, 13);
      expect(s.c.done, 6);
      expect(find.text('6 of the last 13 days'), findsOneWidget);
      expect(
        find.text(en.reservesLeft(s.c.reservesLeft, '${s.c.reservesLeft}')),
        findsOneWidget,
      );
      expect(find.text('Current run: ${days(s.c.currentRun)}'), findsOneWidget);
      expect(find.text('Longest run: ${days(s.c.longestRun)}'), findsOneWidget);
      expect(find.text('One juz, step 3 of 4'), findsOneWidget);
      // 14 of 20 pages: six to go at one page a day.
      expect(find.text('At 1 page a day, about 6 days to go'), findsOneWidget);
      expect(find.text('Graduate'), findsNothing);
      expect(find.textContaining('Ready for'), findsNothing);
      for (final w in tester.widgetList<Text>(find.byType(Text))) {
        expect(badCopy(w.data ?? ''), isFalse, reason: w.data);
      }
    });

    testAxiom('early in a rung, the progress made', (tester) async {
      await pump(
        tester,
        at(8, 5),
        events: [
          ev(
            at(15, 0, d: 13),
            item('quran'),
            EventKind.done,
            key: key(item('quran'), 0, day.addDays(-1)),
            amount: 3,
          ),
        ],
      );
      await open(tester, const HabitScreen('quran'));
      expect(find.text('3 pages so far'), findsOneWidget);
      expect(find.textContaining('to go'), findsNothing);
    });

    testAxiom('Qiyam at 10 verses a night: what remains, in nights', (
      tester,
    ) async {
      final qiyam = fixture().firstWhere((i) => i.id == 'qiyam');
      // Rung 0 (three nights a week) done on 10 December; rung 1 (100
      // verses) has 80 since: two nights to go at ten a night.
      await pump(
        tester,
        at(8, 5),
        items: [qiyam],
        events: [
          for (final (d, verses) in [
            (8, 10),
            (9, 10),
            (10, 10),
            (11, 20),
            (12, 30),
            (13, 30),
          ])
            ev(
              at(21, 0, d: d),
              item('qiyam'),
              EventKind.done,
              key: key(item('qiyam'), 0, CivilDate(2026, 12, d)),
              amount: verses.toDouble(),
            ),
        ],
        enrollments: {
          'qiyam': const PathEnrollment(
            itemId: 'qiyam',
            pathId: 'qiyam',
            contentVersion: 1,
            floor: 10,
            startedOn: CivilDate(2026, 12, 7),
          ),
        },
      );
      await open(tester, const HabitScreen('qiyam'));
      expect(
        find.text('At 10 verses a night, about 2 nights to go'),
        findsOneWidget,
      );
    });

    testAxiom('modes: no numbers hides the counts; paused', (tester) async {
      await pump(tester, at(8, 5));
      await open(tester, const HabitScreen('quran'));
      expect(sunk(tester, 'Normal'), isTrue);
      await press(tester, find.text('Just mark done, no numbers'));
      expect((await stored(tester))['quran']!.latest.mode, ItemMode.noNumbers);
      expect(find.textContaining('of the last'), findsNothing);
      expect(find.textContaining('step 3 of 4'), findsNothing);
      await press(tester, find.text('Paused'));
      expect((await stored(tester))['quran']!.latest.mode, ItemMode.paused);
      final h = (await stored(tester))['quran']!;
      expect(h.revisions.last.effectiveFrom, day);
    });

    testAxiom('Stop asks once, then stops the habit from today; its past '
        'stays', (tester) async {
      await pump(tester, at(8, 5));
      await open(tester, const HabitScreen('quran'));
      await press(tester, find.byKey(stopKey));
      expect((await stored(tester))['quran']!.revisions, hasLength(1));
      await press(tester, find.byKey(stopConfirmKey));
      expect(find.byType(HabitScreen), findsNothing);
      final h = (await stored(tester))['quran']!;
      expect(h.latest.archived, isTrue);
      expect(h.revisions.last.effectiveFrom, day);
      expect(h.at(day.addDays(-1))!.archived, isFalse);
    });

    testAxiom('a run of none is not shown (M1)', (tester) async {
      await pump(tester, at(8, 5));
      await open(tester, const HabitScreen('gym'));
      expect(find.textContaining('of the last'), findsOneWidget);
      expect(find.textContaining('Current run'), findsNothing);
      expect(find.textContaining('Longest run'), findsNothing);
    });

    testAxiom('Calm mode hides the runs', (tester) async {
      await pump(tester, at(8, 5));
      await open(tester, const HabitScreen('quran'));
      expect(find.textContaining('Current run'), findsOneWidget);
      await writeSettings(
        tester,
        (s) => s.saveNotificationPrefs(NotificationPrefs(calmMode: true)),
      );
      expect(find.textContaining('Current run'), findsNothing);
      expect(find.textContaining('Longest run'), findsNothing);
      expect(find.textContaining('of the last'), findsOneWidget);
    });

    testAxiom('graduation: offered when eligible; it then lives on Today\'s '
        'list', (tester) async {
      final events = daily('quran', steadySince, day, amount: 1);
      final s = statsOf([steadyQuran], events, 'quran', day);
      expect(
        graduationEligible(s.h, s.c, day, onTimeOfLast28: s.onTime),
        isTrue,
      );
      await pump(
        tester,
        at(15, 0),
        items: [steadyQuran],
        events: events,
        enrollments: steadyOnPath(),
      );
      await open(tester, const HabitScreen('quran'));
      await press(tester, find.byKey(graduateKey));
      final stored0 = await stored(tester);
      expect(stored0['quran']!.latest.mode, ItemMode.graduated);
      expect(find.byKey(graduateKey), findsNothing);
      final q = buildNowQueue(
        at(15, 0),
        DayContext(
          clock: clock,
          mizanDay: day,
          items: stored0,
          events: EffectiveEvents(await logged(tester)),
          seasons: const SeasonPack([]),
        ),
      );
      expect(q.cards.where((c) => c.ref == item('quran')), isEmpty);
      expect(q.todaysList.habits.map((e) => e.ref), contains(item('quran')));
    });
  });

  group('step-up', () {
    testAxiom('a quiet offer; accepted, the new floor from today and the '
        'event', (tester) async {
      final events = daily('quran', steadySince, day, amount: 1);
      final s = statsOf([steadyQuran], events, 'quran', day);
      expect(
        stepUpEligible(
          content.paths['quran_wird']!,
          steadyOnPath()['quran']!,
          s.c,
          day,
          events: EffectiveEvents(events),
        ),
        isTrue,
      );
      await pump(
        tester,
        at(8, 5),
        items: [steadyQuran],
        events: events,
        enrollments: steadyOnPath(),
      );
      await open(tester, const HabitScreen('quran'));
      expect(find.text('Ready for 2 pages?'), findsOneWidget);
      // Never applied without the tap (red line 8).
      expect((await stored(tester))['quran']!.revisions, hasLength(1));
      expect(
        (await logged(tester)).where((e) => e.kind == EventKind.stepUpAccepted),
        isEmpty,
      );
      await press(tester, find.byKey(stepUpKey));
      final up = (await logged(tester)).last;
      expect(up.kind, EventKind.stepUpAccepted);
      expect(up.ref, item('quran'));
      expect(up.amount, 2);
      final h = (await stored(tester))['quran']!;
      expect(h.revisions.last.effectiveFrom, day);
      expect(h.latest.target, 2);
      expect(h.latest.details['presetId'], 'quran_wird');
      expect(h.latest.timings, quran.timings);
      expect(find.textContaining('Ready for'), findsNothing);
    });

    testAxiom('waits out the first week (novelty window)', (tester) async {
      Future<void> onDay(int age, {required bool shown}) async {
        await pump(
          tester,
          at(8, 5),
          items: [steadyQuran],
          events: daily('quran', steadySince, day, amount: 1),
          enrollments: steadyOnPath(),
          firstDay: day.addDays(-age),
        );
        await open(tester, const HabitScreen('quran'));
        expect(
          find.text('Ready for 2 pages?'),
          shown ? findsOneWidget : findsNothing,
          reason: 'day ${age + 1}',
        );
      }

      await onDay(5, shown: false);
      await onDay(7, shown: true);
    });

    testAxiom('one new thing a week', (tester) async {
      Future<void> after(int daysSinceNew, {required bool shown}) async {
        await pump(
          tester,
          at(8, 5),
          items: [steadyQuran],
          events: [
            ...daily('quran', steadySince, day, amount: 1),
            // Another habit's step-up, accepted [daysSinceNew] days ago.
            ev(
              at(9, 0, d: 14 - daysSinceNew),
              item('other'),
              EventKind.stepUpAccepted,
              amount: 2,
            ),
          ],
          enrollments: steadyOnPath(),
          firstDay: day.addDays(-20),
        );
        await open(tester, const HabitScreen('quran'));
        expect(
          find.text('Ready for 2 pages?'),
          shown ? findsOneWidget : findsNothing,
          reason: '$daysSinceNew days after',
        );
      }

      await after(3, shown: false);
      await after(7, shown: true);
    });

    testAxiom('never past a Sunnah ceiling (red line 8)', (tester) async {
      final q = content.paths['quran_wird']!;
      final capped = PathDef(
        id: q.id,
        version: q.version,
        habitClass: q.habitClass,
        unit: q.unit,
        floors: q.floors,
        rungs: q.rungs,
        ceilings: const PathCeilings(maxDailyAmount: 1),
        title: q.title,
        references: q.references,
        tags: q.tags,
      );
      await pump(
        tester,
        at(8, 5),
        items: [steadyQuran],
        events: daily('quran', steadySince, day, amount: 1),
        enrollments: steadyOnPath(),
        bundle: ContentBundle(
          seasons: content.seasons,
          paths: {...content.paths, q.id: capped},
          presets: content.presets,
          copy: content.copy,
        ),
      );
      await open(tester, const HabitScreen('quran'));
      expect(find.byKey(graduateKey), findsOneWidget); // otherwise eligible
      expect(find.byKey(stepUpKey), findsNothing);
      expect(find.textContaining('Ready for'), findsNothing);
    });

    testAxiom('kept without numbers: no offer of a size', (tester) async {
      await pump(
        tester,
        at(8, 5),
        items: [steadyQuran.copyWith(mode: ItemMode.noNumbers)],
        events: daily('quran', steadySince, day, amount: 1),
        enrollments: steadyOnPath(),
      );
      await open(tester, const HabitScreen('quran'));
      expect(find.byKey(stepUpKey), findsNothing);
      expect(find.textContaining('Ready for'), findsNothing);
      expect(find.textContaining('2 pages'), findsNothing);
    });

    testAxiom('declined, it is gone for 14 days', (tester) async {
      Future<void> at14(int days, {required bool shown}) async {
        final today = day.addDays(days);
        await pump(
          tester,
          at(8, 5, d: 14 + days),
          items: [steadyQuran],
          events: daily('quran', steadySince, today, amount: 1),
          enrollments: steadyOnPath(),
        );
        await writeSettings(tester, (s) => s.declineStepUp('quran', day));
        await open(tester, const HabitScreen('quran'));
        expect(
          find.text('Ready for 2 pages?'),
          shown ? findsOneWidget : findsNothing,
          reason: 'day +$days',
        );
      }

      await pump(
        tester,
        at(8, 5),
        items: [steadyQuran],
        events: daily('quran', steadySince, day, amount: 1),
        enrollments: steadyOnPath(),
      );
      await open(tester, const HabitScreen('quran'));
      await press(tester, find.byKey(declineStepUpKey));
      expect(find.textContaining('Ready for'), findsNothing);
      expect(
        await tester.runAsync(() => SettingsRepository(db).stepUpDeclines()),
        {'quran': day},
      );
      expect(
        (await logged(tester)).where((e) => e.kind == EventKind.stepUpAccepted),
        isEmpty,
      );
      await at14(13, shown: false);
      await at14(14, shown: true);
    });
  });

  group('Eid taper', () {
    final eid = at(12, 0, y: 2027, mo: 3, d: 9); // 1 Shawwal 1448
    LogEvent on(int mo, int d, String id) => ev(
      at(16, 0, y: 2027, mo: mo, d: d),
      item(id),
      EventKind.done,
      key: key(item(id), 0, CivilDate(2027, mo, d)),
    );
    List<Item> habits() => [
      quran.copyWith(
        amountType: AmountType.measure,
        unit: 'pages',
        target: 2,
        details: {'pathId': 'quran_wird', 'presetId': 'quran_wird'},
      ),
      fixture()
          .firstWhere((i) => i.id == 'qiyam')
          .copyWith(details: {'pathId': 'qiyam', 'presetId': 'qiyam'}),
      fixture()
          .firstWhere((i) => i.id == 'gym')
          .copyWith(timings: anytimeDay, details: {'pathId': 'gym_visits'}),
    ];

    testAxiom('one Ramadan habit kept at its smallest floor; the others as '
        'they are', (tester) async {
      await pump(
        tester,
        eid,
        items: habits(),
        events: [
          ev(
            at(16, 0, y: 2027, mo: 1, d: 20),
            item('quran'),
            EventKind.stepUpAccepted,
            amount: 2,
          ),
          on(1, 10, 'gym'), // before Ramadan only
          on(2, 15, 'quran'),
          on(2, 16, 'quran'),
          on(2, 15, 'qiyam'),
          prayed(
            PrayerId.dhuhr,
            at(11, 55, y: 2027, mo: 3, d: 9),
            on: clock.mizanDayOf(eid),
          ),
        ],
        enrollments: {
          'quran': const PathEnrollment(
            itemId: 'quran',
            pathId: 'quran_wird',
            contentVersion: 1,
            floor: 1,
            startedOn: CivilDate(2027, 1, 1),
          ),
        },
      );
      expect(find.text('Eid al-Fitr'), findsOneWidget);
      await press(tester, find.text('Choose a habit to keep'));
      expect(find.byType(EidTaperScreen), findsOneWidget);
      expect(find.text('Quran wird'), findsOneWidget);
      expect(find.text('Qiyam'), findsOneWidget);
      expect(find.text('Gym'), findsNothing);
      final before = await stored(tester);
      await press(tester, find.text('Quran wird'));
      await press(tester, find.byKey(taperKeepKey));
      expect(find.byType(EidTaperScreen), findsNothing);
      final events = EffectiveEvents(await logged(tester));
      final e = (await enrolledNow(tester))['quran']!;
      expect(currentFloor(e, events), 1);
      final after = await stored(tester);
      expect(after['quran']!.latest.target, 1);
      expect(
        after['quran']!.revisions.last.effectiveFrom,
        clock.mizanDayOf(eid),
      );
      // The other is left as it is: no revision, no enrollment, no event.
      expect(
        after['qiyam']!.revisions,
        hasLength(before['qiyam']!.revisions.length),
      );
      expect((await enrolledNow(tester)).containsKey('qiyam'), isFalse);
      expect(events.forRef(item('qiyam')).length, 1);
    });

    testAxiom('a habit not yet on its path joins it at the smallest floor', (
      tester,
    ) async {
      await pump(
        tester,
        eid,
        items: habits(),
        events: [
          on(2, 15, 'qiyam'),
          prayed(
            PrayerId.dhuhr,
            at(11, 55, y: 2027, mo: 3, d: 9),
            on: clock.mizanDayOf(eid),
          ),
        ],
        enrollments: const {},
      );
      await press(tester, find.text('Choose a habit to keep'));
      expect(find.text('Quran wird'), findsNothing);
      await press(tester, find.text('Qiyam'));
      await press(tester, find.byKey(taperKeepKey));
      final e = (await enrolledNow(tester))['qiyam']!;
      expect(e.pathId, 'qiyam');
      expect(e.floor, content.paths['qiyam']!.floors.first);
      expect(e.startedOn, clock.mizanDayOf(eid));
    });

    testAxiom('no habit kept in Ramadan: nothing is offered', (tester) async {
      await pump(
        tester,
        eid,
        items: habits(),
        events: [
          on(1, 10, 'gym'),
          prayed(
            PrayerId.dhuhr,
            at(11, 55, y: 2027, mo: 3, d: 9),
            on: clock.mizanDayOf(eid),
          ),
        ],
        enrollments: const {},
      );
      expect(find.text('Eid al-Fitr'), findsOneWidget);
      expect(find.text('Choose a habit to keep'), findsNothing);
    });

    testAxiom('a habit whose floor cannot be written on it is not offered', (
      tester,
    ) async {
      // A bare yes/no custom habit has no size to keep it at: offering it
      // would leave the item and its enrollment disagreeing.
      await pump(
        tester,
        eid,
        items: [stretch()],
        events: [
          on(2, 15, 'stretch'),
          prayed(
            PrayerId.dhuhr,
            at(11, 55, y: 2027, mo: 3, d: 9),
            on: clock.mizanDayOf(eid),
          ),
        ],
        enrollments: stretchOnPath(),
      );
      expect(find.text('Eid al-Fitr'), findsOneWidget);
      expect(find.text('Choose a habit to keep'), findsNothing);
    });
  });

  group('a custom path on Now', () {
    /// Asr prayed; Stretch done every day from [first] December to the
    /// 13th.
    List<LogEvent> since(int first) => [
      for (var d = first; d <= 13; d++)
        ev(
          at(16, 0, d: d),
          item('stretch'),
          EventKind.done,
          key: key(item('stretch'), 0, CivilDate(2026, 12, d)),
        ),
      prayed(PrayerId.asr, at(14, 50)),
    ];

    testAxiom('its card shows the rung and step from the copy', (tester) async {
      await pump(
        tester,
        at(16, 5),
        items: [stretch()],
        events: since(12),
        enrollments: stretchOnPath(),
        bundle: noSeasons,
      );
      expect(find.text('Stretch'), findsOneWidget);
      // Two of eight days this month: the first step (2) reached.
      expect(find.text('8 days a month, step 2 of 4'), findsOneWidget);
    });

    testAxiom("its completion gets the path's fact, the rung named from "
        'the copy', (tester) async {
      await pump(
        tester,
        at(16, 5),
        items: [stretch()],
        events: since(7),
        enrollments: stretchOnPath(startedOn: const CivilDate(2026, 12, 7)),
        bundle: noSeasons,
      );
      await act(tester, find.widgetWithText(Slab, 'Done'));
      // The eighth day this month completes the first rung.
      expect(
        inMoment(find.text(fact('rungDone', {'rung': '8 days a month'}))),
        findsOneWidget,
      );
    });
  });
}
