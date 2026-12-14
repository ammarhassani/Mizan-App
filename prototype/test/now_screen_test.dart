import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:mizan_prototype/fixture.dart';
import 'package:mizan_prototype/now_screen.dart';
import 'package:mizan_prototype/scrubber.dart';
import 'package:mizan_prototype/strings.dart';
import 'package:mizan_prototype/tokens.dart';
import 'package:timezone/timezone.dart' as tz;

const primary = ValueKey('primary');
const card = ValueKey('card');
const longName = 'مكمل فيتامينات متعدد للصباح مع الإفطار';

tz.TZDateTime at(int h, int m) =>
    tz.TZDateTime(fixtureClock.loc.zone, 2026, 12, 14, h, m);
String key(ItemRef ref, [int i = 0]) => occurrenceKey(ref, fixtureDay, i);
ItemRef item(String id) => ItemRef.item(id);
ItemRef prayer(PrayerId p) => ItemRef.prayer(p);

/// Real fonts, so Arabic and large text lay out as on a phone.
Future<void> loadFonts() async {
  for (final (family, dir) in [
    ('IBM Plex Sans', 'ibm_plex_sans'),
    ('IBM Plex Sans Arabic', 'ibm_plex_sans_arabic'),
  ]) {
    final loader = FontLoader(family);
    for (final f in Directory('assets/fonts/$dir').listSync()) {
      if (f is File && f.path.endsWith('.ttf')) {
        loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
      }
    }
    await loader.load();
  }
}

