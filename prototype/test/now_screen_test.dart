import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:mizan_prototype/cards/card_shell.dart' show Mark;
import 'package:mizan_prototype/clay/opening.dart';
import 'package:mizan_prototype/clay/slab.dart';
import 'package:mizan_prototype/clay/sun_arc.dart';
import 'package:mizan_prototype/fixture.dart';
import 'package:mizan_prototype/now_screen.dart';
import 'package:mizan_prototype/scrubber.dart';
import 'package:mizan_prototype/strings.dart';
import 'package:mizan_prototype/tokens.dart';
import 'package:timezone/timezone.dart' as tz;

const primary = ValueKey('primary');
const card = ValueKey('card');
const longName = 'مكمل فيتامينات متعدد للصباح مع الإفطار';

/// Two parts of one line: a comma, never a middle-dot chain.
const sep = ', ';

/// The missed 08:00 dose's question (spec §6.6).
const missed = 'Did you take the 08:00 dose?';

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
    ('Readex Pro', 'readex_pro'),
    ('Reem Kufi', 'reem_kufi'),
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

/// The copied season and path JSON, as main.dart loads it from assets.
void loadContent() {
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
            jsonDecode((f as File).readAsStringSync()) as Map<String, Object?>,
          ),
        ])
          p.id: p,
  };
}

