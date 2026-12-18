import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/day_context_loader.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/app/ui_providers.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/enrollment_repository.dart';
import 'package:mizan/data/repos/event_log.dart';
import 'package:mizan/data/repos/item_repository.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/design/clay/opening.dart';
import 'package:mizan/design/clay/slab.dart';
import 'package:mizan/design/tokens.dart';
import 'package:mizan/l10n/app_localizations.dart';
import 'package:mizan/ui/app.dart';
import 'package:mizan/ui/day/day_screen.dart';
import 'package:mizan/ui/editor/item_editor.dart';
import 'package:mizan/ui/menu_screen.dart';
import 'package:mizan/ui/now/now_screen.dart';
import 'package:mizan/ui/now/status_line.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../fakes.dart' show FakeWidgetPlatform;

// The owner's Riyadh day (the prototype's fixture), Umm al-Qura: Fajr
// 05:06, sunrise 06:29, Dhuhr 11:48, Asr 14:47 (chosen end 15:30), Maghrib
// 17:06, Isha 18:36 (chosen end 23:06).
const day = CivilDate(2026, 12, 14); // Monday
const from = CivilDate(2026, 12, 1);
const riyadh = GeoLocation(24.7136, 46.6753, 'Asia/Riyadh');
final umm = PrayerSettings.defaults(method: CalcMethod.ummAlQura);

/// Lazy, so a group body may build events as it declares its tests.
final clock = () {
  initEngineTimeZones();
  return DayClock(riyadh, umm);
}();

/// The missed 08:00 dose's question (spec §6.6).
const missed = 'Did you take the 08:00 dose?';

tz.TZDateTime at(int h, int m, {int y = 2026, int mo = 12, int d = 14}) =>
    tz.TZDateTime(clock.loc.zone, y, mo, d, h, m);
String key(ItemRef ref, [int i = 0, CivilDate on = day]) =>
    occurrenceKey(ref, on, i);
ItemRef item(String id) => ItemRef.item(id);
ItemRef prayer(PrayerId p) => ItemRef.prayer(p);

var _ids = 0;
LogEvent ev(
  tz.TZDateTime at,
  ItemRef ref,
  EventKind kind, {
  String? key,
  double? amount,
  Map<String, Object?> payload = const {},
}) => clock.stamp(
  id: 'e${_ids++}',
  at: at,
  ref: ref,
  kind: kind,
  occurrenceKey: key,
  amount: amount,
  payload: payload,
);

LogEvent prayed(PrayerId p, tz.TZDateTime t, {CivilDate on = day}) =>
    ev(t, prayer(p), EventKind.done, key: key(prayer(p), 0, on));
LogEvent took(String id, int i, tz.TZDateTime t) =>
    ev(t, item(id), EventKind.taken, key: key(item(id), i));

Item makeItem(
  String id,
  String name,
  ItemKind kind,
  List<Timing> timings, {
  RepeatRule repeat = const DailyRepeat(),
  HabitClass? habitClass,
}) => Item(
  id: id,
  kind: kind,
  name: name,
  timings: timings,
  repeat: repeat,
  startDate: from,
  habitClass: habitClass ?? (kind == ItemKind.habit ? HabitClass.life : null),
);

const anytimeDay = [AnytimeTiming(AnytimePeriod.day)];

List<Item> fixture() => [
  makeItem('work', 'Work', ItemKind.axiom, const [
    WindowTiming(ClockRef(7, 0), ClockRef(16, 0)),
  ], repeat: const WeekdaysRepeat({1, 2, 3, 4})),
  makeItem('metformin', 'Metformin', ItemKind.intake, const [
    FixedTiming(ClockRef(8, 0)),
    FixedTiming(ClockRef(20, 0)),
  ]).copyWith(critical: true, details: const {'dose': 500, 'doseUnit': 'mg'}),
  makeItem('vitamin_d', 'Vitamin D', ItemKind.intake, const [
    WindowTiming(ClockRef(8, 0), ClockRef(11, 0)),
  ]),
  makeItem('creatine', 'Creatine', ItemKind.intake, anytimeDay),
  makeItem('water', 'Water', ItemKind.intake, anytimeDay).copyWith(
    amountType: AmountType.measure,
    unit: 'L',
    target: 3,
    quickAdds: const [0.25, 0.5],
  ),
  makeItem('protein', 'Protein shake', ItemKind.intake, const [
    AfterEventTiming(ItemDoneAnchor('gym')),
  ]),
  makeItem('gym', 'Gym', ItemKind.habit, const [
    AfterEventTiming(AxiomEndAnchor('work')),
  ]),
  makeItem(
    'quran',
    'Quran wird',
    ItemKind.habit,
    const [AfterEventTiming(PrayerStartAnchor(PrayerId.asr))],
    habitClass: HabitClass.worshipVoluntary,
  ).copyWith(tags: {kTagQuran}, details: const {'pathId': 'quran_wird'}),
  makeItem('qiyam', 'Qiyam', ItemKind.habit, const [
    AfterEventTiming(PrayerStartAnchor(PrayerId.isha)),
  ], habitClass: HabitClass.worshipVoluntary).copyWith(tags: {kTagNight}),
  makeItem(
    'doctor',
    'Doctor',
    ItemKind.task,
    const [FixedTiming(ClockRef(16, 30), duration: Duration(minutes: 45))],
    repeat: const OnceRepeat(day),
  ).copyWith(reminderLead: const Duration(hours: 1)),
  makeItem(
    'passport',
    'Renew passport',
    ItemKind.task,
    anytimeDay,
    repeat: const OnceRepeat(day),
  ),
];

/// At the start of the day: a week of Quran pages (14: step 3 of 4 of One
/// juz), last night's dose and Qiyam, the passport picked.
List<LogEvent> seed() => [
  for (final (i, pages) in [2, 2, 3, 2, 2, 3].indexed)
    ev(
      at(15, 0, d: 8 + i),
      item('quran'),
      EventKind.done,
      key: key(item('quran'), 0, CivilDate(2026, 12, 8 + i)),
      amount: pages.toDouble(),
    ),
  ev(
    at(20, 2, d: 13),
    item('metformin'),
    EventKind.taken,
    key: key(item('metformin'), 1, const CivilDate(2026, 12, 13)),
  ),
  ev(
    at(21, 0, d: 13),
    item('qiyam'),
    EventKind.done,
    key: key(item('qiyam'), 0, const CivilDate(2026, 12, 13)),
  ),
  ev(at(6, 0), item('passport'), EventKind.taskPicked),
];

final quranOnPath = {
  'quran': const PathEnrollment(
    itemId: 'quran',
    pathId: 'quran_wird',
    contentVersion: 1,
    floor: 1,
    startedOn: CivilDate(2026, 12, 8),
  ),
};

late ContentBundle content;

/// The content without season cards: on Monday 14 December "Fast Monday"
/// is on the wall all day, and "Intend to fast Monday" the night before.
ContentBundle get noSeasons => ContentBundle(
  seasons: const SeasonPack([]),
  paths: content.paths,
  presets: content.presets,
  copy: content.copy,
);
late MizanDatabase db;
late FakeClock fake;

final _en = RegExp(
  r'\b(late|overdue|missed|streak|lose|lost|points?|xp|score)\b',
  caseSensitive: false,
);
// Whole Arabic words (no letter on either side), with the clitics و ف
// ب ل and ال: late, lateness, missed, streak, points. Diacritics are
// dropped first, so تأخّر is تأخر.
final _ar = RegExp(
  '(?<![ء-ي])(?:[وفبل])?(?:ال)?'
  '(متأخر[ةا]?|تأخر|تأخير|فات(?:ت|ك|تك)?|فائتة?|سلسلة|سلسلت(?:ك|ي|ه|ها)?|نقاط|نقطة)'
  '(?![ء-ي])',
);
String _plain(String s) => s.replaceAll(RegExp('[\u064B-\u0652\u0670]'), '');

/// A lateness, guilt, loss or score word, in English or Arabic.
bool badCopy(String s) => _en.hasMatch(s) || _ar.hasMatch(_plain(s));

/// Slabs filled with the accent, light theme.
Finder accentSlabs() => find.byWidgetPredicate(
  (w) => w is Slab && w.fill == MizanTokens.defaults().light.accent,
);

String textOf(WidgetTester tester, Key k) => tester
    .widget<Text>(
      find.descendant(of: find.byKey(k), matching: find.byType(Text)),
    )
    .data!;

/// [testWidgets], unmounting the app at the end: the database's streams
/// close on a zero timer, which must run before the binding checks.
void testNow(String description, Future<void> Function(WidgetTester) body) =>
    testWidgets(description, (tester) async {
      await body(tester);
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 1));
    });

