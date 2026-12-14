import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:mizan_prototype/clay/marks.dart';
import 'package:mizan_prototype/day_view.dart';
import 'package:mizan_prototype/fixture.dart';
import 'package:mizan_prototype/now_screen.dart';
import 'package:mizan_prototype/scrubber.dart';
import 'package:mizan_prototype/strings.dart';
import 'package:mizan_prototype/tokens.dart';
import 'package:timezone/timezone.dart' as tz;

import 'now_screen_test.dart'
    show at, item, key, loadContent, loadFonts, longName;

void main() {
  setUpAll(() async {
    initEngineTimeZones();
    loadContent();
    await loadFonts();
  });

  void phone(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(375, 812)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 47, bottom: 34);
    addTearDown(tester.view.reset);
  }

  /// The day view on a 375×812 phone at [h]:[m].
  Future<ScrubberState> pump(
    WidgetTester tester, {
    int h = 15,
    int m = 30,
    Lang lang = Lang.en,
    double scale = 1,
    List<LogEvent> events = const [],
  }) async {
    phone(tester);
    final s = ScrubberState()..setTime(at(h, m));
    s.events = [...s.events, ...events];
    await tester.pumpWidget(
      MaterialApp(
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: DayView(
          state: s,
          tokens: MizanTokens.defaults(),
          lang: lang,
          bottom: ScrubberBar(s),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return s;
  }

  List<AxiomSegment> work(ScrubberState s) {
    final ctx = s.context;
    return axiomDayFor(
      ctx.mizanDay,
      axioms: ctx.items.values.where((h) => h.latest.kind == ItemKind.axiom),
      clock: ctx.clock,
      events: ctx.events,
      coveredBySick: const {},
      weekStart: ctx.clock.settings.weekStart,
    ).segments;
  }

  Rect rect(WidgetTester tester, Key k) => tester.getRect(find.byKey(k));
  Finder inPeriod(Object period, Finder f) =>
      find.descendant(of: find.byKey(periodKey(period)), matching: f);
  Rect viewport(WidgetTester tester) => tester.getRect(
    find.ancestor(
      of: find.byKey(periodKey(PrayerId.fajr)),
      matching: find.byType(SingleChildScrollView),
    ),
  );
  bool inView(WidgetTester tester, Key k) {
    final r = rect(tester, k), v = viewport(tester);
    return r.top >= v.top - .5 && r.bottom <= v.bottom + .5;
  }

  LogEvent stateEvent(Map<String, Object?> payload) => fixtureClock.stamp(
    id: 'state',
    at: at(5, 30),
    ref: const ItemRef.none(),
    kind: EventKind.stateStarted,
    payload: payload,
  );

  testWidgets('the list is grouped between prayers; the night is one period', (
    tester,
  ) async {
    await pump(
      tester,
      events: [
        fixtureClock.stamp(
          id: 'v',
          at: at(9, 0),
          ref: item('vitamin_d'),
          kind: EventKind.done,
          occurrenceKey: key(item('vitamin_d')),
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
    // Six periods, Isha's running to Fajr: ten hours in a few lines.
    for (final id in [...PrayerId.values.map<Object>((p) => p), 'sunrise']) {
      expect(find.byKey(periodKey(id)), findsOneWidget);
    }
    expect(rect(tester, periodKey(PrayerId.isha)).height, lessThan(320));
    // Done carries a carved tick.
    Finder tick(Object occurrence) => find.descendant(
      of: find.byKey(lineKey(occurrence)),
      matching: find.byWidgetPredicate(
        (w) => w is Mark && w.glyph == Glyph.tick,
      ),
    );
    expect(tick(key(item('vitamin_d'))), findsOneWidget);
    expect(tick(key(item('doctor'))), findsNothing);
  });

  testWidgets('Work parted by Dhuhr and Asr: three pieces, the prayer '
      'between each', (tester) async {
    final s = await pump(tester);
    final pieces = work(s);
    expect(pieces, hasLength(3));
    for (final (seg, period) in pieces.indexed.map(
      (e) => (e.$2, ['sunrise', PrayerId.dhuhr, PrayerId.asr][e.$1]),
    )) {
      expect(inPeriod(period, find.byKey(lineKey(seg.window))), findsOneWidget);
    }
    for (final (i, p) in [PrayerId.dhuhr, PrayerId.asr].indexed) {
      final prayer = rect(tester, periodKey(p)).top;
      expect(
        rect(tester, lineKey(pieces[i].window)).bottom,
        lessThanOrEqualTo(prayer),
      );
      expect(
        rect(tester, lineKey(pieces[i + 1].window)).top,
        greaterThan(prayer),
      );
    }
    expect(find.text('until Dhuhr'), findsOneWidget);
    expect(find.text('until 16:00'), findsOneWidget);
  });

  testWidgets('tapping a prayer on the band scrolls the list to it', (
    tester,
  ) async {
    await pump(tester, h: 8, m: 0);
    expect(inView(tester, periodKey(PrayerId.isha)), isFalse);
    await tester.tap(find.byKey(tickKey(PrayerId.isha)));
    await tester.pumpAndSettle();
    expect(
      rect(tester, periodKey(PrayerId.isha)).top,
      closeTo(viewport(tester).top, 1),
    );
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

  testWidgets('15:30: now sits after Work resumed, before the Doctor, and '
      'the day opens on it', (tester) async {
    final s = await pump(tester);
    final last = work(s).last;
    expect(inPeriod(PrayerId.asr, find.byKey(nowKey)), findsOneWidget);
    final now = rect(tester, nowKey);
    expect(
      rect(tester, lineKey(last.window)).bottom,
      lessThanOrEqualTo(now.top),
    );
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

  testWidgets('scrubbing keeps now in view', (tester) async {
    final s = await pump(tester, h: 8, m: 0);
    s.setTime(at(23, 30));
    await tester.pumpAndSettle();
    expect(inPeriod(PrayerId.isha, find.byKey(nowKey)), findsOneWidget);
    expect(inView(tester, nowKey), isTrue);
  });

  testWidgets('a new Mizan day opens afresh on its current period', (
    tester,
  ) async {
    final s = await pump(tester);
    await tester.tap(find.byKey(tickKey(PrayerId.fajr)));
    await tester.pumpAndSettle();
    expect(
      rect(tester, periodKey(PrayerId.fajr)).top,
      closeTo(viewport(tester).top, 1),
    );
    // Tuesday, 12:30: the next Mizan day, in its Dhuhr period.
    s.setTime(tz.TZDateTime(fixtureClock.loc.zone, 2026, 12, 15, 12, 30));
    await tester.pumpAndSettle();
    expect(find.text('Tuesday 15 December'), findsOneWidget);
    expect(
      rect(tester, periodKey(PrayerId.dhuhr)).top,
      closeTo(viewport(tester).top, 1),
    );
  });

  testWidgets("the chosen ends are named in the list; Today's list is the "
      'recessed panel at the foot', (tester) async {
    await pump(tester);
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
    for (final name in ['Creatine', 'Water', 'Renew passport', longName]) {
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
    // Below every period.
    expect(
      tester.getRect(panel).top,
      greaterThan(rect(tester, periodKey(PrayerId.isha)).bottom),
    );
  });

  testWidgets('21:00: an item moved onto the list shows once, as its line', (
    tester,
  ) async {
    final s = await pump(tester, h: 21, m: 0);
    // Season cards replace timed habits in the evening: Qiyam joins the list.
    expect(
      s.queue.todaysList.habits.map((e) => e.ref),
      contains(item('qiyam')),
    );
    expect(find.byKey(lineKey(key(item('qiyam')))), findsOneWidget);
    expect(find.text('Qiyam'), findsOneWidget);
  });

  testWidgets('an excused day: prayers are neutral anchors, no names', (
    tester,
  ) async {
    await pump(
      tester,
      events: [
        stateEvent(const {'type': 'excused'}),
      ],
    );
    for (final p in PrayerId.values) {
      expect(find.text(const S(Lang.ar).prayer(p)), findsNothing);
      expect(find.text(const S(Lang.en).prayer(p)), findsNothing);
      expect(find.byKey(tickKey(p)), findsNothing);
    }
    expect(find.text('11:48'), findsOneWidget); // Dhuhr's time, still there
    expect(find.textContaining('chosen time'), findsNothing);
    expect(work(ScrubberState()), hasLength(3));
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('Arabic lays out right to left at 375×812 (${scale}x)', (
      tester,
    ) async {
      await pump(tester, lang: Lang.ar, scale: scale);
      expect(
        Directionality.of(tester.element(find.byKey(nowKey))),
        TextDirection.rtl,
      );
      expect(
        find.descendant(of: find.byKey(listKey), matching: find.text(longName)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byKey(nowKey), matching: find.text('١٥:٣٠')),
        findsOneWidget,
      ); // now, in Arabic digits
      expect(find.text('الليل، وما زال يوم الإثنين'), findsOneWidget);
      expect(find.text('ينتهي وقت العصر المختار'), findsOneWidget);
      expect(find.textContaining('·'), findsNothing);
      // The band reads from the right: Fajr's name right of Isha's.
      expect(
        rect(tester, tickKey(PrayerId.fajr)).center.dx,
        greaterThan(rect(tester, tickKey(PrayerId.isha)).center.dx),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('"See the whole day" opens the day view; the clay back mark '
      'returns', (tester) async {
    phone(tester);
    final s = ScrubberState()..setTime(at(12, 0));
    await tester.pumpWidget(
      MaterialApp(
        home: NowScreen(
          state: s,
          tokens: MizanTokens.defaults(),
          bottom: ScrubberBar(s),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DayView), findsNothing);
    await tester.tap(find.text('See the whole day'));
    await tester.pumpAndSettle();
    expect(find.byType(DayView), findsOneWidget);
    expect(find.byKey(periodKey(PrayerId.dhuhr)), findsOneWidget);
    expect(find.bySemanticsLabel('Back'), findsOneWidget);
    await tester.tap(find.byKey(backKey));
    await tester.pumpAndSettle();
    expect(find.byType(DayView), findsNothing);
  });
}
