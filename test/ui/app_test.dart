import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/day_context_loader.dart';
import 'package:mizan/app/l10n_ext.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/design/tokens.dart';
import 'package:mizan/ui/app.dart';
import 'package:mizan/ui/day/day_screen.dart';
import 'package:mizan/ui/habits/habit_library.dart';
import 'package:mizan/ui/menu_screen.dart';
import 'package:mizan/ui/state/state_screen.dart';
import 'package:mizan/ui/tasks/task_list_screen.dart';
import 'package:mizan/ui/now/now_screen.dart';
import 'package:mizan/ui/onboarding/onboarding_flow.dart';
import 'package:mizan/ui/review/muhasabah_screen.dart';
import 'package:mizan/ui/review/stats_screen.dart';
import 'package:mizan/ui/settings/settings_screen.dart';
import 'package:mizan_engine/mizan_engine.dart';

const _en = [
  'Whole day',
  'Tasks',
  'Habits',
  'My state',
  'Muhasabah',
  'Stats',
  'Settings',
];
const _ar = [
  'اليوم كاملًا',
  'المهام',
  'العادات',
  'حالتي',
  'المحاسبة',
  'الإحصاءات',
  'الإعدادات',
];

const riyadh = GeoLocation(24.7136, 46.6753, 'Asia/Riyadh');

/// Settings whose onboarding flag cannot be read.
class _Unreadable extends SettingsRepository {
  _Unreadable(super.db);
  @override
  Future<bool> onboardingDone() async =>
      throw const FileSystemException('disk I/O error');
}

void main() {
  late MizanDatabase db;
  late SettingsRepository settings;
  setUp(() {
    db = MizanDatabase.forTesting(NativeDatabase.memory());
    settings = SettingsRepository(db);
  });
  tearDown(() => db.close());

  /// Lets the database answer and the providers rebuild.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
    }
  }

  Future<void> write(WidgetTester tester, Future<void> Function() f) async {
    await tester.runAsync(f);
    await settle(tester);
  }

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          // No content to read from the bundle: Now comes up at once.
          contentProvider.overrideWithValue(
            const AsyncData(ContentBundle(seasons: SeasonPack([]), paths: {})),
          ),
        ],
        child: const MizanApp(),
      ),
    );
    await settle(tester);
  }

  /// Now's database streams close on a zero timer: let it run.
  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  }

  BuildContext home(WidgetTester tester) =>
      tester.element(find.byType(HomeGate));

  testWidgets('saving ar flips the whole app to Arabic, right to left', (
    tester,
  ) async {
    await tester.runAsync(() => settings.saveLanguageCode('en'));
    await pumpApp(tester);
    expect(find.text('Language'), findsOneWidget); // onboarding
    expect(Directionality.of(home(tester)), TextDirection.ltr);

    await write(tester, () => settings.saveLanguageCode('ar'));
    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('Language'), findsNothing);
    expect(Directionality.of(home(tester)), TextDirection.rtl);
  });

  testWidgets('Arabic digits on: context.n(12) reads ١٢; lists join with the '
      'language comma', (tester) async {
    await tester.runAsync(() => settings.saveLanguageCode('en'));
    await pumpApp(tester);
    expect(home(tester).n(12), '12');
    expect(home(tester).joinList(['a', 'b']), 'a, b');

    await write(tester, () async {
      await settings.saveArabicDigits(true);
      await settings.saveLanguageCode('ar');
    });
    expect(home(tester).n(12), '١٢');
    expect(home(tester).joinList(['أ', 'ب']), 'أ، ب');
  });

  testWidgets('a number on screen flips with the digit setting', (
    tester,
  ) async {
    Widget at(bool arabic) => Directionality(
      textDirection: TextDirection.ltr,
      child: DigitScope(
        arabic: arabic,
        child: Builder(builder: (context) => Text(context.n(2026))),
      ),
    );
    await tester.pumpWidget(at(false));
    expect(find.text('2026'), findsOneWidget);
    await tester.pumpWidget(at(true));
    expect(find.text('٢٠٢٦'), findsOneWidget);
  });

  testWidgets('theme: the tokens on both themes, no splash, and the saved '
      'mode', (tester) async {
    await pumpApp(tester);
    final theme = Theme.of(home(tester));
    expect(theme.extension<MizanTokens>(), isNotNull);
    expect(theme.splashFactory, NoSplash.splashFactory);
    expect(theme.brightness, Brightness.light);

    await write(tester, () => settings.saveThemeMode('dark'));
    expect(Theme.of(home(tester)).brightness, Brightness.dark);
    expect(Theme.of(home(tester)).extension<MizanTokens>(), isNotNull);
  });

  testWidgets('home: onboarding until it is done, then Now, whose menu mark '
      'opens the menu', (tester) async {
    await tester.runAsync(() async {
      await settings.saveLanguageCode('en');
      await settings.saveLocation(riyadh);
    });
    await pumpApp(tester);
    expect(find.byType(OnboardingFlow), findsOneWidget);
    expect(find.byType(NowScreen), findsNothing);

    await write(tester, settings.setOnboardingDone);
    expect(find.byType(NowScreen), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Menu'));
    await tester.pumpAndSettle();
    expect(find.byType(MenuScreen), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('menu: the 7 destinations in English; each opens and the back '
      'mark returns', (tester) async {
    await tester.runAsync(() async {
      await settings.saveLanguageCode('en');
      await settings.saveLocation(riyadh);
      await settings.setOnboardingDone();
    });
    await pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Menu'));
    await tester.pumpAndSettle();
    for (final label in _en) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    for (final label in _en) {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      if (label == 'Whole day') {
        expect(find.byType(DayScreen), findsOneWidget);
      } else if (label == 'Tasks') {
        expect(find.byType(TaskListScreen), findsOneWidget);
      } else if (label == 'Habits') {
        expect(find.byType(HabitLibrary), findsOneWidget);
      } else if (label == 'My state') {
        expect(find.byType(StateScreen), findsOneWidget);
      } else if (label == 'Settings') {
        expect(find.byType(SettingsScreen), findsOneWidget);
      } else if (label == 'Muhasabah') {
        expect(find.byType(MuhasabahScreen), findsOneWidget);
      } else {
        expect(find.byType(StatsScreen), findsOneWidget, reason: label);
      }
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(MenuScreen), findsOneWidget, reason: label);
    }
    await unmount(tester);
  });

  testWidgets('menu: the 7 destinations in Arabic', (tester) async {
    await tester.runAsync(() async {
      await settings.saveLanguageCode('ar');
      await settings.saveLocation(riyadh);
      await settings.setOnboardingDone();
    });
    await pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('القائمة'));
    await tester.pumpAndSettle();
    for (final label in _ar) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.bySemanticsLabel('رجوع'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(MenuScreen))),
      TextDirection.rtl,
    );
    await unmount(tester);
  });

  testWidgets('onboarding state unreadable: the recovery screen, never a '
      'bare wall', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          settingsRepositoryProvider.overrideWithValue(_Unreadable(db)),
        ],
        child: const MizanApp(),
      ),
    );
    // Through every retry (an Exception is retried, with backoff).
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.byType(RecoveryScreen), findsOneWidget);
    expect(find.text('Export raw data'), findsOneWidget);
  });
}