/// The real content and, unless not [fonts], the bundled fonts, once per
/// test file. Without them text is set in the test font, a solid box a
/// glyph.
Future<void> loadContentAndFonts({bool fonts = true}) async {
  // A fresh database per pump, on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  content = await ContentBundle.load(rootBundle);
  if (!fonts) return;
  for (final (family, dir) in [
    ('Reem Kufi', 'reem_kufi'),
    ('Readex Pro', 'readex_pro'),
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

/// Lets the database answer and the providers rebuild.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();
  }
}

/// The app, onboarded in Riyadh, at [now] on a [size] phone: a fresh
/// in-memory database holding [items] (the fixture), [events] (the
/// seed) and [enrollments] (Quran on its path).
Future<void> pump(
  WidgetTester tester,
  tz.TZDateTime now, {
  List<Item>? items,
  List<LogEvent>? events,
  Map<String, PathEnrollment>? enrollments,
  String lang = 'en',
  bool arabicDigits = false,
  double scale = 1,
  Size size = const Size(375, 812),
  FakeViewPadding padding = const FakeViewPadding(top: 47, bottom: 34),
  PrayerSettings? settings,
  ContentBundle? bundle,
  AsyncValue<ContentBundle>? contentValue,
  List<Override> extra = const [],
  CivilDate? firstDay,
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = padding;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  db = MizanDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  fake = FakeClock(now);
  await tester.runAsync(() async {
    final repo = ItemRepository(db);
    for (final i in items ?? fixture()) {
      await repo.create(i, i.startDate);
    }
    await EventLog(db).appendAll(events ?? seed());
    for (final e in (enrollments ?? quranOnPath).values) {
      await EnrollmentRepository(db).enroll(e);
    }
    final s = SettingsRepository(db);
    await s.saveLocation(riyadh);
    await s.savePrayerSettings(settings ?? umm);
    await s.saveLanguageCode(lang);
    await s.saveArabicDigits(arabicDigits);
    await s.setOnboardingDone(today: firstDay);
  });
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        databaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(fake),
        contentProvider.overrideWithValue(
          contentValue ?? AsyncData(bundle ?? content),
        ),
        widgetPlatformProvider.overrideWithValue(FakeWidgetPlatform()),
        ...extra,
      ],
      child: const MizanApp(),
    ),
  );
  await settle(tester);
}

/// Lets a tap's write land without running out the moment it starts: no
/// time passes.
Future<void> land(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
  }
}

Future<List<LogEvent>> logged(WidgetTester tester) async =>
    (await tester.runAsync(() => EventLog(db).all()))!;
Future<LogEvent> last(WidgetTester tester) async => (await logged(tester)).last;

/// The scroll of the wall below the status line.
ScrollPosition wall(WidgetTester tester) => tester
    .state<ScrollableState>(
      find.descendant(
        of: find.byKey(wallKey),
        matching: find.byType(Scrollable),
      ),
    )
    .position;

Future<void> moveTo(WidgetTester tester, tz.TZDateTime t) async {
  fake.set(t);
  await settle(tester);
}

Future<void> fling(WidgetTester tester, Finder f) async {
  // A card with no swipe (a dose, the end) lets it fall to the wall.
  await tester.fling(f, const Offset(0, -500), 2500, warnIfMissed: false);
  await settle(tester);
}

Future<void> tap(WidgetTester tester, Finder f) async {
  await tester.tap(f);
  await settle(tester);
}

/// The head card's primary action is reachable: scrolled to if the card
/// scrolls (a prayer past 2x, REVIEW 13), then hit-testable on screen.
Future<void> expectOnScreen(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(primaryKey));
  await tester.pumpAndSettle();
  final f = find.byKey(primaryKey).hitTestable();
  expect(f, findsOneWidget);
  final r = tester.getRect(f);
  final s = tester.view.physicalSize;
  expect(
    Rect.fromLTWH(0, 0, s.width, s.height).intersect(r),
    r,
    reason: 'primary action at $r is off screen',
  );
}