void main() {
  setUpAll(() async {
    initEngineTimeZones();
    fixtureSeasons = SeasonPack.fromJsonList([
      for (final f in Directory('assets/content/seasons').listSync())
        if (f.path.endsWith('.json'))
          for (final j in jsonDecode((f as File).readAsStringSync()) as List)
            (j as Map).cast<String, Object?>(),
    ]);
    fixturePaths = {
      for (final f in Directory('assets/content/paths').listSync())
        if (f.path.endsWith('.json'))
          for (final p in [
            PathDef.fromJson(
              jsonDecode((f as File).readAsStringSync())
                  as Map<String, Object?>,
            ),
          ])
            p.id: p,
    };
    await loadFonts();
  });

  late List<MethodCall> haptics;

  /// The prototype's home on a 375×812 phone with a notch and home bar.
  Future<void> pump(
    WidgetTester tester,
    ScrubberState s, {
    Lang lang = Lang.en,
    double scale = 1,
    bool reduceMotion = false,
  }) async {
    tester.view
      ..physicalSize = const Size(375, 812)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 47, bottom: 34);
    addTearDown(tester.view.reset);
    haptics = [];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method.startsWith('HapticFeedback')) haptics.add(call);
        return null;
      },
    );
    await tester.pumpWidget(
      MaterialApp(
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: reduceMotion,
          ),
          child: child!,
        ),
        home: NowScreen(
          key: ObjectKey(s),
          state: s,
          tokens: MizanTokens.defaults(),
          lang: lang,
          bottom: ScrubberBar(s),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  ScrubberState stateAt(int h, int m) => ScrubberState()..setTime(at(h, m));

  testWidgets('08:05: the critical card ignores a fling, answers Taken', (
    tester,
  ) async {
    final s = stateAt(8, 5);
    await pump(tester, s);
    expect(find.text('Metformin'), findsOneWidget);
    expect(find.text('500 mg at 08:00'), findsOneWidget);
    expect(find.text('Last taken yesterday 20:02'), findsOneWidget);

    final before = List.of(s.events);
    await tester.fling(find.byKey(card), const Offset(0, -500), 2500);
    await tester.pumpAndSettle();
    expect(s.events, before);
    expect(find.text('Metformin'), findsOneWidget);

    await tester.tap(find.byKey(primary));
    await tester.pumpAndSettle();
    expect(s.events, hasLength(before.length + 1));
    expect(s.events.last.kind, EventKind.taken);
    expect(s.events.last.ref, item('metformin'));
    expect(s.events.last.occurrenceKey, key(item('metformin')));
    expect(haptics, hasLength(1));
    expect(find.text('Metformin'), findsNothing);
  });

  testWidgets('critical Skipped and Not sure log their own kinds', (
    tester,
  ) async {
    for (final (label, kind) in [
      ('Skipped', EventKind.doseSkipped),
      ('Not sure', EventKind.notSure),
    ]) {
      final s = stateAt(8, 5);
      await pump(tester, s);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(s.events.last.kind, kind);
      expect(s.events.last.ref, item('metformin'));
      expect(haptics, isEmpty, reason: 'not a completion');
    }
  });

  testWidgets('12:00: a fling up on Dhuhr logs done and shows the next card', (
    tester,
  ) async {
    final s = stateAt(12, 0);
    await pump(tester, s);
    expect(find.text('Dhuhr'), findsOneWidget);
    expect(find.text('Window ends 14:47'), findsOneWidget);
    expect(find.text('Work · paused for Dhuhr'), findsOneWidget);
    // An obligatory prayer has no Skip or Snooze (Q10).
    expect(find.text('Skip today'), findsNothing);
    expect(find.text('Snooze'), findsNothing);
    expect(find.text('See whole day'), findsOneWidget);

    await tester.fling(find.byKey(card), const Offset(0, -500), 2500);
    await tester.pumpAndSettle();
    expect(s.events.last.kind, EventKind.done);
    expect(s.events.last.ref, prayer(PrayerId.dhuhr));
    expect(s.events.last.occurrenceKey, key(prayer(PrayerId.dhuhr)));
    expect(haptics, hasLength(1));
    expect(find.text('Dhuhr'), findsNothing);
    expect(find.text('Metformin'), findsOneWidget);
  });

  testWidgets('reduce motion: the card swaps at once, the words still show', (
    tester,
  ) async {
    final s = stateAt(16, 5)
      ..log(prayer(PrayerId.asr), EventKind.done)
      ..log(
        item('metformin'),
        EventKind.taken,
        occurrenceKey: key(item('metformin')),
      )
      ..log(item('doctor'), EventKind.done, occurrenceKey: key(item('doctor')));
    // The OS setting, not just MediaQuery: Flutter then runs ordinary
    // controllers at 5% of their duration.
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pump(tester, s, reduceMotion: true);
    await tester.fling(find.byKey(card), const Offset(0, -500), 2500);
    await tester.pump();
    await tester.pump();
    expect(find.text('Quran wird'), findsNothing);
    expect(find.text('Gym'), findsOneWidget);
    expect(find.text('Alhamdulillah'), findsOneWidget);
    // Still readable half a second on, gone within the second.
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Alhamdulillah'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Alhamdulillah'), findsNothing);
  });

  testWidgets('one action per card: Skip during the fly-off is ignored', (
    tester,
  ) async {
    final s = stateAt(16, 5)
      ..log(prayer(PrayerId.asr), EventKind.done)
      ..log(
        item('metformin'),
        EventKind.taken,
        occurrenceKey: key(item('metformin')),
      );
    await pump(tester, s);
    expect(find.text('Doctor'), findsOneWidget);
    final before = s.events.length;
    await tester.fling(find.byKey(card), const Offset(0, -500), 2500);
    await tester.pump(const Duration(milliseconds: 50)); // mid-flight
    await tester.tap(find.text('Skip today').first, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(s.events, hasLength(before + 1));
    expect(s.events.last.kind, EventKind.done);
    expect(s.events.last.occurrenceKey, key(item('doctor')));
  });

  testWidgets('prayers as anchors only: the swipe acknowledges', (
    tester,
  ) async {
    final s = ScrubberState(
      clock: DayClock(
        fixtureClock.loc,
        fixtureClock.settings.copyWith(logPrayers: false),
      ),
    )..setTime(at(12, 0));
    expect(s.queue.cards.first.acknowledgeOnly, isTrue);
    await pump(tester, s);
    await tester.fling(find.byKey(card), const Offset(0, -500), 2500);
    await tester.pumpAndSettle();
    expect(s.events.last.kind, EventKind.acknowledged);
    expect(s.events.last.ref, prayer(PrayerId.dhuhr));
    expect(haptics, hasLength(1));
    expect(find.text('Dhuhr'), findsNothing);
    expect(find.text('Metformin'), findsOneWidget);
  });

  testWidgets('a short drag springs back and logs nothing', (tester) async {
    final s = stateAt(12, 0);
    await pump(tester, s);
    final before = List.of(s.events);
    await tester.drag(find.byKey(card), const Offset(0, -40));
    await tester.pumpAndSettle();
    expect(s.events, before);
    expect(find.text('Dhuhr'), findsOneWidget);
  });

  testWidgets('a worship habit: Alhamdulillah and the step fact, under 1 s', (
    tester,
  ) async {
    final s = stateAt(16, 5)
      ..log(prayer(PrayerId.asr), EventKind.done)
      ..log(
        item('metformin'),
        EventKind.taken,
        occurrenceKey: key(item('metformin')),
      )
      ..log(item('doctor'), EventKind.done, occurrenceKey: key(item('doctor')));
    await pump(tester, s);
    expect(find.text('Quran wird'), findsOneWidget);
    expect(find.text('After Asr, until 17:06'), findsOneWidget);
    expect(find.text('One juz, step 3 of 4'), findsOneWidget);
    expect(find.text('Skip today'), findsOneWidget);
    expect(find.text('Snooze'), findsOneWidget);

    await tester.fling(find.byKey(card), const Offset(0, -500), 2500);
    // Frame by frame until the moment shows (after the card flies off).
    for (
      var i = 0;
      i < 40 && find.text('Alhamdulillah').evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Alhamdulillah'), findsOneWidget);
    expect(find.text('Step 3 of 4 complete in One juz'), findsOneWidget);
    // The next card is already there: the moment never gates it.
    expect(find.text('Gym'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1000));
    expect(find.text('Alhamdulillah'), findsNothing);
    await tester.pumpAndSettle();
    expect(s.events.last.kind, EventKind.done);
    expect(s.events.last.ref, item('quran'));
    expect(haptics, hasLength(1));
  });

  testWidgets('Skip today and Snooze are buttons that log their kinds', (
    tester,
  ) async {
    for (final (label, kind) in [
      ('Skip today', EventKind.skipped),
      ('Snooze', EventKind.snoozed),
    ]) {
      final s = stateAt(16, 5)
        ..log(prayer(PrayerId.asr), EventKind.done)
        ..log(
          item('metformin'),
          EventKind.taken,
          occurrenceKey: key(item('metformin')),
        );
      await pump(tester, s);
      expect(find.text('Doctor'), findsOneWidget);
      expect(find.text('16:30 for 45 min'), findsOneWidget); // not 17:15 (Q11)
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(s.events.last.kind, kind);
      expect(s.events.last.occurrenceKey, key(item('doctor')));
      expect(find.text('Doctor'), findsNothing);
    }
  });

  testWidgets("the end card follows Today's list, nothing behind it", (
    tester,
  ) async {
    final s = stateAt(8, 5);
    await pump(tester, s);
    expect(find.text('At work until 16:00'), findsOneWidget);
    await tester.tap(find.byKey(primary)); // Taken
    await tester.pumpAndSettle();
    expect(find.text("Today's list"), findsOneWidget);
    expect(find.text('4 of 4 left'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('later')));
    await tester.pumpAndSettle();
    expect(find.text('Done until Dhuhr · 11:48'), findsOneWidget);
    expect(find.text("4 left on Today's list"), findsOneWidget);
    final before = List.of(s.events);
    await tester.fling(find.byKey(card), const Offset(0, -500), 2500);
    await tester.pumpAndSettle();
    expect(s.events, before);
    expect(find.text('Done until Dhuhr · 11:48'), findsOneWidget);

    // Today's list stays reachable from the end card.
    await tester.tap(find.byKey(primary));
    await tester.pumpAndSettle();
    expect(find.text('4 of 4 left'), findsOneWidget);
  });

  testWidgets("Today's list: quick-add 250 ml raises water to 0.25 / 3 L", (
    tester,
  ) async {
    final s = stateAt(8, 5)
      ..log(
        item('metformin'),
        EventKind.taken,
        occurrenceKey: key(item('metformin')),
      );
    await pump(tester, s);
    await tester.tap(find.byKey(primary)); // open the list
    await tester.pumpAndSettle();
    for (final section in ['Intake', 'Tasks']) {
      expect(find.text(section), findsOneWidget);
    }
    expect(find.text('0 / 3 L'), findsOneWidget);

    await tester.tap(find.text('+250 ml'));
    await tester.pumpAndSettle();
    expect(s.events.last.kind, EventKind.amountAdded);
    expect(s.events.last.ref, item('water'));
    expect(s.events.last.amount, 0.25);
    expect(find.text('0.25 / 3 L'), findsOneWidget);

    await tester.tap(find.text('Creatine'));
    await tester.pumpAndSettle();
    expect(s.events.last.kind, EventKind.done);
    expect(s.events.last.ref, item('creatine'));
    expect(find.text('3 of 4 left'), findsOneWidget);
  });

  testWidgets('welcome back: warm, no backlog, dismissible', (tester) async {
    final s = stateAt(12, 0)
      ..events = [
        fixtureClock.stamp(
          id: 'old',
          at: tz.TZDateTime(fixtureClock.loc.zone, 2026, 12, 11, 15),
          ref: item('quran'),
          kind: EventKind.done,
        ),
      ];
    await pump(tester, s);
    expect(find.text('New day.'), findsOneWidget);
    expect(find.text('Bismillah.'), findsOneWidget);
    await tester.tap(find.byKey(primary));
    await tester.pumpAndSettle();
    expect(find.text('New day.'), findsNothing);
    expect(find.text('Dhuhr'), findsOneWidget);
  });

  group('at 2x text, every card keeps its primary action on screen', () {
    final cases = <String, (ScrubberState Function(), String)>{
      'prayer': (() => stateAt(12, 0), 'Dhuhr'),
      'critical': (() => stateAt(8, 5), 'Metformin'),
      'habit': (
        () => stateAt(16, 5)
          ..log(prayer(PrayerId.asr), EventKind.done)
          ..log(
            item('metformin'),
            EventKind.taken,
            occurrenceKey: key(item('metformin')),
          )
          ..log(
            item('doctor'),
            EventKind.done,
            occurrenceKey: key(item('doctor')),
          ),
        'Quran wird',
      ),
      'task': (
        () => stateAt(16, 5)
          ..log(prayer(PrayerId.asr), EventKind.done)
          ..log(
            item('metformin'),
            EventKind.taken,
            occurrenceKey: key(item('metformin')),
          ),
        'Doctor',
      ),
      'intake': (
        () => stateAt(17, 10)
          ..log(prayer(PrayerId.maghrib), EventKind.done)
          ..log(
            item('metformin'),
            EventKind.taken,
            occurrenceKey: key(item('metformin')),
          )
          ..log(
            item('doctor'),
            EventKind.done,
            occurrenceKey: key(item('doctor')),
          )
          ..log(item('gym'), EventKind.done, occurrenceKey: key(item('gym'))),
        'Protein shake',
      ),
      'season': (
        () => stateAt(5, 30)..log(prayer(PrayerId.fajr), EventKind.done),
        'Fast Monday',
      ),
      "today's list": (
        () => stateAt(8, 5)
          ..log(
            item('metformin'),
            EventKind.taken,
            occurrenceKey: key(item('metformin')),
          ),
        "Today's list",
      ),
      'welcome': (
        () => stateAt(12, 0)
          ..events = [
            fixtureClock.stamp(
              id: 'old',
              at: tz.TZDateTime(fixtureClock.loc.zone, 2026, 12, 11, 15),
              ref: item('quran'),
              kind: EventKind.done,
            ),
          ],
        'New day.',
      ),
    };
    for (final MapEntry(key: name, value: (make, title)) in cases.entries) {
      for (final lang in Lang.values) {
        testWidgets('$name (${lang.name})', (tester) async {
          await pump(tester, make(), lang: lang, scale: 2);
          if (lang == Lang.en) expect(find.text(title), findsOneWidget);
          expectOnScreen(tester);
        });
      }
    }

    testWidgets('end', (tester) async {
      final s = stateAt(8, 5)
        ..log(
          item('metformin'),
          EventKind.taken,
          occurrenceKey: key(item('metformin')),
        );
      await pump(tester, s, scale: 2);
      await tester.tap(find.byKey(const ValueKey('later')));
      await tester.pumpAndSettle();
      expect(find.text('Done until Dhuhr · 11:48'), findsOneWidget);
      expectOnScreen(tester);
    });
  });

  testWidgets('the long Arabic name lays out in RTL at 375×812', (
    tester,
  ) async {
    for (final scale in [1.0, 2.0]) {
      final s = stateAt(8, 5)
        ..log(
          item('metformin'),
          EventKind.taken,
          occurrenceKey: key(item('metformin')),
        );
      await pump(tester, s, lang: Lang.ar, scale: scale);
      expect(
        Directionality.of(tester.element(find.byKey(card))),
        TextDirection.rtl,
      );
      expect(find.text('بقي ٤ من ٤'), findsOneWidget);
      await tester.tap(find.byKey(primary));
      await tester.pumpAndSettle();
      expect(find.text(longName), findsOneWidget);
      expect(find.text('٠ من ٣ لتر'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Arabic never shows the middle dot (it reads as ٠)', (
    tester,
  ) async {
    await pump(tester, stateAt(12, 0), lang: Lang.ar);
    expect(find.text('العمل، متوقف لصلاة الظهر'), findsOneWidget);
    final s = stateAt(8, 5)
      ..log(
        item('metformin'),
        EventKind.taken,
        occurrenceKey: key(item('metformin')),
      );
    await pump(tester, s, lang: Lang.ar);
    await tester.tap(find.byKey(const ValueKey('later')));
    await tester.pumpAndSettle();
    expect(find.text('تمّ كل شيء حتى الظهر، ١١:٤٨'), findsOneWidget);
    expect(find.textContaining('·'), findsNothing);
  });

  test('no guilt, lateness or score words in the copy', () {
    final copy = File(
      'lib/strings.dart',
    ).readAsStringSync().replaceAll(RegExp(r'//.*'), '');
    expect(
      RegExp(
        r'\b(late|overdue|missed|streak|lose|lost|points?|xp|score)\b',
        caseSensitive: false,
      ).allMatches(copy).map((m) => m[0]),
      isEmpty,
    );
  });
}

/// The top card's primary action is hit-testable inside the phone's screen.
void expectOnScreen(WidgetTester tester) {
  final f = find.byKey(primary).hitTestable();
  expect(f, findsOneWidget);
  final r = tester.getRect(f);
  expect(
    const Rect.fromLTWH(0, 0, 375, 812).intersect(r),
    r,
    reason: 'primary action at $r is off screen',
  );
}
