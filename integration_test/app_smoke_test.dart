// The app end to end on a device:
//   flutter test integration_test/app_smoke_test.dart -d <device>
// It saves a critical dose, so notifications must be allowed: on Android
// grant them before the run (Docs/app/REVIEW.md), on iOS tap Allow.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/design/clay/wheel.dart';
import 'package:mizan/l10n/app_localizations.dart';
import 'package:mizan/ui/app.dart';
import 'package:mizan/ui/day/day_screen.dart';
import 'package:mizan/ui/editor/item_editor.dart';
import 'package:mizan/ui/now/now_screen.dart';
import 'package:mizan/ui/onboarding/onboarding_flow.dart';
import 'package:mizan/ui/settings/settings_screen.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:path_provider/path_provider.dart';
import 'package:timezone/timezone.dart' as tz;

final en = lookupAppLocalizations(const Locale('en'));
final ar = lookupAppLocalizations(const Locale('ar'));
final arabic = RegExp('[ء-ي]'); // an Arabic letter
const dose = 'Smoke test dose';

/// Pumps until [done]: the database answers in real time.
Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() done, {
  Duration timeout = const Duration(seconds: 30),
}) async {
  final end = DateTime.now().add(timeout);
  while (!done()) {
    if (DateTime.now().isAfter(end)) fail('timed out');
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await tester.pump();
  }
}

bool found(Finder f) => f.evaluate().isNotEmpty;

Future<void> waitFor(
  WidgetTester tester,
  Finder f, {
  Duration timeout = const Duration(seconds: 30),
}) => pumpUntil(tester, () => found(f), timeout: timeout);

Future<void> waitGone(WidgetTester tester, Finder f) =>
    pumpUntil(tester, () => !found(f));

Future<void> press(WidgetTester tester, Finder f) async {
  await waitFor(tester, f);
  await tester.ensureVisible(f.first);
  await tester.pumpAndSettle();
  await tester.tap(f.first);
  await tester.pumpAndSettle();
}

