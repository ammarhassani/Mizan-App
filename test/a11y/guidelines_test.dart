// The accessibility guard (plan 06, Task 9): every screen in en and ar,
// light and dark, against Flutter's tap-target, label and contrast
// guidelines; every screen at 2x Arabic on a small phone; reduce motion.
// It runs in the default `flutter test`, so a later redesign meets it too.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/design/clay/slab.dart' show Tap;
import 'package:mizan/l10n/app_localizations.dart';
import 'package:mizan/services/location_service.dart' show GeoPermission;
import 'package:mizan/services/platform_service.dart';
import 'package:mizan/ui/axioms/axiom_list.dart';
import 'package:mizan/ui/day/day_screen.dart' show lineKey;
import 'package:mizan/ui/editor/item_editor.dart';
import 'package:mizan/ui/habits/habit_library.dart';
import 'package:mizan/ui/habits/habit_screen.dart';
import 'package:mizan/ui/menu_screen.dart';
import 'package:mizan/ui/now/now_screen.dart';
import 'package:mizan/ui/onboarding/onboarding_flow.dart';
import 'package:mizan/ui/review/muhasabah_screen.dart';
import 'package:mizan/ui/review/stats_screen.dart';
import 'package:mizan/ui/settings/data_screen.dart';
import 'package:mizan/ui/settings/notification_settings.dart';
import 'package:mizan/ui/settings/reliability_screen.dart';
import 'package:mizan/ui/settings/settings_screen.dart';
import 'package:mizan/ui/state/state_screen.dart';
import 'package:mizan/ui/tasks/task_list_screen.dart';
import 'package:mizan/ui/wall.dart' show BackMark;
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../ui/axioms/axiom_test.dart' show open, testAxiom;
import '../ui/day/day_screen_test.dart' show openDay;
import '../ui/editor/item_editor_test.dart' as editor;
import '../ui/now/now_screen_test.dart' hide main;
import '../ui/now/todays_list_test.dart' show listDay, listItems;
import '../ui/onboarding/onboarding_test.dart' as onboarding;
import '../ui/review/muhasabah_test.dart' show fajrs;
import '../ui/review/stats_test.dart' show duha, duhaDone;
import '../ui/settings/reliability_test.dart' show FakeMaker;
import '../ui/settings/settings_test.dart' show pumpSettings;
import '../ui/tasks/task_list_test.dart' as tasks;

/// The language, text scale and size of the phone a screen is shown on.
typedef Phone = ({String lang, double scale, Size size});

/// Run on each page shown: [primary] is its primary action. It ends by
/// tapping it, which moves a flow of pages on.
typedef Check = Future<void> Function(String page, Finder primary);

/// Opens a screen on a phone, then [Check]s it (each page of a flow).
typedef Visit = Future<void> Function(WidgetTester t, Phone p, Check check);

Future<void> _app(
  WidgetTester t,
  Phone p,
  tz.TZDateTime now, {
  List<Item>? items,
  List<LogEvent>? events,
}) => pump(
  t,
  now,
  items: items,
  events: events,
  lang: p.lang,
  scale: p.scale,
  size: p.size,
);