void main() {
  setUpAll(() async {
    initEngineTimeZones();
    loadContent();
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
    expect(find.text('الظهر'), findsOneWidget); // in the opening
    expect(find.text('Dhuhr'), findsOneWidget); // beside it
    expect(find.text('Open until 14:47'), findsOneWidget);
    // The commitment in its own name; the pause on a line of its own.
    expect(find.text('Work until 16:00'), findsOneWidget);
    expect(find.text('Paused for Dhuhr'), findsOneWidget);
    // An obligatory prayer has no Skip or Snooze (Q10).
    expect(find.text('Skip today'), findsNothing);
    expect(find.text('Snooze'), findsNothing);
    expect(find.text('See the whole day'), findsOneWidget);

    await tester.fling(find.byKey(card), const Offset(0, -500), 2500);
    await tester.pumpAndSettle();
    expect(s.events.last.kind, EventKind.done);
    expect(s.events.last.ref, prayer(PrayerId.dhuhr));
    expect(s.events.last.occurrenceKey, key(prayer(PrayerId.dhuhr)));
    expect(haptics, hasLength(1));
    expect(find.text('Dhuhr'), findsNothing);
    expect(find.text(missed), findsOneWidget); // now on its own
    expect(find.byKey(beneathKey), findsNothing);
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
    // No fly-off and no writing in: a plain crossfade, over at once.
    await tester.pump(const Duration(milliseconds: 50));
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
    expect(find.text(missed), findsOneWidget);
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
    expect(find.text('Work until 16:00'), findsOneWidget);
    await tester.tap(find.byKey(primary)); // Taken
    await tester.pumpAndSettle();
    expect(find.text("Today's list"), findsOneWidget);
    expect(find.text('5 of 5 left'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('later')));
    await tester.pumpAndSettle();
    expect(find.text('Done until Dhuhr'), findsOneWidget);
    expect(find.text('Then: Dhuhr at 11:48'), findsOneWidget);
    expect(find.text("Today's list, 5 left"), findsOneWidget);
    final before = List.of(s.events);
    await tester.fling(find.byKey(card), const Offset(0, -500), 2500);
    await tester.pumpAndSettle();
    expect(s.events, before);
    expect(find.text('Done until Dhuhr'), findsOneWidget);

    // Today's list stays reachable from the end card.
    await tester.tap(find.byKey(primary));
    await tester.pumpAndSettle();
    expect(find.text('5 of 5 left'), findsOneWidget);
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
    expect(find.text('0 of 3 L'), findsOneWidget);

    await tester.tap(find.text('+250 ml'));
    await tester.pumpAndSettle();
    expect(s.events.last.kind, EventKind.amountAdded);
    expect(s.events.last.ref, item('water'));
    expect(s.events.last.amount, 0.25);
    expect(find.text('0.25 of 3 L'), findsOneWidget);

    await tester.tap(find.text('Creatine'));
    await tester.pumpAndSettle();
    expect(s.events.last.kind, EventKind.done);
    expect(s.events.last.ref, item('creatine'));
    expect(find.text('4 of 5 left'), findsOneWidget);
  });

  testWidgets('welcome back: after the open prayer, warm, dismissible', (
    tester,
  ) async {
    final s = stateAt(12, 0)..events = fixtureAwayEvents();
    await pump(tester, s);
    // Nothing ranks above prayer: Dhuhr first, the welcome behind it.
    expect(find.text('Dhuhr'), findsOneWidget);
    expect(find.text('New day.'), findsNothing);
    await tester.fling(find.byKey(card), const Offset(0, -500), 2500);
    await tester.pumpAndSettle();
    expect(s.events.last.ref, prayer(PrayerId.dhuhr));
    expect(find.text('New day.'), findsOneWidget);
    expect(find.text('Bismillah.'), findsOneWidget);
    await tester.tap(find.byKey(primary));
    await tester.pumpAndSettle();
    expect(find.text('New day.'), findsNothing);
    expect(find.text(missed), findsOneWidget);
  });

  testWidgets('welcome back with no prayer open: the welcome comes first', (
    tester,
  ) async {
    await pump(tester, stateAt(10, 30)..events = fixtureAwayEvents());
    expect(find.text('New day.'), findsOneWidget);
  });

  testWidgets('08:40: an unanswered dose turns passive, still three answers', (
    tester,
  ) async {
    final s = stateAt(8, 5);
    await pump(tester, s);
    final accent = MizanTokens.defaults().light.accent;
    final strong = find.descendant(
      of: find.byKey(card),
      matching: find.byWidgetPredicate((w) => w is Slab && w.fill == accent),
    );
    expect(strong, findsOneWidget); // active: Taken is the accent slab
    expect(
      find.descendant(of: strong, matching: find.text('Taken')),
      findsOneWidget,
    );
    expect(find.text(missed), findsNothing);

    s.setTime(at(8, 40)); // past the 30-minute follow-up
    await tester.pumpAndSettle();
    expect(find.text(missed), findsOneWidget);
    expect(find.text('Metformin'), findsOneWidget);
    expect(find.text('500 mg'), findsOneWidget);
    expect(strong, findsNothing); // quiet: no accent, nothing pressed on
    for (final label in ['Taken', 'Not taken', 'Not sure']) {
      expect(find.widgetWithText(Slab, label), findsOneWidget, reason: label);
    }
    final before = List.of(s.events);
    await tester.fling(find.byKey(card), const Offset(0, -500), 2500);
    await tester.pumpAndSettle();
    expect(s.events, before); // still no swipe
    await tester.tap(find.byKey(primary));
    await tester.pumpAndSettle();
    expect(s.events.last.kind, EventKind.taken);
    expect(s.events.last.occurrenceKey, key(item('metformin')));
  });

  testWidgets('the passive dose card in Arabic says the time in its question', (
    tester,
  ) async {
    await pump(tester, stateAt(10, 30), lang: Lang.ar);
    expect(find.text('هل أخذت جرعة الساعة ٨:٠٠؟'), findsOneWidget);
    expect(find.text('ميتفورمين'), findsOneWidget);
    expect(find.text('٥٠٠ ملغ'), findsOneWidget);
    for (final label in ['أخذتها', 'لم آخذها', 'لا أذكر']) {
      expect(find.widgetWithText(Slab, label), findsOneWidget, reason: label);
    }
    expect(find.textContaining('·'), findsNothing);
  });

  testWidgets('the Then line: one fact; the list on a line of its own', (
    tester,
  ) async {
    String then() => tester
        .widget<Text>(
          find.descendant(of: find.byKey(nextKey), matching: find.byType(Text)),
        )
        .data!;
    String list() => tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(listLineKey),
            matching: find.byType(Text),
          ),
        )
        .data!;
    final s = stateAt(12, 0);
    await pump(tester, s);
    // The dose is already beneath the opening: the next prayer instead.
    expect(then(), 'Then: Asr at 14:47');
    expect(list(), "Today's list, 5 left");

    // A card still to come shows its own time (the Doctor at 16:30).
    final t = stateAt(15, 45)..log(prayer(PrayerId.asr), EventKind.done);
    await pump(tester, t);
    expect(find.text(missed), findsOneWidget);
    expect(then(), 'Then: Doctor at 16:30');

    final e = stateAt(8, 5);
    await pump(tester, e);
    await tester.tap(find.byKey(primary)); // Taken
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('later')));
    await tester.pumpAndSettle();
    expect(then(), 'Then: Dhuhr at 11:48');

    await pump(tester, stateAt(12, 0), lang: Lang.ar);
    expect(then(), 'بعدها: العصر الساعة ١٤:٤٧');
    expect(list(), 'قائمة اليوم، بقي ٥');
  });

  testWidgets("a fully ticked Today's list is gone; the end card follows", (
    tester,
  ) async {
    final s = stateAt(8, 5)
      ..log(
        item('metformin'),
        EventKind.taken,
        occurrenceKey: key(item('metformin')),
      );
    final list = s.queue.todaysList;
    for (final e in [...list.intake, ...list.tasks]) {
      s.log(
        e.ref,
        e.target == null ? EventKind.done : EventKind.amountAdded,
        occurrenceKey: e.occurrenceKey,
        amount: e.target,
      );
    }
    await pump(tester, s);
    expect(find.text("Today's list"), findsNothing);
    expect(find.text('Done until Dhuhr'), findsOneWidget);
    expect(find.byKey(listLineKey), findsNothing);
  });

  testWidgets('water at its target shows the done mark, not a full ring', (
    tester,
  ) async {
    final s = stateAt(8, 5)
      ..log(
        item('metformin'),
        EventKind.taken,
        occurrenceKey: key(item('metformin')),
      )
      ..log(
        item('water'),
        EventKind.amountAdded,
        occurrenceKey: key(item('water')),
        amount: 3,
      );
    await pump(tester, s);
    await tester.tap(find.byKey(primary)); // open the list
    await tester.pumpAndSettle();
    expect(find.text('3 of 3 L'), findsOneWidget);
    expect(find.text('+250 ml'), findsNothing); // no more to add
    expect(
      find.byWidgetPredicate((w) => w is Mark && w.glyph == Glyph.tick),
      findsOneWidget,
    );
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
        () => stateAt(10, 30)..events = fixtureAwayEvents(),
        'New day.',
      ),
      'missed dose': (() => stateAt(10, 30), missed),
      'prayer with a dose beneath': (
        () => stateAt(20, 5)
          ..log(
            item('metformin'),
            EventKind.taken,
            occurrenceKey: key(item('metformin')),
          ),
        'Isha',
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
      expect(find.text('Done until Dhuhr'), findsOneWidget);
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
      expect(find.text('بقي ٥ من ٥'), findsOneWidget);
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
    expect(find.text('العمل حتى ١٦:٠٠'), findsOneWidget);
    expect(find.text('متوقف لصلاة الظهر'), findsOneWidget);
    final s = stateAt(8, 5)
      ..log(
        item('metformin'),
        EventKind.taken,
        occurrenceKey: key(item('metformin')),
      );
    await pump(tester, s, lang: Lang.ar);
    await tester.tap(find.byKey(const ValueKey('later')));
    await tester.pumpAndSettle();
    expect(find.text('تمّ كل شيء حتى الظهر'), findsOneWidget);
    expect(find.text('بعدها: الظهر الساعة ١١:٤٨'), findsOneWidget);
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

  test('no middle-dot chains, in either language or digits', () {
    final t = at(11, 48);
    for (final s in [
      const S(Lang.en),
      const S(Lang.en, arabicDigits: true),
      const S(Lang.ar),
      const S(Lang.ar, arabicDigits: false),
    ]) {
      for (final line in [
        s.doneUntil(PrayerId.dhuhr),
        s.atAxiom('Work', t),
        s.pausedFor(PrayerId.dhuhr),
        s.thenLine('Metformin', t),
        s.listLeft(4),
        s.join('After Asr', 'until Maghrib'),
        s.forMinutes(s.hm(t), 45),
        s.asrChosenEnds,
        s.missedDose(at(8, 0)),
      ]) {
        expect(line, isNot(contains('·')), reason: line);
      }
    }
    expect(const S(Lang.ar).join('أ', 'ب'), 'أ، ب');
    expect(const S(Lang.en).missedDose(at(8, 0)), missed);
    expect(const S(Lang.ar).missedDose(at(8, 0)), 'هل أخذت جرعة الساعة ٨:٠٠؟');
  });

  /// The 20:00 dose has just come due under Isha; the morning one answered.
  ScrubberState isha() => stateAt(20, 5)
    ..log(
      item('metformin'),
      EventKind.taken,
      occurrenceKey: key(item('metformin')),
    );

  /// Slabs filled with the accent, light theme.
  Finder accentSlabs() => find.byWidgetPredicate(
    (w) => w is Slab && w.fill == MizanTokens.defaults().light.accent,
  );

  testWidgets('20:05: the dose due now is written beneath the open prayer', (
    tester,
  ) async {
    final s = isha();
    expect(s.queue.cards.take(2).map((c) => (c.level, c.occurrenceKey)), [
      (Ladder.prayer, key(prayer(PrayerId.isha))),
      (Ladder.criticalIntake, key(item('metformin'), 1)),
    ]);
    await pump(tester, s);
    final below = find.byKey(beneathKey);
    // Prayer first and largest; the dose under it, never in its place.
    expect(find.text('Isha'), findsOneWidget);
    expect(below, findsOneWidget);
    final opening = tester.getRect(find.byKey(skyKey));
    final head = tester.getRect(below);
    final dose = head.expandToInclude(tester.getRect(find.text('Not sure')));
    expect(head.top, greaterThan(opening.bottom));
    expect(head.top, greaterThan(tester.getRect(find.byKey(primary)).bottom));
    expect(opening.height, greaterThan(dose.height));
    expect(
      find.descendant(of: below, matching: find.text('Metformin')),
      findsOneWidget,
    );
    expect(find.text('500 mg at 20:00').hitTestable(), findsOneWidget);
    expect(find.text('Open until 23:06').hitTestable(), findsOneWidget);
    // Fully usable there: its own three slabs.
    final taken = find.text('Taken');
    for (final label in ['Taken', 'Skipped', 'Not sure']) {
      expect(find.text(label).hitTestable(), findsOneWidget, reason: label);
    }
    // The Then line does not repeat it.
    expect(find.text('Then: Metformin'), findsNothing);

    await tester.tap(taken);
    await tester.pumpAndSettle();
    expect(s.events.last.kind, EventKind.taken);
    expect(s.events.last.occurrenceKey, key(item('metformin'), 1));
    // Isha is still open, still first.
    expect(find.text('Isha'), findsOneWidget);
    expect(below, findsNothing);
  });

  testWidgets('prayer first: Prayed is the one accent, the dose beneath is '
      'plain with Taken first', (tester) async {
    await pump(tester, isha());
    expect(accentSlabs(), findsOneWidget);
    expect(
      find.descendant(of: accentSlabs(), matching: find.text('Prayed')),
      findsOneWidget,
    );
    final taken = tester.getRect(find.text('Taken'));
    final skipped = tester.getRect(find.text('Skipped'));
    expect(
      Directionality.of(tester.element(find.text('Taken'))) == TextDirection.ltr
          ? taken.left < skipped.left
          : taken.left > skipped.left,
      isTrue,
    );
    // On its own, the critical card's Taken is still the accent.
    await pump(tester, stateAt(8, 5));
    expect(
      find.descendant(of: accentSlabs(), matching: find.text('Taken')),
      findsOneWidget,
    );
  });

  for (final (name, make) in [
    ('Isha at 20:05', isha),
    ('Dhuhr at 12:00, at work', () => stateAt(12, 0)),
  ]) {
    for (final lang in Lang.values) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('$name: the dose beneath is never hidden '
            '(${lang.name}, ${scale}x)', (tester) async {
          await pump(tester, make(), lang: lang, scale: scale);
          final taken = lang == Lang.en ? 'Taken' : 'أخذتها';
          final f = find.text(taken).hitTestable();
          expect(f, findsOneWidget);
          final screen = const Rect.fromLTWH(0, 0, 375, 812);
          expect(screen.intersect(tester.getRect(f)), tester.getRect(f));
          // Its name too, and Prayed above it, all at once.
          expect(find.byKey(beneathKey).hitTestable(), findsOneWidget);
          final prayed = find.byKey(primary).hitTestable();
          expect(prayed, findsOneWidget);
          expect(
            find.descendant(
              of: prayed,
              matching: find.text(lang == Lang.en ? 'Prayed' : 'صلّيت'),
            ),
            findsOneWidget,
          );
          expectOnScreen(tester);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('the prayer name keeps a margin inside its opening', (
    tester,
  ) async {
    for (final lang in Lang.values) {
      for (final scale in [1.0, 2.0]) {
        await pump(tester, isha(), lang: lang, scale: scale);
        final sky = tester.getRect(find.byKey(skyKey));
        final name = tester.getRect(find.text('العشاء'));
        final why = '${lang.name} ${scale}x: $name in $sky';
        expect(name.left, greaterThan(sky.left + sky.width * .1), reason: why);
        expect(name.right, lessThan(sky.right - sky.width * .1), reason: why);
        expect(name.top, greaterThanOrEqualTo(sky.top), reason: why);
        expect(name.bottom, lessThanOrEqualTo(sky.bottom), reason: why);
        if (lang == Lang.en) {
          // Beside it, the English name on one line, inside the wall.
          expect(tester.widget<Text>(find.text('Isha')).maxLines, 1);
          final head = tester.getRect(find.byKey(headKey));
          final english = tester.getRect(find.text('Isha'));
          expect(head.intersect(english), english, reason: why);
        } else {
          // Nothing beside it in Arabic: the opening takes the width.
          expect(sky.width, tester.getRect(find.byKey(headKey)).width);
        }
      }
    }
  });

  testWidgets('a swipe on the dose beneath never logs Prayed; it still '
      'answers while the opening closes', (tester) async {
    final s = isha();
    await pump(tester, s);
    final before = List.of(s.events);
    await tester.fling(find.byKey(beneathKey), const Offset(0, -500), 2500);
    await tester.pumpAndSettle();
    expect(s.events, before);
    expect(find.text('Isha'), findsOneWidget);

    await tester.tap(find.byKey(primary)); // Prayed: the plaster starts
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Isha'), findsOneWidget);
    await tester.tap(find.text('Taken'));
    await tester.pump();
    expect(s.events.last.kind, EventKind.taken);
    expect(s.events.last.occurrenceKey, key(item('metformin'), 1));
    await tester.pumpAndSettle();
    expect(
      s.events.map((e) => (e.kind, e.ref)),
      containsAll([
        (EventKind.taken, item('metformin')),
        (EventKind.done, prayer(PrayerId.isha)),
      ]),
    );
  });

  testWidgets('every dose due goes beneath the prayer, not only the first', (
    tester,
  ) async {
    // The 08:00 dose never answered, and the 20:00 one now due.
    final s = stateAt(20, 5);
    await pump(tester, s);
    expect(find.byKey(beneathKey), findsNWidgets(2));
    expect(find.text('Taken'), findsNWidgets(2));
    expect(find.textContaining('Metformin'), findsNWidgets(2));
    expect(find.textContaining('Then: Metformin'), findsNothing);
  });

  testWidgets('a dose not yet due stays off the prayer; a timed habit never '
      'goes beneath it', (tester) async {
    // At 12:00 the 08:00 dose is due (missed): beneath Dhuhr.
    await pump(tester, stateAt(12, 0));
    expect(find.byKey(beneathKey), findsOneWidget);
    expect(find.text(missed).hitTestable(), findsOneWidget);
    expect(find.text('Open until 14:47').hitTestable(), findsOneWidget);
    // Once it is answered, Dhuhr stands alone.
    final s = stateAt(12, 0)
      ..log(
        item('metformin'),
        EventKind.taken,
        occurrenceKey: key(item('metformin')),
      );
    await pump(tester, s);
    expect(find.byKey(beneathKey), findsNothing);
  });

  group("a prayer's chosen time", () {
    const en = S(Lang.en), ar = S(Lang.ar);

    for (final p in [PrayerId.isha, PrayerId.asr]) {
      testWidgets('${p.name}: open until its chosen end, then neutral', (
        tester,
      ) async {
        final day = fixtureClock.prayerDay(fixtureDay);
        final end = p == PrayerId.isha ? day.midnight : day.asrChosenEnd!;
        final before = ScrubberState()
          ..setTime(end.subtract(const Duration(minutes: 10)));
        expect(before.queue.cards.first.ref, prayer(p));
        await pump(tester, before);
        expect(find.text(en.openUntil(end)).hitTestable(), findsOneWidget);
        expect(find.text(en.prayItNow), findsNothing);

        // Past it the prayer is still owed: no time, no "Open until".
        for (final (lang, s) in [(Lang.en, en), (Lang.ar, ar)]) {
          final after = ScrubberState()
            ..setTime(end.add(const Duration(minutes: 10)));
          expect(after.queue.cards.first.ref, prayer(p));
          await pump(tester, after, lang: lang);
          expect(find.text(s.prayItNow).hitTestable(), findsOneWidget);
          expect(find.textContaining(s.openUntil(end)), findsNothing);
          expect(find.textContaining(s.hm(end)), findsNothing);
          expect(find.byKey(primary).hitTestable(), findsOneWidget);
        }
        expect(ar.prayItNow, 'صلِّها الآن');
      });
    }
  });

  testWidgets("a traveller's shortened prayer reads 2 rak'ahs", (tester) async {
    ScrubberState travelling() => stateAt(12, 0)
      ..events = [
        ...fixtureSeedEvents(),
        fixtureClock.stamp(
          id: 'trip',
          at: at(5, 30),
          ref: const ItemRef.none(),
          kind: EventKind.stateStarted,
          payload: const {'type': 'travelling', 'travelMode': 'staying'},
        ),
      ];
    expect(travelling().queue.cards.first.shortened, isTrue);
    await pump(tester, travelling());
    expect(find.text("2 rak'ahs").hitTestable(), findsOneWidget);
    await pump(tester, travelling(), lang: Lang.ar);
    expect(find.text('ركعتان').hitTestable(), findsOneWidget);
    // At home, nothing is shortened.
    await pump(tester, stateAt(12, 0));
    expect(find.text("2 rak'ahs"), findsNothing);
  });

  testWidgets('a season card shows its note when it has one', (tester) async {
    addTearDown(loadContent);
    fixtureSeasons = SeasonPack.fromJsonList([
      for (final f in Directory('assets/content/seasons').listSync())
        if (f.path.endsWith('.json'))
          for (final j in jsonDecode((f as File).readAsStringSync()) as List)
            {
              ...(j as Map).cast<String, Object?>(),
              if (j['id'] == 'fast_monday')
                'body': const {'en': 'A note.', 'ar': 'ملاحظة.'},
            },
    ]);
    ScrubberState dawn() =>
        stateAt(5, 30)..log(prayer(PrayerId.fajr), EventKind.done);
    await pump(tester, dawn());
    expect(find.text('Fast Monday'), findsOneWidget);
    expect(find.text('A note.'), findsOneWidget);
    await pump(tester, dawn(), lang: Lang.ar);
    expect(find.text('ملاحظة.'), findsOneWidget);
  });

  testWidgets('the Prayed slab does what the swipe does', (tester) async {
    final swiped = stateAt(12, 0), tapped = stateAt(12, 0);
    await pump(tester, swiped);
    await tester.fling(find.byKey(card), const Offset(0, -500), 2500);
    await tester.pumpAndSettle();
    await pump(tester, tapped);
    expect(
      find.descendant(of: find.byKey(primary), matching: find.text('Prayed')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(primary));
    await tester.pumpAndSettle();
    for (final s in [swiped, tapped]) {
      expect(s.events.last.kind, EventKind.done);
      expect(s.events.last.ref, prayer(PrayerId.dhuhr));
      expect(s.events.last.occurrenceKey, key(prayer(PrayerId.dhuhr)));
    }
    expect(haptics, hasLength(1));
    expect(find.text('Dhuhr'), findsNothing);
    // One action: a second tap mid-close logs nothing more.
    final again = stateAt(12, 0);
    await pump(tester, again);
    final before = again.events.length;
    await tester.tap(find.byKey(primary));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byKey(primary), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(again.events, hasLength(before + 1));
  });

  testWidgets('Prayed: the sky brightens, plaster closes the opening, and '
      'it stays closed as the next item is written in', (tester) async {
    final s = stateAt(12, 0);
    await pump(tester, s);
    double close() =>
        tester.widget<PrayerOpening>(find.byType(PrayerOpening)).close;
    await tester.tap(find.byKey(primary));
    await tester.pump(); // the moment's first frame
    await tester.pump(const Duration(milliseconds: 600));
    expect(close(), inExclusiveRange(0, 1)); // plaster rising
    expect(s.events.last.ref, isNot(prayer(PrayerId.dhuhr)));
    await tester.pump(const Duration(milliseconds: 400)); // logged
    expect(s.events.last.ref, prayer(PrayerId.dhuhr));
    // The prayer on its way out is still plastered over, never reopened.
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      if (find.byType(PrayerOpening).evaluate().isEmpty) break;
      expect(close(), 1);
    }
    await tester.pumpAndSettle();
    expect(find.byType(PrayerOpening), findsNothing);
    expect(find.text(missed), findsOneWidget);
  });

  testWidgets('the Done slab does what the swipe does', (tester) async {
    ScrubberState habit() => stateAt(16, 5)
      ..log(prayer(PrayerId.asr), EventKind.done)
      ..log(
        item('metformin'),
        EventKind.taken,
        occurrenceKey: key(item('metformin')),
      )
      ..log(item('doctor'), EventKind.done, occurrenceKey: key(item('doctor')));
    final swiped = habit(), tapped = habit();
    await pump(tester, swiped);
    await tester.fling(find.byKey(card), const Offset(0, -500), 2500);
    await tester.pumpAndSettle();
    await pump(tester, tapped);
    expect(find.text('Quran wird'), findsOneWidget);
    await tester.tap(find.widgetWithText(Slab, 'Done'));
    await tester.pumpAndSettle();
    for (final s in [swiped, tapped]) {
      expect(s.events.last.kind, EventKind.done);
      expect(s.events.last.ref, item('quran'));
      expect(s.events.last.occurrenceKey, key(item('quran')));
    }
    expect(find.text('Quran wird'), findsNothing);
  });

  testWidgets('the sun on its arc scrubs the clock, by drag, tap and step', (
    tester,
  ) async {
    final s = stateAt(12, 0);
    await pump(tester, s);
    final arc = find.byType(SunArc);
    final r = tester.getRect(arc);
    final w = s.window;

    // A drag to the far end of the day.
    await tester.dragFrom(r.center, Offset(r.width, 0));
    await tester.pumpAndSettle();
    expect(s.now, w.end.subtract(const Duration(minutes: 1)));

    // A tap a quarter of the way along.
    await tester.tapAt(Offset(r.left + 7 + (r.width - 14) / 4, r.center.dy));
    await tester.pumpAndSettle();
    final quarter = w.start.add(w.end.difference(w.start) ~/ 4);
    expect(s.now.difference(quarter).inMinutes.abs(), lessThan(10));

    // A screen reader steps it like a slider: 15 minutes a step.
    final before = s.now;
    final semantics = tester
        .widget<Semantics>(
          find.descendant(
            of: arc,
            matching: find.byWidgetPredicate(
              (w) => w is Semantics && w.properties.slider == true,
            ),
          ),
        )
        .properties;
    expect(semantics.value, const S(Lang.en).hm(before));
    semantics.onIncrease!();
    await tester.pumpAndSettle();
    expect(s.now, before.add(const Duration(minutes: 15)));

    // Right to left, the day starts at the right.
    await pump(tester, s, lang: Lang.ar);
    final ar = tester.getRect(find.byType(SunArc));
    await tester.tapAt(Offset(ar.right - 2, ar.center.dy));
    await tester.pumpAndSettle();
    expect(s.now, w.start);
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
