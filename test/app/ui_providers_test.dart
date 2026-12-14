import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override, ProviderListenable;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/day_context_loader.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/app/ui_providers.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/enrollment_repository.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../fakes.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late MizanDatabase db;
  late SettingsRepository settings;
  setUp(() {
    db = MizanDatabase.forTesting(NativeDatabase.memory());
    settings = SettingsRepository(db);
    addTearDown(db.close);
  });

  ProviderContainer container([List<Override> overrides = const []]) {
    final c = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db), ...overrides],
    );
    addTearDown(c.dispose);
    return c;
  }

  /// Holds [p] live and waits for a value that passes [ok].
  Future<T> settled<T>(
    ProviderContainer c,
    ProviderListenable<AsyncValue<T>> p,
    bool Function(T) ok,
  ) {
    c.listen(p, (_, _) {});
    return eventually(() {
      final v = c.read(p);
      return v.hasValue && !v.isLoading && ok(v.requireValue)
          ? v.requireValue
          : null;
    });
  }

  void deviceLocale(Locale l) {
    binding.platformDispatcher.localeTestValue = l;
    addTearDown(binding.platformDispatcher.clearLocaleTestValue);
  }

  test('language: an Arabic device starts in Arabic; a saved language '
      'wins', () async {
    deviceLocale(const Locale('ar', 'SA'));
    final c = container();
    await settled(c, languageProvider, (l) => l == const Locale('ar'));
    await settings.saveLanguageCode('en');
    await settled(c, languageProvider, (l) => l == const Locale('en'));
  });

  test('language: any other device language starts in English', () async {
    deviceLocale(const Locale('fr', 'FR'));
    final c = container();
    await settled(c, languageProvider, (l) => l == const Locale('en'));
    await settings.saveLanguageCode('ar');
    await settled(c, languageProvider, (l) => l == const Locale('ar'));
  });

  test('digits, theme, onboarding, haptics, wellbeing check, notification '
      'prefs: defaults, then each follows a save', () async {
    final c = container();
    await settled(c, arabicDigitsProvider, (v) => !v);
    await settled(c, themeModeProvider, (v) => v == ThemeMode.system);
    await settled(c, onboardingDoneProvider, (v) => !v);
    await settled(c, hapticsProvider, (v) => v);
    await settled(c, wellbeingCheckProvider, (v) => v);
    final prefs = await settled(c, notificationPrefsProvider, (_) => true);
    expect(prefs.toJson(), NotificationPrefs.defaults().toJson());

    await settings.saveArabicDigits(true);
    await settings.saveThemeMode('dark');
    await settings.setOnboardingDone();
    await settings.saveHaptics(false);
    await settings.saveWellbeingCheck(false);
    await settings.saveNotificationPrefs(
      NotificationPrefs.defaults().copyWith(calmMode: true),
    );
    await settled(c, arabicDigitsProvider, (v) => v);
    await settled(c, themeModeProvider, (v) => v == ThemeMode.dark);
    await settled(c, onboardingDoneProvider, (v) => v);
    await settled(c, hapticsProvider, (v) => !v);
    await settled(c, wellbeingCheckProvider, (v) => !v);
    await settled(c, notificationPrefsProvider, (p) => p.calmMode);
  });

  test('theme mode is stored as system|light|dark; a corrupt value reads as '
      'system', () async {
    await settings.saveThemeMode('light');
    final row = await db
        .customSelect("SELECT json FROM settings_kv WHERE key = 'themeMode'")
        .getSingle();
    expect(row.read<String>('json'), '"light"');
    expect(await settings.themeMode(), 'light');
    final c = container();
    await settled(c, themeModeProvider, (m) => m == ThemeMode.light);
    expect(() => settings.saveThemeMode('sepia'), throwsArgumentError);
    await db.customStatement(
      "UPDATE settings_kv SET json = '\"sepia\"' WHERE key = 'themeMode'",
    );
    expect(await settings.themeMode(), 'system');
    await settled(container(), themeModeProvider, (m) => m == ThemeMode.system);
  });

  test('enrollments: a live map by item id', () async {
    final c = container();
    await settled(c, enrollmentsProvider, (m) => m.isEmpty);
    await c
        .read(enrollmentRepositoryProvider)
        .enroll(
          const PathEnrollment(
            itemId: 'h1',
            pathId: 'quran',
            contentVersion: 1,
            floor: 1,
            startedOn: CivilDate(2026, 12, 14),
          ),
        );
    final m = await settled(c, enrollmentsProvider, (m) => m.isNotEmpty);
    expect(m['h1']!.pathId, 'quran');
    expect(m['h1']!.startedOn, const CivilDate(2026, 12, 14));
    expect(await EnrollmentRepository(db).all(), hasLength(1));
  });

  test('nowView: now in the location zone, the queue, and the day it was '
      'built from; it follows the clock', () async {
    initEngineTimeZones();
    await settings.saveLocation(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
    );
    final clock = FakeClock(tz.TZDateTime.utc(2026, 12, 14, 9)); // 12:00 AST
    final c = container([
      clockProvider.overrideWithValue(clock),
      contentProvider.overrideWithValue(
        const AsyncData(ContentBundle(seasons: SeasonPack([]), paths: {})),
      ),
    ]);
    final v = await settled(c, nowViewProvider, (_) => true);
    expect(v.now.location.name, 'Asia/Riyadh');
    expect(v.now.isAtSameMomentAs(clock.now()), isTrue);
    expect(v.ctx.mizanDay, const CivilDate(2026, 12, 14));
    expect(v.queue.cards.first.ref, ItemRef.prayer(PrayerId.dhuhr));

    clock.advance(const Duration(hours: 1));
    final later = await settled(
      c,
      nowViewProvider,
      (x) => x.now.isAtSameMomentAs(clock.now()),
    );
    expect(later.ctx.mizanDay, const CivilDate(2026, 12, 14));
  });
}