/// Every screen, opened by its own tests' helpers.
final screens = <String, Visit>{
  'now: a dose card': (t, p, check) async {
    await _app(t, p, at(8, 5));
    await check('', find.byKey(primaryKey));
  },
  'now: a prayer card': (t, p, check) async {
    await _app(t, p, at(12, 0));
    await check('', find.byKey(primaryKey));
  },
  'now: the end card': (t, p, check) async {
    await _app(
      t,
      p,
      at(8, 5),
      events: [...seed(), took('metformin', 0, at(8, 1))],
    );
    // Today's list comes last before the end: set aside.
    await _press(t, find.text(lookupAppLocalizations(Locale(p.lang)).notNow));
    await check('', find.byKey(primaryKey));
  },
  "now: today's list open": (t, p, check) async {
    await _app(t, p, at(8, 5), items: listItems(), events: listDay());
    await _press(t, find.byKey(primaryKey)); // Open the list
    await check('', find.byKey(primaryKey)); // Show less
  },
  'the day view': (t, p, check) async {
    await openDay(t, at(8, 5), lang: p.lang, scale: p.scale, size: p.size);
    await check(
      '',
      find
          .descendant(
            of: find.byKey(lineKey(key(item('vitamin_d')))),
            matching: find.byType(Tap),
          )
          .first,
    );
  },
  "the editor's timing step": (t, p, check) async {
    await _app(t, p, at(8, 5));
    await editor.press(t, addKey);
    await editor.press(t, kindKey(ItemKind.intake));
    await editor.next(t);
    await editor.typeName(t, p.lang == 'en' ? 'Vitamin C' : 'فيتامين سي');
    await editor.next(t);
    await editor.press(t, hasTimeKey(true));
    await editor.next(t);
    await check('', find.byKey(editorNextKey));
  },
  'commitments': (t, p, check) async {
    await _app(t, p, at(8, 5));
    await open(t, const AxiomList());
    await check('', find.byKey(addCommitmentKey));
  },
  'tasks': (t, p, check) async {
    await _app(t, p, at(8, 5), items: tasks.items());
    await open(t, const TaskListScreen());
    await check('', find.byKey(newTaskKey));
  },
  'the habit library': (t, p, check) async {
    await _app(t, p, at(8, 5));
    await open(t, const HabitLibrary());
    await check('', find.byKey(ownHabitKey));
  },
  'a habit': (t, p, check) async {
    await _app(t, p, at(8, 5));
    await open(t, const HabitScreen('quran'));
    await check('', find.byKey(modeKey(ItemMode.noNumbers)));
  },
  'my state': (t, p, check) async {
    await _app(t, p, at(12, 0));
    await open(t, const StateScreen());
    await check('', find.byKey(excusedKey));
  },
  'onboarding': (t, p, check) async {
    await onboarding.pumpFlow(
      t,
      lang: p.lang,
      permission: GeoPermission.denied,
      scale: p.scale,
      size: p.size,
    );
    var page = 0;
    while (find.byType(OnboardingFlow).evaluate().isNotEmpty) {
      page++;
      if (find.byKey(citySearchKey).evaluate().isNotEmpty) {
        final (q, label) = p.lang == 'en'
            ? ('Riyadh', 'Riyadh, SA')
            : ('الرياض', 'الرياض، SA');
        await onboarding.typeCity(t, q);
        await onboarding.tapText(t, label);
      }
      await check('page $page', find.byKey(onboardingNextKey));
    }
    expect(page, 8);
  },
  'settings': (t, p, check) async {
    await pumpSettings(t, lang: p.lang, scale: p.scale, size: p.size);
    await open(t, const SettingsScreen());
    await check('', find.byKey(prayerRowKey));
  },
  'notification settings': (t, p, check) async {
    await pumpSettings(t, lang: p.lang, scale: p.scale, size: p.size);
    await open(t, const NotificationSettingsScreen());
    await check('', find.byKey(adhanKey(PrayerId.fajr)));
  },
  'reliability': (t, p, check) async {
    await pumpSettings(
      t,
      lang: p.lang,
      scale: p.scale,
      size: p.size,
      extra: [platformServiceProvider.overrideWithValue(FakeMaker('samsung'))],
    );
    await open(t, const ReliabilityScreen());
    await check('', find.byKey(batteryKey));
  },
  'your data': (t, p, check) async {
    await _app(t, p, at(12, 0));
    await open(t, const DataScreen());
    // Import first asks, on a page of its own: no file is touched.
    await check('', find.byKey(importKey));
  },
  'muhasabah': (t, p, check) async {
    await _app(
      t,
      p,
      at(22, 0),
      events: [
        ...seed(),
        ...fajrs(),
        prayed(PrayerId.fajr, at(5, 30)),
        took('metformin', 0, at(8, 2)),
        prayed(PrayerId.dhuhr, at(12, 0)),
      ],
    );
    await open(t, const MuhasabahScreen());
    await check('', find.byType(BackMark)); // a page to read
  },
  'stats': (t, p, check) async {
    await _app(
      t,
      p,
      at(22, 0),
      items: [...fixture(), duha],
      events: [...seed(), ...duhaDone()],
    );
    await open(t, const StatsScreen());
    await check('', find.byType(BackMark)); // a page to read
  },
};

