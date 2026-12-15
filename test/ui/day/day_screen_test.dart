import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/ui_providers.dart';
import 'package:mizan/data/repos/item_repository.dart';
import 'package:mizan/design/clay/marks.dart';
import 'package:mizan/design/clay/slab.dart' show Tap;
import 'package:mizan/design/clay/sun_arc.dart';
import 'package:mizan/design/clay/sun_band.dart';
import 'package:mizan/design/tokens.dart';
import 'package:mizan/ui/axioms/axiom_editor.dart';
import 'package:mizan/ui/day/day_screen.dart';
import 'package:mizan/ui/editor/item_editor.dart';
import 'package:mizan/ui/editor/stop_link.dart';
import 'package:mizan/ui/menu_screen.dart';
import 'package:mizan/ui/now/now_screen.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../now/now_screen_test.dart' hide main;

const _whole = {'en': 'See the whole day', 'ar': 'عرض اليوم كاملًا'};
const _en = {
  PrayerId.fajr: 'Fajr',
  PrayerId.dhuhr: 'Dhuhr',
  PrayerId.asr: 'Asr',
  PrayerId.maghrib: 'Maghrib',
  PrayerId.isha: 'Isha',
};
const _ar = {
  PrayerId.fajr: 'الفجر',
  PrayerId.dhuhr: 'الظهر',
  PrayerId.asr: 'العصر',
  PrayerId.maghrib: 'المغرب',
  PrayerId.isha: 'العشاء',
};

/// The app at [now], then the day view from Now's "See the whole day".
Future<void> openDay(
  WidgetTester tester,
  tz.TZDateTime now, {
  List<Item>? items,
  List<LogEvent>? events,
  String lang = 'en',
  bool arabicDigits = false,
  double scale = 1,
  Size size = const Size(375, 812),
}) async {
  await pump(
    tester,
    now,
    items: items,
    events: events,
    lang: lang,
    arabicDigits: arabicDigits,
    scale: scale,
    size: size,
  );
  // Before the database closes (tear-downs run last first): a failed
  // expectation skips testNow's unmount, and a mounted app holds it open.
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
  final link = find.text(_whole[lang]!);
  await tester.ensureVisible(link);
  await tap(tester, link);
  expect(find.byType(DayScreen), findsOneWidget);
}

Rect rect(WidgetTester tester, Key k) => tester.getRect(find.byKey(k));
Finder inPeriod(Object period, Finder f) =>
    find.descendant(of: find.byKey(periodKey(period)), matching: f);
Finder inLine(Object id, Finder f) =>
    find.descendant(of: find.byKey(lineKey(id)), matching: f);
Rect viewport(WidgetTester tester) => tester.getRect(
  find.ancestor(
    of: find.byKey(periodKey(PrayerId.fajr)),
    matching: find.byType(SingleChildScrollView),
  ),
);

/// [k]'s period brought to the top of the list, or as near as the list's
/// end allows.
void expectAtTop(WidgetTester tester, Key k) {
  final position = tester
      .state<ScrollableState>(
        find.ancestor(
          of: find.byKey(periodKey(PrayerId.fajr)),
          matching: find.byType(Scrollable),
        ),
      )
      .position;
  final top = rect(tester, k).top, v = viewport(tester).top;
  if (position.pixels < position.maxScrollExtent) {
    expect(top, closeTo(v, 1));
  } else {
    expect(top, greaterThanOrEqualTo(v - 1));
    expect(inView(tester, k), isTrue);
  }
}

bool inView(WidgetTester tester, Key k) {
  final r = rect(tester, k), v = viewport(tester);
  return r.top >= v.top - .5 && r.bottom <= v.bottom + .5;
}

Finder tick(Object id) => inLine(
  id,
  find.byWidgetPredicate((w) => w is Mark && w.glyph == Glyph.tick),
);

/// Every word on screen.
List<String> words(WidgetTester tester) => [
  for (final t in tester.widgetList<Text>(find.byType(Text)))
    t.data ?? t.textSpan?.toPlainText() ?? '',
];

LogEvent excused() => ev(
  at(5, 30),
  const ItemRef.none(),
  EventKind.stateStarted,
  payload: const {'type': 'excused'},
);

/// The work pieces of Monday, in order.
List<Object> workPieces(WidgetTester tester) {
  final ctx = ProviderScope.containerOf(
    tester.element(find.byType(DayScreen)),
  ).read(nowViewProvider).value!.ctx;
  return [
    for (final s in axiomDayFor(
      day,
      axioms: ctx.items.values.where((h) => h.latest.kind == ItemKind.axiom),
      clock: ctx.clock,
      events: ctx.events,
      coveredBySick: const {},
      weekStart: ctx.clock.settings.weekStart,
    ).segments)
      s.window,
  ];
}