void main() {
  setUpAll(loadContentAndFonts);

  group('critical card', () {
    testNow('08:05: ignores a fling, answers Taken, shows the dose and '
        'when it was last taken', (tester) async {
      await pump(tester, at(8, 5));
      expect(find.text('Metformin'), findsOneWidget);
      expect(find.text('500 mg at 08:00'), findsOneWidget);
      expect(find.text('Last taken yesterday 20:02'), findsOneWidget);

      final before = (await logged(tester)).length;
      await fling(tester, find.byKey(cardKey));
      expect(await logged(tester), hasLength(before));
      expect(find.text('Metformin'), findsOneWidget);

      await tap(tester, find.byKey(primaryKey));
      final e = await last(tester);
      expect(e.kind, EventKind.taken);
      expect(e.ref, item('metformin'));
      expect(e.occurrenceKey, key(item('metformin')));
      expect(find.text('Metformin'), findsNothing);
    });

    testNow('Skipped and Not sure log their own kinds', (tester) async {
      for (final (label, kind) in [
        ('Skipped', EventKind.doseSkipped),
        ('Not sure', EventKind.notSure),
      ]) {
        await pump(tester, at(8, 5));
        await tap(tester, find.text(label));
        final e = await last(tester);
        expect(e.kind, kind, reason: label);
        expect(e.ref, item('metformin'));
      }
    });

    testNow('08:40: unanswered past the follow-up it turns passive, '
        'still three answers', (tester) async {
      await pump(tester, at(8, 5));
      final strong = find.descendant(
        of: find.byKey(cardKey),
        matching: accentSlabs(),
      );
      expect(strong, findsOneWidget); // active: Taken is the accent slab
      expect(
        find.descendant(of: strong, matching: find.text('Taken')),
        findsOneWidget,
      );
      expect(find.text(missed), findsNothing);

      await moveTo(tester, at(8, 40));
      expect(find.text(missed), findsOneWidget);
      expect(find.text('Metformin'), findsOneWidget);
      expect(find.text('500 mg'), findsOneWidget);
      expect(strong, findsNothing); // quiet: no accent
      for (final label in ['Taken', 'Not taken', 'Not sure']) {
        expect(find.widgetWithText(Slab, label), findsOneWidget, reason: label);
      }
      final before = (await logged(tester)).length;
      await fling(tester, find.byKey(cardKey));
      expect(await logged(tester), hasLength(before)); // still no swipe
      await tap(tester, find.byKey(primaryKey));
      expect((await last(tester)).kind, EventKind.taken);
    });

    testNow('passive is measured from the dose time, not the reminder '
        'lead (plan 03 carry)', (tester) async {
      final early = makeItem('pill', 'Pill', ItemKind.intake, const [
        FixedTiming(ClockRef(8, 0)),
      ]).copyWith(critical: true, reminderLead: const Duration(minutes: 20));
      // Shown from 07:40; at 08:15 that is 35 minutes, but the dose is 15.
      await pump(tester, at(8, 15), items: [early], events: const []);
      expect(find.text('Pill'), findsOneWidget);
      expect(find.text('Did you take the 08:00 dose?'), findsNothing);
      await moveTo(tester, at(8, 31));
      expect(find.text('Did you take the 08:00 dose?'), findsOneWidget);
    });
  });

  group('prayer card', () {
    testNow('12:00: one opening, the Arabic name in it, the English '
        'beside; open until its chosen end; no Skip, Snooze or Not yet; a '
        'fling logs done', (tester) async {
      await pump(tester, at(12, 0));
      expect(find.byType(PrayerOpening), findsOneWidget);
      final arabic = tester.widget<Text>(find.text('الظهر'));
      expect(arabic.style!.fontSize, 72);
      expect(find.text('Dhuhr'), findsOneWidget);
      expect(find.text('Open until 14:47'), findsOneWidget);
      for (final none in ['Skip today', 'Snooze', 'Not yet']) {
        expect(find.text(none), findsNothing, reason: none);
      }
      expect(find.text('See the whole day'), findsOneWidget);

      await fling(tester, find.byKey(cardKey));
      final e = await last(tester);
      expect(e.kind, EventKind.done);
      expect(e.ref, prayer(PrayerId.dhuhr));
      expect(e.occurrenceKey, key(prayer(PrayerId.dhuhr)));
      expect(find.text('Dhuhr'), findsNothing);
      expect(find.text(missed), findsOneWidget); // now on its own
      expect(find.byKey(beneathKey), findsNothing);
    });

    for (final p in [PrayerId.isha, PrayerId.asr]) {
      testNow('${p.name}: open until its chosen end, then "Pray it now" '
          'with no time', (tester) async {
        final pd = clock.prayerDay(day);
        final end = p == PrayerId.isha ? pd.midnight : pd.asrChosenEnd!;
        String hm(DateTime t) =>
            '${t.hour.toString().padLeft(2, '0')}:'
            '${t.minute.toString().padLeft(2, '0')}';
        await pump(
          tester,
          end.subtract(const Duration(minutes: 10)),
          items: const [],
          events: const [],
        );
        expect(
          find.text('Open until ${hm(end)}').hitTestable(),
          findsOneWidget,
        );
        expect(find.text('Pray it now'), findsNothing);

        for (final lang in ['en', 'ar']) {
          await pump(
            tester,
            end.add(const Duration(minutes: 10)),
            items: const [],
            events: const [],
            lang: lang,
          );
          final now = lang == 'en' ? 'Pray it now' : 'صلِّها الآن';
          expect(find.text(now).hitTestable(), findsOneWidget, reason: lang);
          expect(find.textContaining(hm(end)), findsNothing, reason: lang);
          expect(find.byKey(primaryKey).hitTestable(), findsOneWidget);
        }
      });
    }

    testNow("a traveller's shortened prayer reads 2 rak'ahs; at home "
        'nothing is shortened', (tester) async {
      final trip = [
        ev(
          at(5, 30),
          const ItemRef.none(),
          EventKind.stateStarted,
          payload: const {'type': 'travelling', 'travelMode': 'staying'},
        ),
      ];
      await pump(tester, at(12, 0), items: const [], events: trip);
      expect(find.text("2 rak'ahs").hitTestable(), findsOneWidget);
      await pump(tester, at(12, 0), items: const [], events: trip, lang: 'ar');
      expect(find.text('ركعتان').hitTestable(), findsOneWidget);
      await pump(tester, at(12, 0), items: const [], events: const []);
      expect(find.text("2 rak'ahs"), findsNothing);
    });

    testNow("Friday's Dhuhr is Jumu'ah", (tester) async {
      await pump(tester, at(12, 0, d: 18), items: const [], events: const []);
      expect(find.text("Jumu'ah"), findsOneWidget);
      expect(find.text('الجمعة'), findsOneWidget); // in the opening
      expect(find.text('Dhuhr'), findsNothing);
    });

    testNow('prayers as anchors only: the swipe and Prayed acknowledge', (
      tester,
    ) async {
      final anchors = umm.copyWith(logPrayers: false);
      await pump(tester, at(12, 0), settings: anchors);
      await fling(tester, find.byKey(cardKey));
      var e = await last(tester);
      expect(e.kind, EventKind.acknowledged);
      expect(e.ref, prayer(PrayerId.dhuhr));
      expect(find.text('Dhuhr'), findsNothing);

      await pump(tester, at(12, 0), settings: anchors);
      await tap(tester, find.byKey(primaryKey));
      e = await last(tester);
      expect(e.kind, EventKind.acknowledged);
      expect(e.ref, prayer(PrayerId.dhuhr));
    });

    testNow('a short drag springs back and logs nothing', (tester) async {
      await pump(tester, at(12, 0));
      final before = (await logged(tester)).length;
      await tester.drag(find.byKey(cardKey), const Offset(0, -40));
      await settle(tester);
      expect(await logged(tester), hasLength(before));
      expect(find.text('Dhuhr'), findsOneWidget);
    });

    testNow('Prayed does what the swipe does, once', (tester) async {
      await pump(tester, at(12, 0));
      expect(
        find.descendant(
          of: find.byKey(primaryKey),
          matching: find.text('Prayed'),
        ),
        findsOneWidget,
      );
      final before = (await logged(tester)).length;
      await tester.tap(find.byKey(primaryKey));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.tap(find.byKey(primaryKey), warnIfMissed: false);
      await settle(tester);
      final all = await logged(tester);
      expect(all, hasLength(before + 1));
      expect(all.last.kind, EventKind.done);
      expect(all.last.ref, prayer(PrayerId.dhuhr));
      expect(find.text('Dhuhr'), findsNothing);
    });

    testNow('Prayed: the plaster closes the opening and it stays '
        'closed as the next item is written in', (tester) async {
      await pump(tester, at(12, 0));
      double close() =>
          tester.widget<PrayerOpening>(find.byType(PrayerOpening)).close;
      await tester.tap(find.byKey(primaryKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(close(), inExclusiveRange(0, 1)); // plaster rising
      await tester.pump(const Duration(milliseconds: 400)); // logged
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        if (find.byType(PrayerOpening).evaluate().isEmpty) break;
        expect(close(), 1);
      }
      await settle(tester);
      expect(find.byType(PrayerOpening), findsNothing);
      expect((await last(tester)).ref, prayer(PrayerId.dhuhr));
    });

    testNow('reduce motion: the next card is on the wall at once (M6)', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pump(tester, at(12, 0));
      expect(
        tester.widget<AnimatedSwitcher>(find.byKey(headKey)).duration,
        Duration.zero,
      );
    });

    testNow('reduce motion: Prayed logs at once, no closing', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pump(tester, at(12, 0));
      final before = (await logged(tester)).length;
      await tester.tap(find.byKey(primaryKey));
      await tester.pump();
      expect(tester.widget<PrayerOpening>(find.byType(PrayerOpening)).close, 0);
      expect(await logged(tester), hasLength(before + 1));
    });

    testNow('the prayer name keeps a margin inside its opening', (
      tester,
    ) async {
      final isha = seed()..add(took('metformin', 0, at(8, 10)));
      for (final lang in ['en', 'ar']) {
        for (final scale in [1.0, 2.0]) {
          await pump(tester, at(20, 5), events: isha, lang: lang, scale: scale);
          final sky = tester.getRect(find.byKey(skyKey));
          final name = tester.getRect(find.text('العشاء'));
          final why = '$lang ${scale}x: $name in $sky';
          expect(
            name.left,
            greaterThan(sky.left + sky.width * .1),
            reason: why,
          );
          expect(name.right, lessThan(sky.right - sky.width * .1), reason: why);
          expect(name.top, greaterThanOrEqualTo(sky.top), reason: why);
          expect(name.bottom, lessThanOrEqualTo(sky.bottom), reason: why);
          if (lang == 'en') {
            expect(tester.widget<Text>(find.text('Isha')).maxLines, 1);
            final head = tester.getRect(find.byKey(headKey));
            final english = tester.getRect(find.text('Isha'));
            expect(head.intersect(english), english, reason: why);
          } else {
            expect(sky.width, tester.getRect(find.byKey(headKey)).width);
          }
        }
      }
    });
  });

  group('combining while staying (a traveller, not resident)', () {
    final staying = [
      ev(
        at(5, 30),
        const ItemRef.none(),
        EventKind.stateStarted,
        payload: const {'type': 'travelling', 'travelMode': 'staying'},
      ),
    ];

    testNow('Dhuhr offers "Prayed Asr with it": Asr is logged done at '
        'that instant and its card never comes; Maghrib with Isha the same', (
      tester,
    ) async {
      await pump(
        tester,
        at(12, 0),
        items: const [],
        events: staying,
        bundle: noSeasons,
      );
      await tap(tester, find.text('Prayed Asr with it'));
      var e = await last(tester);
      expect(e.kind, EventKind.done);
      expect(e.ref, prayer(PrayerId.asr));
      expect(e.occurrenceKey, key(prayer(PrayerId.asr)));
      expect(e.occurredAtUtc, plainUtc(at(12, 0)));
      expect(find.text('Prayed Asr with it'), findsNothing);
      expect(find.text('Dhuhr'), findsOneWidget); // still to be prayed

      await moveTo(tester, at(14, 50));
      expect(find.text('Asr'), findsNothing);
      expect(find.text('Done until Maghrib, 17:06'), findsOneWidget);

      await moveTo(tester, at(17, 10));
      await tap(tester, find.text('Prayed Isha with it'));
      e = await last(tester);
      expect(e.ref, prayer(PrayerId.isha));
      expect(e.occurredAtUtc, plainUtc(at(17, 10)));
      await moveTo(tester, at(18, 40));
      expect(find.text('Isha'), findsNothing);
      expect(find.text('Done until Fajr, 05:06'), findsOneWidget);
    });

    testNow('at home there is no combining link', (tester) async {
      await pump(tester, at(12, 0), items: const [], events: const []);
      expect(find.textContaining('with it'), findsNothing);
    });
  });

  group('a critical dose beneath the open prayer', () {
    /// The 20:00 dose has just come due under Isha; the morning one answered.
    List<LogEvent> isha() => seed()..add(took('metformin', 0, at(8, 10)));

    testNow('20:05: written beneath, usable there; the Then line does '
        'not repeat it', (tester) async {
      await pump(tester, at(20, 5), events: isha());
      final below = find.byKey(beneathKey);
      expect(find.text('Isha'), findsOneWidget);
      expect(below, findsOneWidget);
      final opening = tester.getRect(find.byKey(skyKey));
      final head = tester.getRect(below);
      expect(head.top, greaterThan(opening.bottom));
      expect(
        head.top,
        greaterThan(tester.getRect(find.byKey(primaryKey)).bottom),
      );
      // The dose's own time is in its head: two doses never look alike.
      expect(
        find.descendant(of: below, matching: find.text('Metformin, 20:00')),
        findsOneWidget,
      );
      expect(find.text('500 mg').hitTestable(), findsOneWidget);
      expect(find.text('Open until 23:06').hitTestable(), findsOneWidget);
      for (final label in ['Taken', 'Skipped', 'Not sure']) {
        expect(find.text(label).hitTestable(), findsOneWidget, reason: label);
      }
      expect(find.textContaining('Then: Metformin'), findsNothing);

      await tap(tester, find.text('Taken'));
      final e = await last(tester);
      expect(e.kind, EventKind.taken);
      expect(e.occurrenceKey, key(item('metformin'), 1));
      expect(find.text('Isha'), findsOneWidget); // still first
      expect(below, findsNothing);
    });

    testNow('Prayed is the single accent; the dose slabs are plain, '
        'Taken first', (tester) async {
      await pump(tester, at(20, 5), events: isha());
      expect(accentSlabs(), findsOneWidget);
      expect(
        find.descendant(of: accentSlabs(), matching: find.text('Prayed')),
        findsOneWidget,
      );
      expect(
        tester.getRect(find.text('Taken')).left,
        lessThan(tester.getRect(find.text('Skipped')).left),
      );
      // On its own the critical card's Taken is the accent.
      await pump(tester, at(8, 5));
      expect(
        find.descendant(of: accentSlabs(), matching: find.text('Taken')),
        findsOneWidget,
      );
    });

    for (final (name, time, events) in [
      ('Isha at 20:05', (20, 5), isha),
      ('Dhuhr at 12:00, at work', (12, 0), seed),
    ]) {
      for (final lang in ['en', 'ar']) {
        for (final scale in [1.0, 2.0]) {
          testNow('$name: never hidden ($lang, ${scale}x)', (tester) async {
            await pump(
              tester,
              at(time.$1, time.$2),
              events: events(),
              lang: lang,
              scale: scale,
            );
            final taken = find.text(lang == 'en' ? 'Taken' : 'أخذتها');
            await tester.ensureVisible(taken);
            await tester.pumpAndSettle();
            expect(taken.hitTestable(), findsOneWidget);
            final r = tester.getRect(taken.hitTestable());
            expect(const Rect.fromLTWH(0, 0, 375, 812).intersect(r), r);
            await tester.ensureVisible(find.byKey(beneathKey));
            await tester.pumpAndSettle();
            expect(find.byKey(beneathKey).hitTestable(), findsOneWidget);
            await expectOnScreen(tester);
            expect(
              find.descendant(
                of: find.byKey(primaryKey).hitTestable(),
                matching: find.text(lang == 'en' ? 'Prayed' : 'صلّيت'),
              ),
              findsOneWidget,
            );
            expect(tester.takeException(), isNull);
          });
        }
      }
    }

    testNow('outside the prayer swipe: a fling on the dose logs no '
        'prayer; it still answers while the opening closes', (tester) async {
      await pump(tester, at(20, 5), events: isha());
      final before = (await logged(tester)).length;
      await fling(tester, find.byKey(beneathKey));
      expect(await logged(tester), hasLength(before));
      expect(find.text('Isha'), findsOneWidget);

      await tester.tap(find.byKey(primaryKey)); // Prayed: the plaster starts
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      await tester.tap(find.text('Taken'));
      await settle(tester);
      final kinds = [for (final e in await logged(tester)) (e.kind, e.ref)];
      expect(
        kinds,
        containsAll([
          (EventKind.taken, item('metformin')),
          (EventKind.done, prayer(PrayerId.isha)),
        ]),
      );
    });

    testNow('every dose due goes beneath, not only the first', (tester) async {
      await pump(tester, at(20, 5)); // 08:00 never answered, 20:00 now due
      expect(find.byKey(beneathKey), findsNWidgets(2));
      expect(find.text('Taken'), findsNWidgets(2));
      expect(find.textContaining('Then: Metformin'), findsNothing);
    });
  });

  group('habit, intake and task cards', () {
    /// 16:05: Asr prayed, the morning dose taken.
    List<LogEvent> afternoon({bool doctor = true}) => seed()
      ..addAll([
        prayed(PrayerId.asr, at(14, 50)),
        took('metformin', 0, at(8, 10)),
        if (doctor)
          ev(
            at(16, 1),
            item('doctor'),
            EventKind.done,
            key: key(item('doctor')),
          ),
      ]);

    testNow('a habit: its timing, its path step, Skip today and Snooze; '
        'the Done slab and the swipe both log done', (tester) async {
      await pump(tester, at(16, 5), events: afternoon());
      expect(find.text('Quran wird'), findsOneWidget);
      expect(find.text('After Asr, until 17:06'), findsOneWidget);
      expect(find.text('One juz, step 3 of 4'), findsOneWidget);
      expect(find.text('Skip today'), findsOneWidget);
      expect(find.text('Snooze'), findsOneWidget);

      await tap(tester, find.widgetWithText(Slab, 'Done'));
      var e = await last(tester);
      expect(
        (e.kind, e.ref, e.occurrenceKey),
        (EventKind.done, item('quran'), key(item('quran'))),
      );
      expect(find.text('Quran wird'), findsNothing);

      await pump(tester, at(16, 5), events: afternoon());
      await fling(tester, find.byKey(cardKey));
      e = await last(tester);
      expect((e.kind, e.ref), (EventKind.done, item('quran')));
      expect(find.text('Quran wird'), findsNothing);
    });

    testNow('no numbers: the path step is not shown', (tester) async {
      final items = [
        for (final i in fixture())
          i.id == 'quran' ? i.copyWith(mode: ItemMode.noNumbers) : i,
      ];
      await pump(tester, at(16, 5), items: items, events: afternoon());
      expect(find.text('Quran wird'), findsOneWidget);
      expect(find.textContaining('step'), findsNothing);
    });

    testNow('a task shows its own time, not the deadline; Skip today '
        'and Snooze log their kinds', (tester) async {
      for (final (label, kind) in [
        ('Skip today', EventKind.skipped),
        ('Snooze', EventKind.snoozed),
      ]) {
        await pump(tester, at(16, 5), events: afternoon(doctor: false));
        expect(find.text('Doctor'), findsOneWidget);
        expect(find.text('16:30 for 45 min'), findsOneWidget);
        await tap(tester, find.text(label));
        final e = await last(tester);
        expect((e.kind, e.occurrenceKey), (kind, key(item('doctor'))));
        expect(find.text('Doctor'), findsNothing);
      }
    });

    testNow('one action per card: Skip during the fly-off is ignored', (
      tester,
    ) async {
      await pump(tester, at(16, 5), events: afternoon(doctor: false));
      final before = (await logged(tester)).length;
      await tester.fling(find.byKey(cardKey), const Offset(0, -500), 2500);
      await tester.pump(const Duration(milliseconds: 50)); // mid-flight
      await tester.tap(find.text('Skip today').first, warnIfMissed: false);
      await settle(tester);
      final all = await logged(tester);
      expect(all, hasLength(before + 1));
      expect(
        (all.last.kind, all.last.occurrenceKey),
        (EventKind.done, key(item('doctor'))),
      );
    });

    testNow('an intake card: Done logs done', (tester) async {
      final events = seed()
        ..addAll([
          prayed(PrayerId.maghrib, at(17, 8)),
          took('metformin', 0, at(8, 10)),
          ev(
            at(16, 31),
            item('doctor'),
            EventKind.done,
            key: key(item('doctor')),
          ),
          ev(at(16, 40), item('gym'), EventKind.done, key: key(item('gym'))),
        ]);
      await pump(tester, at(17, 10), events: events);
      expect(find.text('Protein shake'), findsOneWidget);
      await tap(tester, find.widgetWithText(Slab, 'Done'));
      expect((await last(tester)).ref, item('protein'));
    });

    testNow('an amount habit opens a partial-amount entry: "4 of 10 '
        'pages"', (tester) async {
      final reading =
          makeItem('reading', 'Reading', ItemKind.habit, const [
            AfterEventTiming(PrayerStartAnchor(PrayerId.isha)),
          ]).copyWith(
            amountType: AmountType.measure,
            unit: 'pages',
            target: 10,
            quickAdds: const [1, 4],
          );
      await pump(
        tester,
        at(18, 45),
        items: [reading],
        events: [prayed(PrayerId.isha, at(18, 40))],
      );
      expect(find.text('Reading'), findsOneWidget);
      expect(find.text('+4 pages'), findsNothing); // closed until asked
      await tap(tester, find.text('Log part'));
      expect(find.text('0 of 10 pages'), findsOneWidget);
      expect(find.text('+1 page'), findsOneWidget); // one page, not "pages"
      await tap(tester, find.text('+4 pages'));
      final e = await last(tester);
      expect(
        (e.kind, e.amount, e.occurrenceKey),
        (EventKind.partial, 4, key(item('reading'))),
      );
      expect(find.text('Reading'), findsOneWidget); // not done yet
      expect(find.text('4 of 10 pages'), findsOneWidget);
    });

    testNow('an amount intake opens the same entry', (tester) async {
      final shake = makeItem('shake', 'Shake', ItemKind.intake, const [
        FixedTiming(ClockRef(18, 0)),
      ]).copyWith(amountType: AmountType.measure, unit: 'ml', target: 500);
      await pump(
        tester,
        at(18, 5),
        items: [shake],
        events: [prayed(PrayerId.maghrib, at(17, 10))],
      );
      await tap(tester, find.text('Log part'));
      expect(find.text('0 of 500 ml'), findsOneWidget);
    });
  });

  group('make-ups', () {
    testNow("last night's Qiyam: a line after the current card; it logs "
        'madeUp for that night', (tester) async {
      final qiyam = fixture().where((i) => i.id == 'qiyam').toList();
      await pump(
        tester,
        at(6, 0),
        items: qiyam,
        events: [
          prayed(PrayerId.isha, at(18, 40, d: 13), on: day.addDays(-1)),
          prayed(PrayerId.fajr, at(5, 10)),
        ],
      );
      final line = find.text("Make up last night's Qiyam");
      expect(line, findsOneWidget);
      expect(
        tester.getRect(line).top,
        greaterThanOrEqualTo(tester.getRect(find.byKey(headKey)).bottom),
      );
      await tap(tester, line);
      final e = await last(tester);
      expect(e.kind, EventKind.madeUp);
      expect(e.ref, item('qiyam'));
      expect(e.payload['targetMizanDay'], '2026-12-13');
      expect(line, findsNothing);
    });

    testNow('a fact line never sits above an open prayer (red line 1, '
        'M10)', (tester) async {
      await pump(
        tester,
        at(11, 45),
        items: [
          makeItem('walk', 'Walk', ItemKind.habit, const [
            WindowTiming(ClockRef(11, 0), ClockRef(12, 30)),
          ]),
        ],
        events: [prayed(PrayerId.fajr, at(5, 10))],
        bundle: noSeasons,
      );
      await tap(tester, find.widgetWithText(Slab, 'Done'));
      expect(find.byKey(factKey), findsOneWidget);
      // Dhuhr comes in at 11:48, before any other action.
      await moveTo(tester, at(11, 50));
      expect(find.byType(PrayerOpening), findsOneWidget);
      expect(find.byKey(factKey), findsNothing);
    });
  });

  group('a counted day stops prompting (spec §6.7, §6.8)', () {
    Item preset(String id, double floor) =>
        content.presets.toItem(id, id: id, startDate: from, floor: floor);

    testNow('tasbih at "after one prayer", logged after Fajr: no more '
        'that day', (tester) async {
      final tasbih = preset('tasbih_after_prayer', 1);
      await pump(
        tester,
        at(5, 15),
        items: [tasbih],
        events: [prayed(PrayerId.fajr, at(5, 10))],
        bundle: noSeasons,
      );
      expect(find.text(tasbih.name), findsOneWidget);
      await tap(tester, find.widgetWithText(Slab, 'Done'));
      expect(find.text(tasbih.name), findsNothing);
      await pump(
        tester,
        at(12, 0),
        items: [tasbih],
        events: [
          prayed(PrayerId.fajr, at(5, 10)),
          ev(
            at(5, 15),
            item(tasbih.id),
            EventKind.done,
            key: key(item(tasbih.id)),
          ),
          prayed(PrayerId.dhuhr, at(11, 55)),
        ],
        bundle: noSeasons,
      );
      expect(find.text(tasbih.name), findsNothing);
      expect(find.text('Done until Asr, 14:47'), findsOneWidget);
    });

    testNow('rawatib: six rak\'ahs logged after Fajr count the day; '
        'the after-Dhuhr card never comes', (tester) async {
      final rawatib = preset('rawatib', 6); // after Fajr and after Dhuhr
      final fajr = prayed(PrayerId.fajr, at(5, 10));
      await pump(
        tester,
        at(5, 15),
        items: [rawatib],
        events: [fajr],
        bundle: noSeasons,
      );
      expect(find.text(rawatib.name), findsOneWidget);
      await tap(tester, find.text('Log part'));
      await tap(tester, find.text("+6 rak'ahs"));
      expect((await last(tester)).amount, 6);
      expect(find.text(rawatib.name), findsNothing);

      final events = await logged(tester);
      await pump(
        tester,
        at(12, 0),
        items: [rawatib],
        events: [...events, prayed(PrayerId.dhuhr, at(11, 55))],
        bundle: noSeasons,
      );
      expect(find.text(rawatib.name), findsNothing);
      expect(find.text('Done until Asr, 14:47'), findsOneWidget);
    });
  });

  testNow('habits after the same prayer are one "After Dhuhr" card, '
      'each tickable', (tester) async {
    final items = [
      content.presets.toItem(
        'tasbih_after_prayer',
        id: 'tasbih',
        startDate: from,
        floor: 5,
      ),
      content.presets.toItem(
        'rawatib',
        id: 'rawatib',
        startDate: from,
        floor: 6,
      ),
    ];
    final events = [prayed(PrayerId.dhuhr, at(11, 55))];
    await pump(tester, at(12, 0), items: items, events: events);
    expect(find.text('After Dhuhr'), findsOneWidget);
    for (final i in items) {
      expect(find.text(i.name), findsOneWidget, reason: i.id);
    }
    await tap(tester, find.text(items.first.name));
    var all = await logged(tester);
    expect(all, hasLength(2));
    expect(
      (all.last.kind, all.last.occurrenceKey),
      (EventKind.done, key(item('tasbih'), 1)),
    );
    expect(find.text(items.first.name), findsNothing);
    expect(find.text(items.last.name), findsOneWidget);

    // Done on the card ticks every one left.
    await pump(tester, at(12, 0), items: items, events: events);
    await tap(tester, find.widgetWithText(Slab, 'Done'));
    all = await logged(tester);
    expect(
      {for (final e in all.skip(1)) (e.kind, e.occurrenceKey)},
      {
        (EventKind.done, key(item('tasbih'), 1)),
        (EventKind.done, key(item('rawatib'), 1)),
      },
    );
    expect(find.text('After Dhuhr'), findsNothing);
  });

  testNow('a season fast card and the enrolled habit for that fast are '
      'one card; Done logs both', (tester) async {
    final fast = content.presets
        .toItem('fast_mon_thu', id: 'fast', startDate: from, floor: 1)
        .copyWith(
          timings: const [WindowTiming(ClockRef(5, 10), ClockRef(17, 0))],
        );
    await pump(
      tester,
      at(5, 30),
      items: [fast],
      events: [prayed(PrayerId.fajr, at(5, 10))],
      enrollments: {
        'fast': const PathEnrollment(
          itemId: 'fast',
          pathId: 'fast_mon_thu',
          contentVersion: 1,
          floor: 1,
          startedOn: from,
        ),
      },
    );
    expect(find.text('Fast Monday'), findsOneWidget);
    expect(find.text(fast.name), findsNothing);
    await tap(tester, find.widgetWithText(Slab, 'Done'));
    final refs = {for (final e in await logged(tester)) (e.kind, e.ref)};
    expect(
      refs,
      containsAll([
        (EventKind.done, const ItemRef.season('fast_monday')),
        (EventKind.done, item('fast')),
      ]),
    );
    expect(find.text('Fast Monday'), findsNothing);
    expect(find.text(fast.name), findsNothing);
  });

  testNow('on Hijri day 1, new_moon and monthly_recap are one card', (
    tester,
  ) async {
    final first = at(12, 0, y: 2027, mo: 1, d: 9); // 1 Sha'ban 1448
    final firstDay = clock.mizanDayOf(first);
    await pump(
      tester,
      first,
      items: const [],
      events: [
        prayed(PrayerId.dhuhr, at(11, 55, y: 2027, mo: 1, d: 9), on: firstDay),
      ],
    );
    expect(find.text('A new month begins'), findsOneWidget);
    expect(find.text('Last month at a glance'), findsOneWidget);
    await tap(tester, find.widgetWithText(Slab, 'Done'));
    final refs = {for (final e in await logged(tester)) e.ref};
    expect(
      refs,
      containsAll([
        const ItemRef.season('new_moon'),
        const ItemRef.season('monthly_recap'),
      ]),
    );
    expect(find.text('A new month begins'), findsNothing);
  });

  group('novelty window', () {
    // Hijri day 1 (9 March 2027), lapsed: its last credit is a month old.
    final first = CivilDate(2027, 3, 9);
    Future<void> onDay1(WidgetTester tester, CivilDate firstDay) => pump(
      tester,
      at(5, 30, y: 2027, mo: 3, d: 9),
      items: [fixture().firstWhere((i) => i.id == 'quran')],
      events: [
        prayed(PrayerId.fajr, at(5, 10, y: 2027, mo: 3, d: 9), on: first),
        ev(
          at(12, 0, y: 2027, mo: 2, d: 1),
          item('quran'),
          EventKind.done,
          key: key(item('quran'), 0, CivilDate(2027, 2, 1)),
        ),
      ],
      firstDay: firstDay,
    );

    testNow('fresh start waits out week 1', (tester) async {
      const body = 'Then: A fresh start';
      await onDay1(tester, first.addDays(-3));
      expect(find.text(body), findsNothing);
      await onDay1(tester, first.addDays(-7));
      expect(find.text(body), findsOneWidget);
    });

    testNow('a dated season (Ashura) is never held', (tester) async {
      var d = CivilDate(2026, 6, 1);
      while (clock.hijriDaytime(d).month != 1 ||
          clock.hijriDaytime(d).day != 10) {
        d = d.addDays(1);
      }
      await pump(
        tester,
        at(12, 0, y: d.year, mo: d.month, d: d.day),
        items: const [],
        events: const [],
        firstDay: d.addDays(-2),
      );
      expect(find.textContaining('Ashura'), findsOneWidget);
    });
  });

  group('season cards', () {
    List<LogEvent> dawn() => [prayed(PrayerId.fajr, at(5, 10))];

    testNow('the body when there is one, and the scholars-differ text', (
      tester,
    ) async {
      final pack = SeasonPack([
        for (final c in content.seasons.cards)
          c.id == 'fast_monday'
              ? SeasonCardDef(
                  id: c.id,
                  layer: c.layer,
                  trigger: c.trigger,
                  isFast: true,
                  scholarsDiffer: true,
                  title: c.title,
                  body: const {'en': 'A note.', 'ar': 'ملاحظة.'},
                  references: c.references,
                )
              : c,
      ]);
      final bundle = ContentBundle(
        seasons: pack,
        paths: content.paths,
        presets: content.presets,
        copy: content.copy,
      );
      await pump(
        tester,
        at(5, 30),
        items: const [],
        events: dawn(),
        bundle: bundle,
      );
      expect(find.text('Fast Monday'), findsOneWidget);
      expect(find.text('A note.'), findsOneWidget);
      expect(find.text(content.copy.scholarsDiffer['en']!), findsOneWidget);
      await pump(
        tester,
        at(5, 30),
        items: const [],
        events: dawn(),
        bundle: bundle,
        lang: 'ar',
      );
      expect(find.text('ملاحظة.'), findsOneWidget);
      expect(find.text(content.copy.scholarsDiffer['ar']!), findsOneWidget);
    });

    testNow('a capped card shows its progress: Shawwal "2 of 6"', (
      tester,
    ) async {
      shawwalAt(int d) => at(12, 0, y: 2027, mo: 3, d: d);
      final shawwal = shawwalAt(13); // 5 Shawwal 1448
      final today = clock.mizanDayOf(shawwal);
      await pump(
        tester,
        shawwal,
        items: const [],
        events: [
          for (final d in [10, 11])
            ev(
              shawwalAt(d),
              const ItemRef.season('shawwal_six'),
              EventKind.done,
              key: key(
                const ItemRef.season('shawwal_six'),
                0,
                CivilDate(2027, 3, d),
              ),
            ),
          prayed(PrayerId.dhuhr, at(11, 55, y: 2027, mo: 3, d: 13), on: today),
        ],
      );
      expect(find.text('Six days of Shawwal'), findsOneWidget);
      expect(find.text('2 of 6'), findsOneWidget);
    });

    testNow('ramadan_khatma shows its plan, and keeping the floor when '
        'the plan stretches far past it', (tester) async {
      final ramadan = at(12, 0, y: 2027, mo: 2, d: 9); // 2 Ramadan 1448
      final today = clock.mizanDayOf(ramadan);
      final plan = khatmaPlan(
        pagesRead: 0,
        daysLeft: today.daysUntil(const CivilDate(2027, 3, 9)),
        floor: 2,
      );
      expect(plan.stretch, isTrue);
      await pump(
        tester,
        ramadan,
        items: [fixture().firstWhere((i) => i.id == 'quran')],
        events: [
          prayed(PrayerId.dhuhr, at(11, 55, y: 2027, mo: 2, d: 9), on: today),
          // The fast's own card answered: the khatma is next.
          ev(
            at(5, 0, y: 2027, mo: 2, d: 9),
            const ItemRef.season('ramadan_fast'),
            EventKind.done,
            key: key(const ItemRef.season('ramadan_fast'), 0, today),
          ),
        ],
        enrollments: {
          'quran': const PathEnrollment(
            itemId: 'quran',
            pathId: 'quran_wird',
            contentVersion: 1,
            floor: 2,
            startedOn: CivilDate(2027, 1, 1),
          ),
        },
      );
      expect(find.text('Ramadan khatma'), findsOneWidget);
      expect(
        find.text('${plan.pagesPerDay.round()} pages a day'),
        findsOneWidget,
      );
      await tap(tester, find.text('Keep your 2 pages a day'));
      final e = await last(tester);
      expect(e.ref, const ItemRef.season('ramadan_khatma'));
      expect(e.kind, EventKind.skipped);
      expect(e.payload, {'keepFloor': true});
      expect(find.text('Ramadan khatma'), findsNothing);

      // For the rest of Ramadan the card keeps the user's own pace, with
      // no offer.
      final next = at(12, 0, y: 2027, mo: 2, d: 10);
      final nextDay = clock.mizanDayOf(next);
      await pump(
        tester,
        next,
        items: [fixture().firstWhere((i) => i.id == 'quran')],
        events: [
          ...await logged(tester),
          prayed(
            PrayerId.dhuhr,
            at(11, 55, y: 2027, mo: 2, d: 10),
            on: nextDay,
          ),
          ev(
            at(5, 0, y: 2027, mo: 2, d: 10),
            const ItemRef.season('ramadan_fast'),
            EventKind.done,
            key: key(const ItemRef.season('ramadan_fast'), 0, nextDay),
          ),
        ],
        enrollments: {
          'quran': const PathEnrollment(
            itemId: 'quran',
            pathId: 'quran_wird',
            contentVersion: 1,
            floor: 2,
            startedOn: CivilDate(2027, 1, 1),
          ),
        },
      );
      expect(find.text('Ramadan khatma'), findsOneWidget);
      expect(find.text('Your pace: 2 pages a day'), findsOneWidget);
      expect(find.textContaining('Keep your'), findsNothing);
      expect(find.textContaining('pages a day'), findsOneWidget);
    });

    testNow('eid_taper offers no choice without a Ramadan habit', (
      tester,
    ) async {
      final eid = at(12, 0, y: 2027, mo: 3, d: 9); // 1 Shawwal 1448
      await pump(
        tester,
        eid,
        items: const [],
        events: [
          prayed(
            PrayerId.dhuhr,
            at(11, 55, y: 2027, mo: 3, d: 9),
            on: clock.mizanDayOf(eid),
          ),
        ],
      );
      expect(find.text('Eid al-Fitr'), findsOneWidget);
      // The choice itself: test/ui/habits/habits_test.dart.
      expect(find.text('Choose a habit to keep'), findsNothing);
    });
  });

  group('status line', () {
    testNow("the commitment in its own name; the pause on its own line", (
      tester,
    ) async {
      await pump(tester, at(12, 0));
      expect(find.text('12:00'), findsOneWidget);
      expect(find.text('Work until 16:00'), findsOneWidget);
      expect(find.text('Paused for Dhuhr'), findsOneWidget);
      await pump(tester, at(12, 0), lang: 'ar', arabicDigits: true);
      expect(find.text('العمل حتى ١٦:٠٠'), findsNothing); // the user's name
      expect(find.text('Work حتى ١٦:٠٠'), findsOneWidget);
      expect(find.text('متوقف لصلاة الظهر'), findsOneWidget);
      expect(find.textContaining('·'), findsNothing);
    });

    testNow('while excused, a prayer break names no prayer', (tester) async {
      await pump(
        tester,
        at(12, 0),
        events: [
          ...seed(),
          ev(
            at(5, 0),
            const ItemRef.none(),
            EventKind.stateStarted,
            payload: const {'type': 'excused'},
          ),
        ],
      );
      expect(find.text('Work until 16:00'), findsOneWidget);
      expect(find.text('On a break until 12:08'), findsOneWidget);
      expect(find.textContaining('Paused'), findsNothing);
      expect(find.text('Dhuhr'), findsNothing);
    });

    testWidgets('while excused, a pause with no break end names nothing '
        '(red line 10, should the engine ever give one)', (tester) async {
      final ctx = DayContext(
        clock: clock,
        mizanDay: day,
        items: const {},
        events: EffectiveEvents([
          ev(
            at(5, 0),
            const ItemRef.none(),
            EventKind.stateStarted,
            payload: const {'type': 'excused'},
          ),
        ]),
        seasons: const SeasonPack([]),
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: [MizanTokens.defaults()]),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: StatusLine(
            now: at(12, 0),
            banner: AxiomBanner(
              'work',
              until: at(16, 0),
              pausedFor: PrayerId.dhuhr,
            ),
            ctx: ctx,
            onAdd: () {},
            onMenu: () {},
          ),
        ),
      );
      expect(find.text('12:00'), findsOneWidget);
      expect(find.textContaining('Paused'), findsNothing);
      expect(find.textContaining('Dhuhr'), findsNothing);
      expect(find.textContaining('break'), findsNothing);
    });
  });

  testNow('a card names its anchor after "After", whatever its kind', (
    tester,
  ) async {
    await pump(
      tester,
      at(7, 0),
      items: [
        makeItem('wird', 'Wird', ItemKind.habit, const [
          AfterEventTiming(PrayerEndAnchor(PrayerId.fajr)),
        ]),
      ],
      events: const [],
    );
    expect(find.textContaining('After Fajr ends'), findsOneWidget);
  });

  group('the end, Then and momentum lines', () {
    testNow('at 2x in Arabic the Then line wraps, never clipped (M9)', (
      tester,
    ) async {
      await pump(
        tester,
        at(16, 5),
        lang: 'ar',
        scale: 2,
        size: const Size(360, 640),
      );
      final line = find.descendant(
        of: find.byKey(nextKey),
        matching: find.byType(RichText),
      );
      await tester.ensureVisible(line);
      expect(
        tester.renderObject<RenderParagraph>(line).didExceedMaxLines,
        isFalse,
      );
      expect(tester.widget<RichText>(line).maxLines, isNull);
    });

    testNow('the end card: "Done until Dhuhr, 11:48", no Then line, '
        "Today's list count; it takes no swipe", (tester) async {
      await pump(
        tester,
        at(8, 5),
        events: [...seed(), took('metformin', 0, at(8, 1))],
      );
      // Today's list is the last card before the end: set it aside.
      await tap(tester, find.text('Not now'));
      expect(find.text('Done until Dhuhr, 11:48'), findsOneWidget);
      expect(find.byKey(nextKey), findsNothing);
      expect(textOf(tester, listLineKey), "Today's list, 4 left");
      final before = (await logged(tester)).length;
      await fling(tester, find.byKey(cardKey));
      expect(await logged(tester), hasLength(before));
      expect(find.text('Done until Dhuhr, 11:48'), findsOneWidget);
    });

    testNow('the Then line carries one fact', (tester) async {
      // The dose is already beneath the opening: the next prayer instead.
      await pump(tester, at(12, 0));
      expect(textOf(tester, nextKey), 'Then: Asr at 14:47');

      // A card still to come shows its own time (the Doctor at 16:30).
      await pump(
        tester,
        at(15, 45),
        events: [...seed(), prayed(PrayerId.asr, at(14, 50))],
      );
      expect(find.text(missed), findsOneWidget);
      expect(textOf(tester, nextKey), 'Then: Doctor at 16:30');

      await pump(tester, at(12, 0), lang: 'ar', arabicDigits: true);
      expect(textOf(tester, nextKey), 'بعدها: العصر الساعة ١٤:٤٧');
      expect(textOf(tester, listLineKey), 'قائمة اليوم، بقي ٤');
    });

    testNow('two or more due before the next prayer: "2 more before '
        'Maghrib"; never anytime items, never filler', (tester) async {
      final afternoon = [
        ...seed(),
        prayed(PrayerId.asr, at(14, 50)),
        took('metformin', 0, at(8, 10)),
      ];
      await pump(tester, at(16, 5), events: afternoon, bundle: noSeasons);
      expect(find.text('Doctor'), findsOneWidget); // Quran and Gym behind
      expect(textOf(tester, momentumKey), '2 more before Maghrib');
      expect(textOf(tester, listLineKey), "Today's list, 4 left");

      await tap(tester, find.widgetWithText(Slab, 'Done'));
      expect(find.text('Quran wird'), findsOneWidget); // Gym behind: one
      expect(find.byKey(momentumKey), findsNothing);
    });
  });

  group('welcome back', () {
    final away = [ev(at(15, 0, d: 11), item('quran'), EventKind.done)];

    testNow('after a gap: behind the open prayer, warm, no count', (
      tester,
    ) async {
      await pump(tester, at(12, 0), events: away);
      expect(find.text('Dhuhr'), findsOneWidget);
      expect(find.text('New day. Bismillah.'), findsNothing);
      await fling(tester, find.byKey(cardKey));
      expect(find.text('New day. Bismillah.'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(cardKey),
          matching: find.textContaining(RegExp('[0-9٠-٩]')),
        ),
        findsNothing,
      );
      await tap(tester, find.byKey(primaryKey));
      expect(find.text('New day. Bismillah.'), findsNothing);
      expect(find.text(missed), findsOneWidget);
    });

    testNow('with no prayer open the welcome comes first', (tester) async {
      await pump(tester, at(10, 30), events: away);
      expect(find.text('New day. Bismillah.'), findsOneWidget);
    });
  });

  testNow('the day rolls at Fajr with the app open: new day, new '
      'cards, no welcome back (Review Focus 2)', (tester) async {
    final yesterday = day.addDays(-1);
    await pump(
      tester,
      at(5, 0),
      items: const [],
      events: [prayed(PrayerId.isha, at(19, 0, d: 13), on: yesterday)],
      bundle: noSeasons,
    );
    expect(find.text('Done until Fajr, 05:06'), findsOneWidget);
    await moveTo(tester, at(5, 8));
    expect(find.text('الفجر'), findsOneWidget);
    expect(find.text('Fajr'), findsOneWidget);
    expect(find.text('New day. Bismillah.'), findsNothing);
  });

  testNow('the menu mark opens the menu; "+" opens the editor; See the '
      'whole day opens the day view', (tester) async {
    await pump(tester, at(8, 5));
    await tap(tester, find.byKey(menuKey));
    expect(find.byType(MenuScreen), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Back'));
    await tap(tester, find.byKey(addKey));
    expect(find.byType(ItemEditor), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Back'));
    await tap(tester, find.text('See the whole day'));
    expect(find.byType(DayScreen), findsOneWidget);
  });

  testNow('content that cannot be read shows the recovery screen, never a '
      'bare wall', (tester) async {
    await pump(
      tester,
      at(8, 5),
      contentValue: AsyncError(
        const FileSystemException('bad asset'),
        StackTrace.empty,
      ),
      // As while the day's loader retries the content: still loading.
      extra: [nowViewProvider.overrideWith((ref) => const Stream.empty())],
    );
    expect(find.byType(RecoveryScreen), findsOneWidget);
  });

  test('no lateness, guilt, loss or score word in any string of either '
      'language, and no middle dot', () {
    const bad = badCopy;
    for (final s in [
      'You are late',
      'Streak lost',
      '+5 XP',
      'متأخّر',
      'فاتتك الصلاة',
      'الصلاة الفائتة',
      'سلسلتك',
      'نقاط',
    ]) {
      expect(bad(s), isTrue, reason: s);
    }
    for (final s in ['سورة الفاتحة', 'ملفات', 'تأخذ', 'Translate']) {
      expect(bad(s), isFalse, reason: s);
    }
    for (final f in ['app_en.arb', 'app_ar.arb']) {
      final arb =
          jsonDecode(File('lib/l10n/$f').readAsStringSync())
              as Map<String, dynamic>;
      for (final MapEntry(:key, :value) in arb.entries) {
        if (key.startsWith('@')) continue;
        expect(bad(value as String), isFalse, reason: '$f $key: $value');
        expect(value, isNot(contains('·')), reason: '$f $key');
      }
    }
  });

  testNow('copy scan: no lateness, guilt or score words, no middle dot', (
    tester,
  ) async {
    Item preset(String id, double floor) =>
        content.presets.toItem(id, id: id, startDate: from, floor: floor);
    LogEvent state(String type, [Map<String, Object?> more = const {}]) => ev(
      at(5, 0),
      const ItemRef.none(),
      EventKind.stateStarted,
      payload: {'type': type, ...more},
    );
    final states = <(tz.TZDateTime, List<Item>?, List<LogEvent>)>[
      (at(8, 5), null, seed()),
      (at(10, 30), null, seed()), // the passive dose
      (at(12, 0), null, seed()),
      (at(16, 5), null, [...seed(), prayed(PrayerId.asr, at(14, 50))]),
      (at(20, 5), null, seed()),
      (at(8, 5), null, [...seed(), took('metformin', 0, at(8, 1))]), // end
      (at(10, 30), null, [ev(at(15, 0, d: 11), item('quran'), EventKind.done)]),
      (at(23, 16), const [], const []), // Pray it now
      (at(12, 0), null, [...seed(), state('excused')]),
      (
        at(12, 0),
        const [],
        [
          state('travelling', {'travelMode': 'staying'}),
        ],
      ),
      (at(5, 30), null, [...seed(), prayed(PrayerId.fajr, at(5, 10))]),
      (
        at(6, 0),
        fixture().where((i) => i.id == 'qiyam').toList(),
        [
          prayed(PrayerId.isha, at(18, 40, d: 13), on: day.addDays(-1)),
          prayed(PrayerId.fajr, at(5, 10)),
        ],
      ), // a make-up
      (
        at(12, 0),
        [preset('tasbih_after_prayer', 5), preset('rawatib', 6)],
        [prayed(PrayerId.dhuhr, at(11, 55))],
      ), // the After Dhuhr card
    ];
    for (final lang in ['en', 'ar']) {
      for (final (now, items, events) in states) {
        await pump(
          tester,
          now,
          items: items,
          events: events,
          lang: lang,
          arabicDigits: true,
        );
        for (final t in tester.widgetList<Text>(find.byType(Text))) {
          final s = t.data ?? t.textSpan?.toPlainText() ?? '';
          expect(badCopy(s), isFalse, reason: s);
          expect(s, isNot(contains('·')));
        }
      }
    }
  });

  group('at 2x text the head card keeps its primary action on screen', () {
    List<LogEvent> plus(List<LogEvent> more) => [...seed(), ...more];
    final cases = <String, (tz.TZDateTime, List<LogEvent>)>{
      'prayer': (at(12, 0), seed()),
      'critical': (at(8, 5), seed()),
      'habit': (
        at(16, 5),
        plus([
          prayed(PrayerId.asr, at(14, 50)),
          took('metformin', 0, at(8, 10)),
          ev(
            at(16, 1),
            item('doctor'),
            EventKind.done,
            key: key(item('doctor')),
          ),
        ]),
      ),
      'task': (
        at(16, 5),
        plus([
          prayed(PrayerId.asr, at(14, 50)),
          took('metformin', 0, at(8, 10)),
        ]),
      ),
      'season': (at(5, 30), plus([prayed(PrayerId.fajr, at(5, 10))])),
      'welcome': (
        at(10, 30),
        [ev(at(15, 0, d: 11), item('quran'), EventKind.done)],
      ),
      'missed dose': (at(10, 30), seed()),
      'prayer with a dose beneath': (
        at(20, 5),
        plus([took('metformin', 0, at(8, 10))]),
      ),
      "today's list": (at(8, 5), plus([took('metformin', 0, at(8, 1))])),
      // Everything on the list done too; the wellbeing question below.
      'end': (
        at(8, 5),
        plus([
          took('metformin', 0, at(8, 1)),
          for (final id in ['creatine', 'vitamin_d', 'passport'])
            ev(at(8, 2), item(id), EventKind.done, key: key(item(id))),
          ev(
            at(8, 2),
            item('water'),
            EventKind.amountAdded,
            key: key(item('water')),
            amount: 3,
          ),
        ]),
      ),
    };
    for (final MapEntry(key: name, value: (now, events)) in cases.entries) {
      for (final lang in ['en', 'ar']) {
        testNow('$name ($lang, 375x812)', (tester) async {
          await pump(tester, now, events: events, lang: lang, scale: 2);
          await expectOnScreen(tester);
          expect(tester.takeException(), isNull);
        });
      }
      // Review Focus 5: Arabic, 2x text, a 360x640 phone.
      testNow('$name (ar, 360x640)', (tester) async {
        await pump(
          tester,
          now,
          events: events,
          lang: 'ar',
          arabicDigits: true,
          scale: 2,
          size: const Size(360, 640),
          padding: const FakeViewPadding(top: 24),
        );
        await expectOnScreen(tester);
        await tap(tester, find.byKey(primaryKey).hitTestable());
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('past 2x a prayer card scrolls rather than shrink (REVIEW 13)', () {
    /// The opening's floor, worked out here on its own: the name as the
    /// opening's width scales it (never past its own size), in the band
    /// below the crown.
    double floorOf(WidgetTester tester, String name, Rect sky) {
      final f = find.text(name);
      final tp = TextPainter(
        text: TextSpan(text: name, style: tester.widget<Text>(f).style),
        textDirection: TextDirection.rtl,
        textScaler: MediaQuery.textScalerOf(tester.element(f)),
      )..layout();
      final room = sky.width * (1 - 2 * nameMargin) - 2 * revealDepth;
      final h = tp.height * math.min(1.0, room / tp.width) / (1 - crownShare);
      tp.dispose();
      return h;
    }

    final cases =
        <String, (tz.TZDateTime, List<LogEvent>, String, List<String>)>{
          // Dhuhr at work, the 08:00 dose beneath.
          'prayer': (at(12, 0), seed(), 'الظهر', ['08:00']),
          'prayer with a dose beneath': (
            at(20, 5),
            [...seed(), took('metformin', 0, at(8, 10))],
            'العشاء',
            ['20:00'],
          ),
          'Isha with both doses due': (
            at(20, 5),
            seed(),
            'العشاء',
            ['08:00', '20:00'],
          ),
        };
    for (final MapEntry(key: name, value: (now, events, prayer, times))
        in cases.entries) {
      for (final (lang, size, scale) in [
        ('ar', const Size(360, 640), 2.0),
        ('en', const Size(375, 812), 2.0),
        ('en', const Size(375, 812), 3.0),
      ]) {
        testNow('$name ($lang, ${size.width.round()}x'
            '${size.height.round()}, ${scale}x)', (tester) async {
          await pump(
            tester,
            now,
            events: events,
            lang: lang,
            scale: scale,
            size: size,
            padding: size.height == 640
                ? const FakeViewPadding(top: 24)
                : const FakeViewPadding(top: 47, bottom: 34),
          );
          expect(tester.takeException(), isNull); // no overflow
          final sky = tester.getRect(find.byKey(skyKey));
          expect(
            sky.height,
            greaterThanOrEqualTo(floorOf(tester, prayer, sky) - .5),
          );
          final named = tester.getRect(find.text(prayer));
          expect(sky.intersect(named), named, reason: '$named in $sky');

          final taken = find.text(lang == 'en' ? 'Taken' : 'أخذتها');
          expect(taken, findsNWidgets(times.length));
          for (var i = 0; i < times.length; i++) {
            // Each dose by its own time, then its answer, by scrolling.
            final head = find.text(
              lang == 'en'
                  ? 'Metformin, ${times[i]}'
                  : 'Metformin، ${times[i]}',
            );
            await tester.ensureVisible(head);
            await tester.pumpAndSettle();
            expect(head.hitTestable(), findsOneWidget);
            await tester.ensureVisible(taken.at(i));
            await tester.pumpAndSettle();
            expect(taken.at(i).hitTestable(), findsOneWidget);
          }
          await expectOnScreen(tester); // Prayed, scrolled to
          expect(tester.takeException(), isNull);
        });
      }
    }

    testNow('while it scrolls, a drag scrolls: it never logs Prayed', (
      tester,
    ) async {
      await pump(
        tester,
        at(20, 5),
        lang: 'ar',
        scale: 2,
        size: const Size(360, 640),
        padding: const FakeViewPadding(top: 24),
      );
      final before = (await logged(tester)).length;
      await tester.fling(
        find.byKey(cardKey),
        const Offset(0, -400),
        2500,
        warnIfMissed: false,
      );
      await settle(tester);
      expect(await logged(tester), hasLength(before));
      expect(find.byType(PrayerOpening), findsOneWidget);
    });
  });

  group('the lines under the band yield before the card (round 2)', () {
    /// [f] is hit-testable and wholly on screen, with nothing scrolled.
    void onScreenNow(WidgetTester tester, Finder f, {String? why}) {
      expect(f.hitTestable(), findsOneWidget, reason: why);
      final r = tester.getRect(f.hitTestable());
      final s = tester.view.physicalSize;
      expect(
        Rect.fromLTWH(0, 0, s.width, s.height).intersect(r),
        r,
        reason: why,
      );
    }

    testNow('ar 375x812 1x, Isha with both doses: both answered and Prayed '
        'on screen without a scroll; the lines below scroll, so the swipe '
        'is off (R11)', (tester) async {
      await pump(tester, at(20, 5), lang: 'ar');
      final taken = find.text('أخذتها');
      expect(taken, findsNWidgets(2));
      for (var i = 0; i < 2; i++) {
        onScreenNow(tester, taken.at(i), why: 'dose $i');
      }
      onScreenNow(tester, find.byKey(primaryKey));
      expect(wall(tester).maxScrollExtent, greaterThan(0));
      final before = (await logged(tester)).length;
      await fling(tester, find.byKey(cardKey));
      expect(await logged(tester), hasLength(before));
    });

    for (final (name, events) in [
      ('a dose beneath', seed),
      ('alone', () => [...seed(), took('metformin', 0, at(8, 1))]),
    ]) {
      testNow('ar 360x640 2x, Dhuhr at work, $name: Prayed on screen '
          'without a scroll; Then and the list come after it', (tester) async {
        await pump(
          tester,
          at(12, 0),
          events: events(),
          lang: 'ar',
          arabicDigits: true,
          scale: 2,
          size: const Size(360, 640),
          padding: const FakeViewPadding(top: 24),
        );
        expect(find.text('Work حتى ١٦:٠٠'), findsOneWidget); // the banner
        onScreenNow(tester, find.byKey(primaryKey));
        final prayed = tester.getRect(find.byKey(primaryKey));
        for (final k in [nextKey, listLineKey]) {
          expect(
            tester.getRect(find.byKey(k)).top,
            greaterThanOrEqualTo(prayed.bottom),
            reason: '$k',
          );
        }
        expect(tester.takeException(), isNull);
      });
    }

    for (final (name, now) in [('active', (8, 5)), ('passive', (10, 30))]) {
      testNow('en 375x812 3x, the $name dose card scrolls rather than '
          'overflow (REVIEW 13)', (tester) async {
        await pump(tester, at(now.$1, now.$2), scale: 3);
        expect(tester.takeException(), isNull);
        await expectOnScreen(tester);
        await tap(tester, find.byKey(primaryKey));
        expect((await last(tester)).kind, EventKind.taken);
      });
    }
  });

  group('the swipe is an extra: only on a wall that cannot scroll (R11)', () {
    final dhuhrAlone = [...seed(), took('metformin', 0, at(8, 1))];
    final habit = [
      ...seed(),
      prayed(PrayerId.asr, at(14, 50)),
      took('metformin', 0, at(8, 10)),
      ev(at(16, 1), item('doctor'), EventKind.done, key: key(item('doctor'))),
    ];
    for (final (name, now, events, lang, size, scale, pad) in [
      (
        'a prayer, ar 360x640 2x',
        at(12, 0),
        dhuhrAlone,
        'ar',
        const Size(360, 640),
        2.0,
        const FakeViewPadding(top: 24),
      ),
      (
        'a habit, en 375x812 2x',
        at(16, 5),
        habit,
        'en',
        const Size(375, 812),
        2.0,
        const FakeViewPadding(top: 47, bottom: 34),
      ),
    ]) {
      testNow('$name: the wall can scroll, so a fling scrolls it and logs '
          'nothing', (tester) async {
        await pump(
          tester,
          now,
          events: events,
          lang: lang,
          scale: scale,
          size: size,
          padding: pad,
        );
        expect(wall(tester).maxScrollExtent, greaterThan(0));
        expect(wall(tester).pixels, 0);
        final before = (await logged(tester)).length;
        await fling(tester, find.byKey(cardKey));
        expect(await logged(tester), hasLength(before));
        expect(wall(tester).pixels, greaterThan(0));
      });
    }

    testNow('a still wall: a fling on the prayer logs it, on a habit logs '
        'done', (tester) async {
      await pump(tester, at(12, 0), events: dhuhrAlone);
      expect(wall(tester).maxScrollExtent, 0);
      await fling(tester, find.byKey(cardKey));
      var e = await last(tester);
      expect((e.kind, e.ref), (EventKind.done, prayer(PrayerId.dhuhr)));

      await pump(tester, at(16, 5), events: habit);
      expect(wall(tester).maxScrollExtent, 0);
      await fling(tester, find.byKey(cardKey));
      e = await last(tester);
      expect((e.kind, e.ref), (EventKind.done, item('quran')));
    });

    testNow('a new head card starts the wall at the top', (tester) async {
      await pump(
        tester,
        at(12, 0),
        events: dhuhrAlone,
        lang: 'ar',
        scale: 2,
        size: const Size(360, 640),
        padding: const FakeViewPadding(top: 24),
      );
      final w = wall(tester);
      w.jumpTo(w.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(wall(tester).pixels, greaterThan(0));
      await tap(tester, find.byKey(primaryKey).hitTestable()); // Prayed
      expect((await last(tester)).ref, prayer(PrayerId.dhuhr));
      expect(find.text('قائمة اليوم'), findsOneWidget); // Today's list next
      expect(wall(tester).pixels, 0);
    });

    for (final (name, events) in [
      ('a dose beneath', seed()),
      ('alone', dhuhrAlone),
    ]) {
      testNow('ar 360x640 2x with a 48 dp navigation bar, Dhuhr at work, '
          '$name: no gesture logs by accident; Prayed is reached by '
          'scrolling', (tester) async {
        await pump(
          tester,
          at(12, 0),
          events: events,
          lang: 'ar',
          arabicDigits: true,
          scale: 2,
          size: const Size(360, 640),
          padding: const FakeViewPadding(top: 24, bottom: 48),
        );
        expect(tester.takeException(), isNull);
        final before = (await logged(tester)).length;
        await fling(tester, find.byKey(cardKey));
        for (final dose in find.byKey(beneathKey).evaluate().toList()) {
          await fling(tester, find.byWidget(dose.widget));
        }
        expect(await logged(tester), hasLength(before));
        await expectOnScreen(tester); // scrolled to
        await tap(tester, find.byKey(primaryKey).hitTestable());
        expect((await last(tester)).ref, prayer(PrayerId.dhuhr));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
