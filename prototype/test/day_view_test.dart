import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:mizan_prototype/day/pieces.dart';
import 'package:mizan_prototype/day_view.dart';
import 'package:mizan_prototype/fixture.dart';
import 'package:mizan_prototype/now_screen.dart';
import 'package:mizan_prototype/scrubber.dart';
import 'package:mizan_prototype/strings.dart';
import 'package:mizan_prototype/tokens.dart';

import 'now_screen_test.dart'
    show at, sep, item, key, loadContent, loadFonts, longName;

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
    bool reduceMotion = false,
    bool excused = false,
  }) async {
    phone(tester);
    final s = ScrubberState()..setTime(at(h, m));
    if (excused) {
      s.events = [
        ...s.events,
        fixtureClock.stamp(
          id: 'excused',
          at: at(5, 30),
          ref: const ItemRef.none(),
          kind: EventKind.stateStarted,
          payload: const {'type': 'excused'},
        ),
      ];
    }
    await tester.pumpWidget(
      MaterialApp(
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: reduceMotion,
          ),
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

  AxiomDay axiomsOf(ScrubberState s) {
    final ctx = s.context;
    return axiomDayFor(
      ctx.mizanDay,
      axioms: ctx.items.values.where((h) => h.latest.kind == ItemKind.axiom),
      clock: ctx.clock,
      events: ctx.events,
      coveredBySick: const {},
      weekStart: ctx.clock.settings.weekStart,
    );
  }

  Rect rect(WidgetTester tester, Key k) => tester.getRect(find.byKey(k));
  double midY(WidgetTester tester, Key k) => rect(tester, k).center.dy;
  String hm(DateTime t) => const S(Lang.en).hm(t);
  DayRule rule(WidgetTester tester, PrayerId p) => tester.widget(
    find.descendant(
      of: find.byKey(prayerKey(p)),
      matching: find.byType(DayRule),
    ),
  );
  Rect viewport(WidgetTester tester) => tester.getRect(
    find.ancestor(
      of: find.byKey(nowKey),
      matching: find.byType(SingleChildScrollView),
    ),
  );

  testWidgets('Work is three blocks, cut by the Dhuhr and Asr breaks', (
    tester,
  ) async {
    final s = await pump(tester);
    final day = axiomsOf(s);
    expect(day.segments, hasLength(3));
    expect(
      [for (final b in day.breaks) b.prayer],
      [PrayerId.dhuhr, PrayerId.asr],
    );
    // One drawn block per engine segment, labelled with its own start.
    for (final seg in day.segments) {
      expect(find.byKey(axiomKey(seg.window)), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(rowKey(seg.window)),
          matching: find.text(hm(seg.window.start)),
        ),
        findsOneWidget,
      );
    }
    // Each prayer's rule runs through the gap between two blocks.
    for (final (i, b) in day.breaks.indexed) {
      final rule = midY(tester, prayerKey(b.prayer));
      expect(
        rect(tester, axiomKey(day.segments[i].window)).bottom,
        lessThan(rule),
      );
      expect(
        rect(tester, axiomKey(day.segments[i + 1].window)).top,
        greaterThan(rule),
      );
    }
    expect(find.text('Break until 12:08'), findsOneWidget);
    expect(find.text('Break until 15:07'), findsOneWidget);
    for (final p in PrayerId.values) {
      expect(rule(tester, p).neutral, isFalse, reason: p.name);
    }
    // After midnight is still this Mizan day.
    expect(find.text('Night, still Monday'), findsOneWidget);
  });

  testWidgets('15:30: the now line sits after the Asr break, before 16:00', (
    tester,
  ) async {
    final s = await pump(tester);
    final last = axiomsOf(s).segments.last;
    final now = midY(tester, nowKey);
    expect(midY(tester, prayerKey(PrayerId.asr)), lessThan(now));
    // Work resumed at 15:07: its row is above the line, its block around it.
    expect(rect(tester, rowKey(last.window)).bottom, lessThanOrEqualTo(now));
    expect(rect(tester, axiomKey(last.window)).bottom, greaterThan(now));
    expect(rect(tester, rowKey(key(item('gym')))).top, greaterThan(now));
    expect(rect(tester, rowKey(key(item('doctor')))).top, greaterThan(now));
    // Opened on the present: the line is inside the scrolled viewport.
    final view = viewport(tester);
    expect(now, inExclusiveRange(view.top, view.bottom));
    // ...and no prayer rule is cut in half by the top edge.
    for (final p in PrayerId.values) {
      final r = rect(tester, prayerKey(p));
      expect(
        r.top < view.top && r.bottom > view.top,
        isFalse,
        reason: '${p.name} rule $r cut by the top at ${view.top}',
      );
    }
  });

  testWidgets("the tray holds Today's list; anytime items get no rows", (
    tester,
  ) async {
    await pump(tester);
    final tray = find.byKey(trayKey);
    for (final name in ['Creatine', 'Water', 'Renew passport', longName]) {
      expect(
        find.descendant(of: tray, matching: find.text(name)),
        findsOneWidget,
        reason: name,
      );
      expect(find.text(name), findsOneWidget, reason: '$name only in tray');
    }
  });

  testWidgets('21:00: an item moved onto the list shows once, as its row', (
    tester,
  ) async {
    final s = await pump(tester, h: 21, m: 0);
    // Season cards replace timed habits in the evening: Qiyam joins the list.
    expect(
      s.queue.todaysList.habits.map((e) => e.ref),
      contains(item('qiyam')),
    );
    expect(find.byKey(rowKey(key(item('qiyam')))), findsOneWidget);
    expect(find.text('Qiyam'), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(trayKey), matching: find.text('Qiyam')),
      findsNothing,
    );
  });

  for (final (lang, name, words) in [
    (Lang.en, 'Quran wird', 'After Asr${sep}until Maghrib'),
    (Lang.ar, 'ورد القرآن', 'بعد العصر، حتى المغرب'),
  ]) {
    testWidgets('tapping Quran explains its timing (${lang.name})', (
      tester,
    ) async {
      await pump(tester, lang: lang);
      final row = find.byKey(rowKey(key(item('quran'))));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: row, matching: find.textContaining(name)),
        findsOneWidget,
      );
      expect(find.text(words), findsNothing);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.text(words), findsOneWidget);
      if (lang == Lang.ar) expect(find.textContaining('·'), findsNothing);
    });
  }

  testWidgets('each timing reads in words; a task shows its own time', (
    tester,
  ) async {
    await pump(tester);
    for (final (id, words) in [
      ('doctor', 'Fixed 16:30${sep}45 min'),
      ('vitamin_d', 'Window 08:00–11:00'),
      ('gym', 'After Work${sep}until Fajr'),
      ('qiyam', 'After Isha${sep}until Fajr'),
    ]) {
      final row = find.byKey(rowKey(key(item(id))));
      await tester.ensureVisible(row);
      await tester.pumpAndSettle();
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.text(words), findsOneWidget, reason: id);
      Navigator.of(tester.element(find.text(words))).pop();
      await tester.pumpAndSettle();
    }
    await tester.tap(
      find.descendant(of: find.byKey(trayKey), matching: find.text('Creatine')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Anytime today'), findsOneWidget);
  });

  testWidgets('entering a prayer break parts the Work block, animated', (
    tester,
  ) async {
    final s = await pump(tester, h: 11, m: 40);
    final seg = axiomsOf(s).segments;
    double gap() =>
        rect(tester, axiomKey(seg[1].window)).top -
        rect(tester, axiomKey(seg[0].window)).bottom;
    final closed = gap();
    s.setTime(at(11, 50)); // Dhuhr's break
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final midway = gap();
    await tester.pumpAndSettle();
    final open = gap();
    expect(open, greaterThan(closed));
    expect(midway, inExclusiveRange(closed, open));
  });

  testWidgets('reduce motion: the block parts at once', (tester) async {
    final s = await pump(tester, h: 11, m: 40, reduceMotion: true);
    final seg = axiomsOf(s).segments;
    double gap() =>
        rect(tester, axiomKey(seg[1].window)).top -
        rect(tester, axiomKey(seg[0].window)).bottom;
    final closed = gap();
    s.setTime(at(11, 50));
    await tester.pump();
    await tester.pump();
    final first = gap();
    await tester.pumpAndSettle();
    expect(first, greaterThan(closed));
    expect(gap(), first);
  });

  testWidgets('an excused day: prayers are neutral anchors, no reason', (
    tester,
  ) async {
    final s = await pump(tester, excused: true);
    final day = axiomsOf(s);
    for (final p in PrayerId.values) {
      expect(rule(tester, p).neutral, isTrue, reason: p.name);
      expect(find.text(const S(Lang.ar).prayer(p)), findsNothing);
    }
    expect(find.textContaining('Break until'), findsNothing);
    expect(find.text('11:48'), findsOneWidget); // Dhuhr's time, still there
    // Work's gaps are a workplace fact: they stay, the anchor still in them.
    for (final (i, b) in day.breaks.indexed) {
      final y = midY(tester, prayerKey(b.prayer));
      expect(
        rect(tester, axiomKey(day.segments[i].window)).bottom,
        lessThan(y),
      );
      expect(
        rect(tester, axiomKey(day.segments[i + 1].window)).top,
        greaterThan(y),
      );
    }
  });

  testWidgets('scrubbing keeps the now line in view', (tester) async {
    final s = await pump(tester, h: 8, m: 0);
    s.setTime(at(23, 30));
    await tester.pumpAndSettle();
    final view = viewport(tester);
    expect(midY(tester, nowKey), inExclusiveRange(view.top, view.bottom));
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
        find.descendant(of: find.byKey(trayKey), matching: find.text(longName)),
        findsOneWidget,
      );
      expect(find.text('١٥:٣٠'), findsOneWidget); // the now line, Arabic digits
      expect(find.text('الليل، وما زال يوم الإثنين'), findsOneWidget);
      expect(find.textContaining('·'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('"See the whole day" on the Now screen opens the day view', (
    tester,
  ) async {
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
    expect(find.byKey(prayerKey(PrayerId.dhuhr)), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.byType(DayView), findsNothing);
  });
}