/// Steps the time chooser's sun [n] marks later (earlier if negative), as
/// a screen reader's increase and decrease do.
Future<void> step(WidgetTester tester, int n) async {
  for (var i = 0; i < n.abs(); i++) {
    tester.widget<SunArc>(find.byType(SunArc)).onStep(n.sign);
    await tester.pump();
  }
}

/// Opens line [id]'s actions (unless open) and taps [action] there.
Future<void> act(WidgetTester tester, Object id, String action) async {
  final button = inLine(id, find.text(action));
  if (button.evaluate().isEmpty) {
    final row = inLine(id, find.byType(Tap)).first;
    await tester.ensureVisible(row);
    await tap(tester, row);
  }
  await tester.ensureVisible(button);
  await tap(tester, button);
}

Future<List<ItemRevision>> revisions(WidgetTester tester, String id) async =>
    (await tester.runAsync(() => ItemRepository(db).loadAll()))![id]!.revisions;

void main() {
  setUpAll(loadContentAndFonts);

  testNow('the list is grouped between prayers; the night is one period; '
      'done carries a carved tick', (tester) async {
    await openDay(
      tester,
      at(15, 30),
      events: [
        ...seed(),
        ev(
          at(9, 0),
          item('vitamin_d'),
          EventKind.done,
          key: key(item('vitamin_d')),
        ),
      ],
    );
    for (final (occurrence, period) in [
      (key(item('metformin')), 'sunrise'),
      (key(item('vitamin_d')), 'sunrise'),
      (key(item('quran')), PrayerId.asr),
      (key(item('doctor')), PrayerId.asr),
      (key(item('gym')), PrayerId.asr),
      (key(item('qiyam')), PrayerId.isha),
      (key(item('metformin'), 1), PrayerId.isha),
    ]) {
      expect(
        inPeriod(period, find.byKey(lineKey(occurrence))),
        findsOneWidget,
        reason: occurrence,
      );
    }
    for (final id in [...PrayerId.values, 'sunrise']) {
      expect(find.byKey(periodKey(id)), findsOneWidget);
    }
    expect(find.text('Monday 14 December'), findsOneWidget);
    expect(tick(key(item('vitamin_d'))), findsOneWidget);
    expect(tick(key(item('doctor'))), findsNothing);
    expect(words(tester).where(badCopy), isEmpty);
  });

  testNow('Work parted by Dhuhr and Asr: three pieces, the prayer between '
      'each', (tester) async {
    await openDay(tester, at(15, 30));
    final pieces = workPieces(tester);
    expect(pieces, hasLength(3));
    for (final (i, period) in [
      'sunrise',
      PrayerId.dhuhr,
      PrayerId.asr,
    ].indexed) {
      expect(inPeriod(period, find.byKey(lineKey(pieces[i]))), findsOneWidget);
    }
    for (final (i, p) in [PrayerId.dhuhr, PrayerId.asr].indexed) {
      await tester.ensureVisible(find.byKey(periodKey(p)));
      await tester.pumpAndSettle();
      final prayer = rect(tester, periodKey(p)).top;
      expect(
        rect(tester, lineKey(pieces[i])).bottom,
        lessThanOrEqualTo(prayer),
      );
      expect(rect(tester, lineKey(pieces[i + 1])).top, greaterThan(prayer));
    }
    expect(find.text('until Dhuhr'), findsOneWidget);
    expect(find.text('until 16:00'), findsOneWidget);
  });

  testNow('two overlapping commitments: two pieces each, side by side; a '
      'break set at 12:30 parts the day there', (tester) async {
    await openDay(
      tester,
      at(9, 0),
      items: [
        for (final i in fixture())
          if (i.id != 'work') i,
        makeItem('work', 'Work', ItemKind.axiom, const [
          WindowTiming(ClockRef(8, 0), ClockRef(14, 0)),
        ]).copyWith(
          details: const {
            'breakAt': {'dhuhr': '12:30'},
          },
        ),
        makeItem('course', 'Course', ItemKind.axiom, const [
          WindowTiming(ClockRef(8, 0), ClockRef(13, 0)),
        ]),
      ],
    );
    final pieces = workPieces(tester);
    expect(pieces, hasLength(4));
    Rect r(int i) => rect(tester, lineKey(pieces[i]));
    // Work's morning beside Course's: one row, two columns.
    final first = [
      for (final i in [0, 1, 2, 3])
        if (r(i).top == r(0).top) i,
    ];
    expect(first, hasLength(2));
    expect(r(first[0]).center.dx, isNot(closeTo(r(first[1]).center.dx, 1)));
    // Course pauses at Dhuhr, Work at its own 12:30 break.
    expect(find.text('until Dhuhr'), findsOneWidget);
    expect(find.text('until 12:30'), findsOneWidget);
    expect(find.text('12:50'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testNow('tapping a prayer on the band scrolls the list to it', (
    tester,
  ) async {
    await openDay(tester, at(8, 0));
    expect(inView(tester, periodKey(PrayerId.isha)), isFalse);
    await tester.tap(find.byKey(tickKey(PrayerId.isha)));
    await tester.pumpAndSettle();
    expectAtTop(tester, periodKey(PrayerId.isha));
    await tester.tap(find.byKey(tickKey(PrayerId.dhuhr)));
    await tester.pumpAndSettle();
    expect(
      rect(tester, periodKey(PrayerId.dhuhr)).top,
      closeTo(viewport(tester).top, 1),
    );
    // The band itself, near a tick, does the same.
    final band = tester.getRect(find.byType(SunBand));
    await tester.tapAt(Offset(band.left + 2, band.top + 20)); // Fajr's end
    await tester.pumpAndSettle();
    expect(
      rect(tester, periodKey(PrayerId.fajr)).top,
      closeTo(viewport(tester).top, 1),
    );
  });

  testNow('15:30: now sits after Work resumed, before the Doctor, and the '
      'day opens on it', (tester) async {
    await openDay(tester, at(15, 30));
    final last = workPieces(tester).last;
    expect(inPeriod(PrayerId.asr, find.byKey(nowKey)), findsOneWidget);
    final now = rect(tester, nowKey);
    expect(rect(tester, lineKey(last)).bottom, lessThanOrEqualTo(now.top));
    expect(
      rect(tester, lineKey(key(item('doctor')))).top,
      greaterThanOrEqualTo(now.bottom),
    );
    expect(inView(tester, nowKey), isTrue);
    expect(
      find.descendant(of: find.byKey(nowKey), matching: find.text('15:30')),
      findsOneWidget,
    );
  });

  testNow('as the clock moves, now stays in view', (tester) async {
    await openDay(tester, at(8, 0));
    await moveTo(tester, at(23, 30));
    expect(inPeriod(PrayerId.isha, find.byKey(nowKey)), findsOneWidget);
    expect(inView(tester, nowKey), isTrue);
  });

  testNow('at Fajr the view rolls to the new Mizan day, opened afresh on its '
      'current period', (tester) async {
    await openDay(tester, at(15, 30));
    await tester.tap(find.byKey(tickKey(PrayerId.fajr)));
    await tester.pumpAndSettle();
    await moveTo(tester, at(12, 30, d: 15));
    expect(find.text('Tuesday 15 December'), findsOneWidget);
    expect(
      rect(tester, periodKey(PrayerId.dhuhr)).top,
      closeTo(viewport(tester).top, 1),
    );
  });

  testNow("the chosen ends are named in the list; Today's list is the "
      'recessed panel at the foot', (tester) async {
    await openDay(tester, at(15, 30));
    expect(
      inPeriod(PrayerId.asr, find.text("Asr's chosen time ends")),
      findsOneWidget,
    );
    expect(
      inPeriod(PrayerId.isha, find.text("Isha's chosen time ends")),
      findsOneWidget,
    );
    expect(
      inPeriod(PrayerId.isha, find.text('Night, still Monday')),
      findsOneWidget,
    );
    final panel = find.byKey(listKey);
    for (final name in ['Creatine', 'Water', 'Renew passport']) {
      expect(
        find.descendant(of: panel, matching: find.text(name)),
        findsOneWidget,
        reason: name,
      );
      expect(find.text(name), findsOneWidget, reason: '$name only there');
    }
    expect(
      find.descendant(of: panel, matching: find.text('0 of 3 L')),
      findsOneWidget,
    );
    expect(
      tester.getRect(panel).top,
      greaterThan(rect(tester, periodKey(PrayerId.isha)).bottom),
    );
  });

  testNow('21:00: an item moved onto the list shows once, as its line', (
    tester,
  ) async {
    await openDay(tester, at(21, 0));
    final list = ProviderScope.containerOf(
      tester.element(find.byType(DayScreen)),
    ).read(nowViewProvider).value!.queue.todaysList;
    // Season cards replace timed habits in the evening: Qiyam joins the list.
    expect(list.habits.map((e) => e.ref), contains(item('qiyam')));
    expect(find.byKey(lineKey(key(item('qiyam')))), findsOneWidget);
    expect(find.text('Qiyam'), findsOneWidget);
  });

  testNow('the back and forward marks load the neighbouring days; a past '
      'day shows its done ticks', (tester) async {
    await openDay(tester, at(12, 0));
    await tap(tester, find.text('Previous day'));
    expect(find.text('Sunday 13 December'), findsOneWidget);
    final sunday = const CivilDate(2026, 12, 13);
    expect(tick(key(item('qiyam'), 0, sunday)), findsOneWidget);
    expect(tick(key(item('metformin'), 1, sunday)), findsOneWidget);
    expect(tick(key(item('metformin'), 0, sunday)), findsNothing);
    expect(find.byKey(nowKey), findsNothing); // now is another day
    expect(workPieces(tester), hasLength(3)); // Monday's, not shown Sunday
    expect(find.text('until Dhuhr'), findsNothing); // no work on Sunday
    await tap(tester, find.text('Next day'));
    await tap(tester, find.text('Next day'));
    expect(find.text('Tuesday 15 December'), findsOneWidget);
    expect(
      find.byKey(lineKey(key(item('quran'), 0, day.addDays(1)))),
      findsOneWidget,
    );
    await tap(tester, find.text('Previous day'));
    expect(find.text('Monday 14 December'), findsOneWidget);
    expect(find.byKey(nowKey), findsOneWidget);
  });

  testNow('moving a habit "Just today" logs moved; it sits at its new time '
      'today only', (tester) async {
    await openDay(tester, at(12, 0));
    await act(tester, key(item('quran')), 'Move');
    expect(find.byType(SunArc), findsOneWidget);
    expect(find.text('Just today'), findsOneWidget);
    expect(find.text('From now on'), findsOneWidget);
    await step(tester, 3); // 14:47 → 14:50 → 14:55 → 15:00
    expect(find.text('15:00'), findsOneWidget);
    await tap(tester, find.text('Just today'));
    final e = await last(tester);
    expect(e.kind, EventKind.moved);
    expect(e.ref, item('quran'));
    expect(e.occurrenceKey, key(item('quran')));
    expect(e.payload, {'start': '15:00'});
    expect(find.byType(DayScreen), findsOneWidget);
    expect(inLine(key(item('quran')), find.text('15:00')), findsOneWidget);
    expect((await revisions(tester, 'quran')), hasLength(1));
    // Tomorrow it is after Asr again.
    await tap(tester, find.text('Next day'));
    final tomorrow = key(item('quran'), 0, day.addDays(1));
    expect(inLine(tomorrow, find.text('15:00')), findsNothing);
  });

  testNow('moving a habit "From now on" writes a revision from today', (
    tester,
  ) async {
    await openDay(
      tester,
      at(12, 0),
      items: [
        ...fixture(),
        makeItem('stretch', 'Stretch', ItemKind.habit, const [
          FixedTiming(ClockRef(13, 0)),
        ]),
      ],
    );
    await act(tester, key(item('stretch')), 'Move');
    await step(tester, 6);
    await tap(tester, find.text('From now on'));
    final revs = await revisions(tester, 'stretch');
    expect(revs, hasLength(2));
    expect(revs.last.effectiveFrom, day);
    expect(revs.last.item.timings, const [FixedTiming(ClockRef(13, 30))]);
    expect(
      (await logged(tester)).where((e) => e.kind == EventKind.moved),
      isEmpty,
    );
    expect(inLine(key(item('stretch')), find.text('13:30')), findsOneWidget);
  });

  testNow('a missed one-off appointment offers "Pick a new time"; saving '
      'moves it to its new day, with no penalty', (tester) async {
    await openDay(tester, at(18, 0));
    final doctor = key(item('doctor'));
    // Only the missed one-off offers it: not the habits, not the pieces.
    expect(find.text('Pick a new time'), findsOneWidget);
    expect(inLine(doctor, find.text('Pick a new time')), findsOneWidget);
    await tester.ensureVisible(inLine(doctor, find.text('Pick a new time')));
    await tap(tester, inLine(doctor, find.text('Pick a new time')));
    expect(find.text('Monday 14 December'), findsOneWidget);
    expect(find.text('16:30'), findsOneWidget);
    expect(words(tester).where(badCopy), isEmpty);
    await tap(tester, find.text('Next day'));
    expect(find.text('Tuesday 15 December'), findsOneWidget);
    await tap(tester, find.text('Save'));
    final revs = await revisions(tester, 'doctor');
    expect(revs, hasLength(2));
    expect(revs.last.effectiveFrom, day);
    expect(revs.last.item.repeat, OnceRepeat(day.addDays(1)));
    expect(revs.last.item.timings, const [
      FixedTiming(ClockRef(16, 30), duration: Duration(minutes: 45)),
    ]);
    // Off today; on Tuesday at 16:30.
    expect(find.byKey(lineKey(doctor)), findsNothing);
    await tap(tester, find.text('Next day'));
    expect(
      inLine(key(item('doctor'), 0, day.addDays(1)), find.text('16:30')),
      findsOneWidget,
    );
    expect(find.text('Pick a new time'), findsNothing);
    expect(words(tester).where(badCopy), isEmpty);
  });

  testNow('a prayer past its whole time, unlogged, offers "I prayed it"; '
      'never while its time is open', (tester) async {
    await openDay(tester, at(12, 0));
    // Fajr's time ended at sunrise; Dhuhr's is open.
    expect(find.text('I prayed it'), findsOneWidget);
    expect(inPeriod(PrayerId.fajr, find.text('I prayed it')), findsOneWidget);
    await tester.ensureVisible(find.text('I prayed it'));
    await tap(tester, find.text('I prayed it'));
    final e = await last(tester);
    expect(e.kind, EventKind.madeUp);
    expect(e.ref, prayer(PrayerId.fajr));
    expect(e.occurrenceKey, key(prayer(PrayerId.fajr)));
    expect(find.text('I prayed it'), findsNothing);
  });

  testNow('a prayer logged in its time is not offered again', (tester) async {
    await openDay(
      tester,
      at(12, 0),
      events: [...seed(), prayed(PrayerId.fajr, at(5, 20))],
    );
    expect(find.text('I prayed it'), findsNothing);
  });

  testNow("yesterday's missed Isha, made up this morning, shows as made up "
      "in yesterday's view; tonight's Isha card is unaffected", (tester) async {
    await openDay(tester, at(7, 0));
    await tap(tester, find.text('Previous day'));
    const sunday = CivilDate(2026, 12, 13);
    // A past day's prayers are all past their time: each is offered.
    expect(find.text('I prayed it'), findsNWidgets(5));
    final isha = inPeriod(PrayerId.isha, find.text('I prayed it'));
    await tester.ensureVisible(isha);
    await tap(tester, isha);
    final e = await last(tester);
    expect(e.kind, EventKind.madeUp);
    expect(e.ref, prayer(PrayerId.isha));
    expect(e.occurrenceKey, key(prayer(PrayerId.isha), 0, sunday));
    expect(e.mizanDay, day); // logged this morning
    expect(find.text('Sunday 13 December'), findsOneWidget);
    expect(inPeriod(PrayerId.isha, find.text('I prayed it')), findsNothing);
    expect(find.text('I prayed it'), findsNWidgets(4));
    expect(
      find.descendant(
        of: find.byKey(periodHeadKey(PrayerId.isha)),
        matching: find.byWidgetPredicate(
          (w) => w is Mark && w.glyph == Glyph.tick,
        ),
      ),
      findsOneWidget,
    );
    // Today's Isha is untouched: no tick, not offered (its time is ahead),
    // and its card comes tonight.
    await tap(tester, find.text('Next day'));
    expect(inPeriod(PrayerId.isha, find.text('I prayed it')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(periodHeadKey(PrayerId.isha)),
        matching: find.byWidgetPredicate(
          (w) => w is Mark && w.glyph == Glyph.tick,
        ),
      ),
      findsNothing,
    );
    await tap(tester, find.bySemanticsLabel('Back'));
    await moveTo(tester, at(19, 0));
    final q = ProviderScope.containerOf(
      tester.element(find.byType(NowScreen)),
    ).read(nowViewProvider).value!.queue;
    expect(q.cards.first.ref, prayer(PrayerId.isha));
    expect(find.text('Isha'), findsWidgets);
  });

  testNow('a past day offers "I prayed it" from the day of the first event '
      'on, never before the user started (R22)', (tester) async {
    // The first event: Sunday night's Qiyam.
    await openDay(
      tester,
      at(7, 0),
      events: [
        ev(
          at(21, 0, d: 13),
          item('qiyam'),
          EventKind.done,
          key: key(item('qiyam'), 0, const CivilDate(2026, 12, 13)),
        ),
      ],
    );
    await tap(tester, find.text('Previous day'));
    expect(find.text('Sunday 13 December'), findsOneWidget);
    expect(find.text('I prayed it'), findsNWidgets(5));
    await tap(tester, find.text('Previous day'));
    expect(find.text('Saturday 12 December'), findsOneWidget);
    expect(find.text('I prayed it'), findsNothing);
  });

  testNow('"From now on" refused by a later scheduled change says so, '
      'quietly', (tester) async {
    final stretch = makeItem('stretch', 'Stretch', ItemKind.habit, const [
      FixedTiming(ClockRef(13, 0)),
    ]);
    await openDay(tester, at(12, 0), items: [...fixture(), stretch]);
    await tester.runAsync(
      () => ItemRepository(db).update(
        stretch.copyWith(name: 'Stretches'),
        const CivilDate(2026, 12, 20),
      ),
    );
    await settle(tester);
    await act(tester, key(item('stretch')), 'Move');
    await step(tester, 6);
    await tap(tester, find.text('From now on'));
    expect(await revisions(tester, 'stretch'), hasLength(2));
    expect(
      inLine(
        key(item('stretch')),
        find.text('This item has a later change scheduled'),
      ),
      findsOneWidget,
    );
    expect(words(tester).where(badCopy), isEmpty);
  });

  testNow('a reschedule refused by a later scheduled change says so', (
    tester,
  ) async {
    final doctor = fixture().firstWhere((i) => i.id == 'doctor');
    await openDay(tester, at(18, 0));
    await tester.runAsync(
      () => ItemRepository(
        db,
      ).update(doctor.copyWith(name: 'Doctor'), const CivilDate(2026, 12, 20)),
    );
    await settle(tester);
    final pick = inLine(key(item('doctor')), find.text('Pick a new time'));
    await tester.ensureVisible(pick);
    await tap(tester, pick);
    await tap(tester, find.text('Next day'));
    await tap(tester, find.text('Save'));
    expect(await revisions(tester, 'doctor'), hasLength(2));
    expect(
      inLine(
        key(item('doctor')),
        find.text('This item has a later change scheduled'),
      ),
      findsOneWidget,
    );
  });

  for (final lang in ['en', 'ar']) {
    testNow('an excused day ($lang): prayers are neutral boundaries, no '
        'names anywhere, no offer, and the word is never said', (tester) async {
      await openDay(
        tester,
        at(15, 30),
        events: [...seed(), excused()],
        lang: lang,
      );
      for (final p in PrayerId.values) {
        for (final name in [_en[p]!, _ar[p]!]) {
          // Not as a heading, nor in "until Dhuhr" / «حتى الظهر».
          expect(find.textContaining(name), findsNothing, reason: name);
        }
        expect(find.byKey(tickKey(p)), findsNothing);
      }
      expect(find.text('11:48'), findsOneWidget); // Dhuhr's time, still there
      expect(find.textContaining('chosen time'), findsNothing);
      expect(find.textContaining('المختار'), findsNothing);
      expect(find.text('I prayed it'), findsNothing);
      expect(find.text('صلّيتها'), findsNothing);
      expect(
        words(
          tester,
        ).where((w) => RegExp('excus|عذر', caseSensitive: false).hasMatch(w)),
        isEmpty,
      );
      expect(workPieces(tester), hasLength(3));
    });
  }

  for (final scale in [1.0, 2.0]) {
    testNow('Arabic lays out right to left at 375×812 (${scale}x)', (
      tester,
    ) async {
      await openDay(
        tester,
        at(15, 30),
        lang: 'ar',
        arabicDigits: true,
        scale: scale,
      );
      expect(
        Directionality.of(tester.element(find.byKey(nowKey))),
        TextDirection.rtl,
      );
      expect(
        find.descendant(of: find.byKey(nowKey), matching: find.text('١٥:٣٠')),
        findsOneWidget,
      );
      expect(find.text('الإثنين ١٤ ديسمبر'), findsOneWidget);
      expect(find.text('الليل، وما زال يوم الإثنين'), findsOneWidget);
      expect(find.text('ينتهي وقت العصر المختار'), findsOneWidget);
      expect(find.textContaining('·'), findsNothing);
      // The band reads from the right: Fajr's name right of Isha's.
      expect(
        rect(tester, tickKey(PrayerId.fajr)).center.dx,
        greaterThan(rect(tester, tickKey(PrayerId.isha)).center.dx),
      );
      expect(words(tester).where(badCopy), isEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  testNow('Arabic at 2× on a 360×640 phone: the list scrolls and the back '
      'mark returns', (tester) async {
    await openDay(
      tester,
      at(8, 0),
      lang: 'ar',
      scale: 2,
      size: const Size(360, 640),
    );
    expect(tester.takeException(), isNull);
    // The date and the band never take more than half: the day is usable.
    expect(viewport(tester).height, greaterThan(250));
    final list = find.ancestor(
      of: find.byKey(periodKey(PrayerId.fajr)),
      matching: find.byType(Scrollable),
    );
    final position = tester.state<ScrollableState>(list).position;
    final before = position.pixels;
    await tester.drag(list, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(position.pixels, greaterThan(before));
    final back = find.bySemanticsLabel('رجوع');
    expect(back.hitTestable(), findsOneWidget);
    await tap(tester, back);
    expect(find.byType(DayScreen), findsNothing);
    expect(find.byType(NowScreen), findsOneWidget);
  });

  group('a line\'s actions (C1, I3, I6)', () {
    testNow('a tap opens them in place: Done logs it; Undo takes it back '
        'as an undo event, nothing deleted', (tester) async {
      await openDay(tester, at(12, 0));
      final vit = key(item('vitamin_d'));
      expect(inLine(vit, find.text('Edit')), findsNothing);
      await act(tester, vit, 'Done');
      final done = await last(tester);
      expect(
        (done.kind, done.ref, done.occurrenceKey),
        (EventKind.done, item('vitamin_d'), vit),
      );
      expect(tick(vit), findsOneWidget);
      // Answered: no second log, and no move for an intake.
      expect(inLine(vit, find.text('Done')), findsNothing);
      expect(inLine(vit, find.text('Move')), findsNothing);
      final before = (await logged(tester)).length;
      await act(tester, vit, 'Undo');
      final undo = await last(tester);
      expect(undo.kind, EventKind.undo);
      expect(undo.payload, {'eventId': done.id});
      expect(await logged(tester), hasLength(before + 1));
      expect(tick(vit), findsNothing);
      expect(inLine(vit, find.text('Done')), findsOneWidget);
      // Tapped again, the line closes.
      await tester.ensureVisible(inLine(vit, find.byType(Tap)).first);
      await tap(tester, inLine(vit, find.byType(Tap)).first);
      expect(inLine(vit, find.text('Edit')), findsNothing);
    });

    testNow('a dose has its three answers; Skipped reads plainly, with no '
        'tick, and Undo opens it again', (tester) async {
      await openDay(tester, at(12, 0));
      final dose = key(item('metformin'));
      await act(tester, dose, 'Skipped');
      final e = await last(tester);
      expect((e.kind, e.occurrenceKey), (EventKind.doseSkipped, dose));
      expect(inLine(dose, find.text('Taken')), findsNothing);
      expect(inLine(dose, find.text('Skipped')), findsOneWidget); // the word
      expect(tick(dose), findsNothing);
      expect(words(tester).where(badCopy), isEmpty);
      await act(tester, dose, 'Undo');
      expect(inLine(dose, find.text('Taken')), findsOneWidget);
      expect(inLine(dose, find.text('Not sure')), findsOneWidget);
    });

    testNow('done by the counted-day rule, as on Now: a credited habit\'s '
        'other timing is ticked, moves no more, and can still be logged', (
      tester,
    ) async {
      final tasbih = makeItem('tasbih', 'Tasbih', ItemKind.habit, const [
        AfterEventTiming(PrayerStartAnchor(PrayerId.fajr)),
        AfterEventTiming(PrayerStartAnchor(PrayerId.asr)),
      ]).copyWith(amountType: AmountType.count, unit: 'times', target: 33);
      await openDay(
        tester,
        at(12, 0),
        items: [...fixture(), tasbih],
        events: [
          ...seed(),
          ev(
            at(5, 30),
            item('tasbih'),
            EventKind.done,
            key: key(item('tasbih')),
            amount: 33,
          ),
        ],
      );
      final asr = key(item('tasbih'), 1);
      expect(tick(asr), findsOneWidget);
      await act(tester, asr, 'Done');
      expect(inLine(asr, find.text('Move')), findsNothing);
      expect((await last(tester)).occurrenceKey, asr);
    });

    testNow('Edit opens the item\'s editor; its Stop asks once, then stops '
        'it from today: the line goes, the past stays', (tester) async {
      await openDay(tester, at(12, 0));
      final evening = key(item('metformin'), 1);
      await act(tester, evening, 'Edit');
      expect(find.byType(ItemEditor), findsOneWidget);
      expect(find.text('Metformin'), findsWidgets);
      final events = (await logged(tester)).length;
      await tap(tester, find.byKey(stopKey));
      expect(
        find.text(
          'Stop it from today? The days before stay as they '
          'are.',
        ),
        findsOneWidget,
      );
      await tap(tester, find.text('Keep it'));
      expect(find.byKey(stopConfirmKey), findsNothing);
      expect(await revisions(tester, 'metformin'), hasLength(1));
      await tap(tester, find.byKey(stopKey));
      await tap(tester, find.byKey(stopConfirmKey));
      expect(find.byType(ItemEditor), findsNothing);
      expect(find.byType(DayScreen), findsOneWidget);
      final revs = await revisions(tester, 'metformin');
      expect(revs, hasLength(2));
      expect((revs.last.effectiveFrom, revs.last.item.archived), (day, true));
      expect(find.byKey(lineKey(evening)), findsNothing);
      expect(await logged(tester), hasLength(events));
      // Yesterday it is still there.
      await tap(tester, find.text('Previous day'));
      expect(
        find.byKey(lineKey(key(item('metformin'), 1, day.addDays(-1)))),
        findsOneWidget,
      );
    });

    testNow('a commitment\'s piece opens its editor, where it can be '
        'stopped from today', (tester) async {
      await openDay(tester, at(12, 0));
      final piece = workPieces(tester).first;
      expect(inLine(piece, find.text('Done')), findsNothing);
      await act(tester, piece, 'Edit');
      expect(find.byType(AxiomEditor), findsOneWidget);
      await tester.ensureVisible(find.byKey(stopKey));
      await tap(tester, find.byKey(stopKey));
      await tester.ensureVisible(find.byKey(stopConfirmKey));
      await tap(tester, find.byKey(stopConfirmKey));
      expect(find.byType(DayScreen), findsOneWidget);
      expect((await revisions(tester, 'work')).last.item.archived, isTrue);
      expect(find.byKey(lineKey(piece)), findsNothing);
    });

    testNow("a row of Today's list opens Edit and Undo too", (tester) async {
      await openDay(
        tester,
        at(12, 0),
        events: [
          ...seed(),
          ev(
            at(9, 0),
            item('creatine'),
            EventKind.done,
            key: key(item('creatine')),
          ),
        ],
      );
      final creatine = key(item('creatine'));
      await act(tester, creatine, 'Undo');
      expect((await last(tester)).kind, EventKind.undo);
      expect(inLine(creatine, find.text('Done')), findsOneWidget);
      expect(inLine(creatine, find.text('Edit')), findsOneWidget);
    });

    testNow('pressed, a line sits on the shade in ink only', (tester) async {
      await openDay(tester, at(12, 0));
      final row = inLine(key(item('vitamin_d')), find.byType(Tap)).first;
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      final p = MizanTokens.defaults().light;
      List<Color?> inks() => [
        for (final t in tester.widgetList<Text>(
          find.descendant(of: row, matching: find.byType(Text)),
        ))
          t.style?.color,
      ];
      expect(inks(), contains(p.inkSoft)); // the time and "until 11:00"
      final press = await tester.startGesture(tester.getCenter(row));
      await tester.pump(const Duration(milliseconds: 200));
      expect(
        tester
            .widget<ColoredBox>(
              find.descendant(of: row, matching: find.byType(ColoredBox)),
            )
            .color,
        p.wallShade,
      );
      expect(inks(), everyElement(p.ink));
      await press.cancel();
      await tester.pumpAndSettle();
    });

    testNow('a done line tells screen readers it is done (I7)', (tester) async {
      final handle = tester.ensureSemantics();
      await openDay(
        tester,
        at(12, 0),
        events: [
          ...seed(),
          ev(
            at(9, 0),
            item('vitamin_d'),
            EventKind.done,
            key: key(item('vitamin_d')),
          ),
        ],
      );
      Finder row(Object id) => inLine(id, find.byType(Tap)).first;
      expect(
        tester.getSemantics(row(key(item('vitamin_d')))),
        isSemantics(hasCheckedState: true, isChecked: true),
      );
      expect(
        tester.getSemantics(row(key(item('quran')))),
        isSemantics(hasCheckedState: true, isChecked: false),
      );
      handle.dispose();
    });
  });

  testNow('the menu\'s "Whole day" opens the day view', (tester) async {
    await pump(tester, at(12, 0));
    await tap(tester, find.byKey(menuKey));
    expect(find.byType(MenuScreen), findsOneWidget);
    await tap(tester, find.text('Whole day'));
    expect(find.byType(DayScreen), findsOneWidget);
    expect(find.text('Monday 14 December'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Back'));
    expect(find.byType(MenuScreen), findsOneWidget);
  });
}