/// Polls [probe] until it holds.
Future<void> until(Future<bool> Function() probe) async {
  for (var i = 0; i < 100; i++) {
    if (await probe()) return;
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
  fail('timed out');
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('onboard in Riyadh, take a dose added for the next minute, see '
      'the day, switch to Arabic: Now is right to left and the notifications '
      'follow', (tester) async {
    // A fresh database each run; the installed app's own data is untouched.
    final dir = await (await getTemporaryDirectory()).createTemp('smoke');
    final services = await launch(
      runApp,
      database: File('${dir.path}/mizan.sqlite'),
      exports: Directory('${dir.path}/exports'),
    );
    addTearDown(() => services?.dispose());

    // 1. Onboarding, with the city typed: no location permission.
    await waitFor(tester, find.byType(OnboardingFlow));
    await press(tester, find.byKey(onboardingNextKey)); // language
    await tester.enterText(
      find.descendant(
        of: find.byKey(citySearchKey),
        matching: find.byType(EditableText),
      ),
      'Riyadh',
    );
    await press(tester, find.text('Riyadh, SA'));
    // Location, then the method, prayers, commitments, habits, extras and
    // the last page, each as it comes.
    final now = find.byType(NowScreen), next = find.byKey(onboardingNextKey);
    while (!found(now)) {
      await pumpUntil(tester, () => found(now) || found(next));
      if (found(next)) await press(tester, next);
    }

    // 2. A critical intake at the next minute, Riyadh time. Within 2
    // minutes of midnight that minute could fall on the next day: wait
    // until midnight has passed.
    final riyadh = tz.getLocation('Asia/Riyadh');
    final t0 = tz.TZDateTime.now(riyadh);
    final midnight = tz.TZDateTime(riyadh, t0.year, t0.month, t0.day + 1);
    if (midnight.difference(t0) <= const Duration(minutes: 2)) {
      await pumpUntil(
        tester,
        () => tz.TZDateTime.now(riyadh).isAfter(midnight),
        timeout: const Duration(minutes: 3),
      );
    }
    await press(tester, find.byKey(addKey));
    await press(tester, find.byKey(kindKey(ItemKind.intake)));
    await press(tester, find.byKey(editorNextKey));
    await tester.enterText(
      find.descendant(
        of: find.byKey(nameFieldKey),
        matching: find.byType(EditableText),
      ),
      dose,
    );
    await press(tester, find.byKey(editorNextKey));
    await press(tester, find.byKey(hasTimeKey(true)));
    await press(tester, find.byKey(editorNextKey));
    final at = tz.TZDateTime.now(riyadh).add(const Duration(minutes: 1));
    final clock = find.byKey(const ValueKey('0-at-clock'));
    await waitFor(tester, clock);
    tester.widget<ClockWheels>(clock).onChanged(at.hour, at.minute);
    await tester.pumpAndSettle();
    while (!found(find.byKey(editorSaveKey))) {
      await press(tester, find.byKey(editorNextKey));
    }
    await press(tester, find.text(en.critical));
    await press(tester, find.byKey(editorSaveKey));
    await waitGone(tester, find.byType(ItemEditor));

    // 3. Its card, once the minute comes.
    await waitFor(
      tester,
      find.text(en.taken),
      timeout: const Duration(minutes: 3),
    );
    expect(find.textContaining(dose), findsWidgets);

    // 4. Taken.
    await press(tester, find.text(en.taken));
    await waitGone(tester, find.text(en.taken));
    final logged = await services!.container.read(eventLogProvider).all();
    expect(logged.last.kind, EventKind.taken);

    // 5. The day view, from the menu.
    await press(tester, find.byKey(menuKey));
    await press(tester, find.text(en.menuWholeDay));
    await waitFor(tester, find.byType(DayScreen));
    expect(find.textContaining(dose), findsWidgets);
    await press(tester, find.bySemanticsLabel(en.back));

    // The notifications as planned in English (Android: the plugin lists
    // its channels and pending notifications).
    final plugin = FlutterLocalNotificationsPlugin();
    final android = plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    Future<String?> criticalChannel() async => (await android!
        .getNotificationChannels())!.firstWhere((c) => c.id == 'critical').name;
    if (android != null) {
      await until(() async => await criticalChannel() == en.channelCritical);
      late List<PendingNotificationRequest> before;
      await until(
        () async => (before = await plugin.pendingNotificationRequests())
            .isNotEmpty,
      );
      debugPrint('smoke: before ${[for (final p in before) p.title]}');
      for (final p in before) {
        expect(p.title, isNot(matches(arabic)));
      }
    }

    // 6. Arabic, from Settings.
    await press(tester, find.text(en.menuSettings));
    await waitFor(tester, find.byType(SettingsScreen));
    await press(tester, find.byKey(languageKey('ar')));
    await waitFor(tester, find.text(ar.menuSettings));
    await press(tester, find.bySemanticsLabel(ar.back)); // the menu
    await press(tester, find.bySemanticsLabel(ar.back)); // Now

    // 7. Now, right to left, in Arabic.
    await waitFor(tester, find.byType(NowScreen));
    await tester.pumpAndSettle();
    expect(
      Directionality.of(tester.element(find.byType(NowScreen))),
      TextDirection.rtl,
    );
    final words = [
      for (final t in tester.widgetList<Text>(
        find.descendant(
          of: find.byType(NowScreen),
          matching: find.byType(Text),
        ),
      ))
        t.data ?? t.textSpan?.toPlainText() ?? '',
    ];
    expect(words.where(arabic.hasMatch), isNotEmpty, reason: '$words');
    expect(words, isNot(contains(en.seeWholeDay)));

    // The notifications follow the language: the channels are renamed and
    // everything pending is rescheduled in Arabic.
    if (android != null) {
      await until(() async => await criticalChannel() == ar.channelCritical);
      late List<PendingNotificationRequest> after;
      await until(() async {
        after = await plugin.pendingNotificationRequests();
        return after.isNotEmpty &&
            after.every((p) => arabic.hasMatch(p.title ?? ''));
      });
      debugPrint('smoke: after ${[for (final p in after) p.title]}');
    }
  });
}