/// [f] scrolled to, wholly on screen and hit-testable, then tapped.
Future<void> _press(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  final hit = f.hitTestable();
  expect(hit, findsOneWidget, reason: 'not reachable: $f');
  final r = t.getRect(hit);
  final screen = Offset.zero & t.view.physicalSize / t.view.devicePixelRatio;
  expect(screen.intersect(r), r, reason: '$f at $r is off screen');
  await tap(t, hit);
}

/// [guidelines] on what is on screen now, light and dark; every failure
/// reported at once.
Future<void> meets(
  WidgetTester t,
  String where,
  List<AccessibilityGuideline> guidelines,
) async {
  final failures = <String>[];
  for (final b in Brightness.values) {
    t.platformDispatcher.platformBrightnessTestValue = b;
    await t.pumpAndSettle();
    for (final g in guidelines) {
      final r = await g.evaluate(t);
      if (!r.passed) failures.add('${b.name}, ${g.description}:\n${r.reason}');
    }
  }
  t.platformDispatcher.clearPlatformBrightnessTestValue();
  await t.pumpAndSettle();
  expect(failures, isEmpty, reason: where);
}

/// A phone's width, and tall enough for the longest screen (stats in
/// Arabic, the day's list) to be wholly on it: the guidelines see every
/// control, not only the first screenful.
const tall = Size(375, 2400);

/// Each screen in English and Arabic, light and dark.
void guard(List<AccessibilityGuideline> guidelines) {
  for (final MapEntry(key: name, value: visit) in screens.entries) {
    for (final lang in ['en', 'ar']) {
      testAxiom('$name ($lang)', (t) async {
        addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
        await visit(t, (lang: lang, scale: 1, size: tall), (
          page,
          primary,
        ) async {
          await meets(t, '$name $lang $page', guidelines);
          await _press(t, primary);
        });
      });
    }
  }
}

void main() {
  // First, before a test loads the real faces: in the test font every glyph
  // is a solid box, so the guideline reads each text's own colour on its
  // ground. In Readex Pro at 1x a thin stroke (Arabic most) or a link's
  // hairline underline is mostly anti-aliased edge, and its histogram
  // measures that blend instead: 2.2:1 for ink that is 10.7:1 on the wall.
  group('text contrast', () {
    setUpAll(() => loadContentAndFonts(fonts: false));
    guard([textContrastGuideline]);
  });

  group('tap targets and labels', () {
    setUpAll(loadContentAndFonts);
    guard([
      androidTapTargetGuideline,
      iOSTapTargetGuideline,
      labeledTapTargetGuideline,
    ]);
  });

  group('every screen at 2× Arabic, 360×640', () {
    setUpAll(loadContentAndFonts);
    for (final MapEntry(key: name, value: visit) in screens.entries) {
      testAxiom(name, (t) async {
        const p = (lang: 'ar', scale: 2.0, size: Size(360, 640));
        await visit(t, p, (page, primary) async {
          expect(t.takeException(), isNull, reason: '$name $page');
          await _press(t, primary);
          expect(t.takeException(), isNull, reason: '$name $page');
        });
      });
    }
  });

  group('reduce motion', () {
    setUpAll(loadContentAndFonts);
    testAxiom('has no frames', (t) async {
      t.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(t.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await pump(t, at(8, 5));

      // A screen pushed: in place after one frame, nothing animating.
      await t.tap(find.byKey(menuKey));
      await t.pump();
      expect(find.byType(MenuScreen).hitTestable(), findsOneWidget);
      expect(t.binding.transientCallbackCount, 0);
      await tap(t, find.byType(BackMark));

      // A Now card logged: once the write lands (no time passing), the
      // next card is on the wall, the moment's words stand still over it,
      // and nothing is animating.
      expect(find.text('Metformin'), findsOneWidget);
      await t.tap(find.byKey(primaryKey)); // Taken
      await land(t);
      expect(find.text('Metformin'), findsNothing);
      expect(find.byKey(momentKey), findsOneWidget);
      expect(t.binding.transientCallbackCount, 0);
      await t.pump(const Duration(seconds: 1)); // then gone
      expect(find.byKey(momentKey), findsNothing);
    });
  });
}
