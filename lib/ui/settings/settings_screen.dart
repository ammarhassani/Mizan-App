import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/ui_providers.dart';
import '../../data/repos/settings_repository.dart';
import '../../design/look.dart';
import '../../design/route.dart';
import '../../design/tokens.dart';
import '../axioms/axiom_list.dart';
import '../wall.dart';
import 'data_screen.dart';
import 'location_screen.dart';
import 'notification_settings.dart';
import 'prayer_settings.dart';

const reviewPrayerKey = ValueKey('settings-review');
const prayerRowKey = ValueKey('settings-prayer');
const locationRowKey = ValueKey('settings-location');
const notificationsRowKey = ValueKey('settings-notifications');
const commitmentsRowKey = ValueKey('settings-commitments');
const dataRowKey = ValueKey('settings-data');
const hapticsKey = ValueKey('settings-haptics');
const calmKey = ValueKey('settings-calm');
const wellbeingKey = ValueKey('settings-wellbeing');
const muhasabahKey = ValueKey('settings-muhasabah');
Key languageKey(String code) => ValueKey('settings-language-$code');
Key digitsKey(bool arabic) => ValueKey('settings-digits-$arabic');
Key themeKey(String mode) => ValueKey('settings-theme-$mode');
Key hijriKey(int days) => ValueKey('settings-hijri-$days');

/// [v] with its sign: +1, 0, -1.
String signed(int v) => v > 0 ? '+$v' : '$v';

/// A settings group: its [title], then [control].
List<Widget> section(Look look, String title, Widget control) => [
  look.gap(6),
  look.text(title, look.t.body, weight: FontWeight.w600),
  look.gap(2),
  control,
];

/// [write] to the settings, then the notifications re-planned at once: their
/// wording, times and language follow. False when the write failed.
Future<bool> saveAndReplan(
  WidgetRef ref,
  Future<void> Function(SettingsRepository) write,
) async {
  try {
    await write(ref.read(settingsRepositoryProvider));
  } catch (e) {
    debugPrint('Mizan: saving a setting failed: $e');
    return false;
  }
  unawaited(ref.read(notificationSchedulerProvider).runNow());
  return true;
}

/// The prayer settings as saved (the fallback if unreadable), changed by [f].
Future<void> editPrayer(
  WidgetRef ref,
  PrayerSettings Function(PrayerSettings) f,
) => saveAndReplan(
  ref,
  (s) async => s.savePrayerSettings(
    f(await s.prayerSettings() ?? fallbackPrayerSettings),
  ),
);

Future<void> editPrefs(
  WidgetRef ref,
  NotificationPrefs Function(NotificationPrefs) f,
) => saveAndReplan(
  ref,
  (s) async => s.saveNotificationPrefs(f(await s.notificationPrefs())),
);

/// Settings (spec §6.17): where prayer settings, the location,
/// notifications and the commitments live, and the app's own: the Hijri
/// date, language, digits, theme, haptics, Calm mode and the gentle
/// questions.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider).value;
    final digits = ref.watch(arabicDigitsProvider).value;
    final theme = ref.watch(themeModeProvider).value;
    final haptics = ref.watch(hapticsProvider).value;
    final wellbeing = ref.watch(wellbeingCheckProvider).value;
    final prefs = ref.watch(notificationPrefsProvider).value;
    final corrupt = ref.watch(prayerSettingsCorruptProvider).value;
    final prayer = ref.watch(dayClockProvider).value?.settings;
    if (lang == null ||
        digits == null ||
        theme == null ||
        haptics == null ||
        wellbeing == null ||
        prefs == null ||
        corrupt == null ||
        prayer == null) {
      return const WallScreen(children: []);
    }
    final look = Look.of(context), t = look.t, l = context.l10n;
    final repo = ref.read(settingsRepositoryProvider);
    void go(WidgetBuilder b) =>
        Navigator.push(context, ClayRoute<void>(context, builder: b));

    return WallScreen(
      children: [
        look.text(l.menuSettings, t.title, weight: FontWeight.w600),
        look.gap(4),
        // Unreadable settings are never used in silence (plan 02).
        if (corrupt) ...[
          look.row(
            Glyph.opening,
            l.settingsReview,
            () => go((_) => const PrayerSettingsScreen()),
            key: reviewPrayerKey,
          ),
          look.text(l.settingsReviewNote, t.secondary, color: look.muted),
          look.gap(4),
        ],
        look.row(
          Glyph.opening,
          l.settingsPrayer,
          () => go((_) => const PrayerSettingsScreen()),
          key: prayerRowKey,
        ),
        look.row(
          Glyph.tent,
          l.settingsLocation,
          () => go((_) => const LocationScreen()),
          key: locationRowKey,
        ),
        look.row(
          Glyph.pennant,
          l.settingsNotifications,
          () => go((_) => const NotificationSettingsScreen()),
          key: notificationsRowKey,
        ),
        look.row(
          Glyph.beam,
          l.menuCommitments,
          () => go((_) => const AxiomList()),
          key: commitmentsRowKey,
        ),
        look.row(
          Glyph.menu,
          l.settingsData,
          () => go((_) => const DataScreen()),
          key: dataRowKey,
        ),
        ...section(
          look,
          l.onboardingLanguageTitle,
          look.choices(
            [('ar', l.languageArabic), ('en', l.languageEnglish)],
            (c) => c == lang.languageCode,
            (c) => saveAndReplan(ref, (s) => s.saveLanguageCode(c)),
            keyOf: languageKey,
          ),
        ),
        ...section(
          look,
          l.settingsDigits,
          look.choices(
            [(false, l.digitsWestern), (true, l.digitsArabic)],
            (a) => a == digits,
            (a) => saveAndReplan(ref, (s) => s.saveArabicDigits(a)),
            keyOf: digitsKey,
          ),
        ),
        ...section(
          look,
          l.settingsHijri,
          look.choices(
            [
              for (var d = -2; d <= 2; d++)
                (d, d == 0 ? l.hijriAsCalculated : context.n(signed(d))),
            ],
            (d) => d == prayer.hijriOffsetDays,
            (d) => editPrayer(ref, (p) => p.copyWith(hijriOffsetDays: d)),
            keyOf: hijriKey,
          ),
        ),
        ...section(
          look,
          l.settingsTheme,
          look.choices(
            [
              ('system', l.themeSystem),
              ('light', l.themeLight),
              ('dark', l.themeDark),
            ],
            (m) => m == theme.name,
            repo.saveThemeMode,
            keyOf: themeKey,
          ),
        ),
        look.gap(6),
        look.toggle(
          l.settingsCalm,
          prefs.calmMode,
          () => editPrefs(ref, (p) => p.copyWith(calmMode: !p.calmMode)),
          key: calmKey,
        ),
        look.gap(1),
        look.text(l.settingsCalmNote, t.secondary, color: look.muted),
        look.gap(4),
        look.toggle(
          l.settingsMuhasabah,
          prefs.muhasabahReminder,
          () => editPrefs(
            ref,
            (p) => p.copyWith(muhasabahReminder: !p.muhasabahReminder),
          ),
          key: muhasabahKey,
        ),
        look.gap(4),
        look.toggle(
          l.settingsHaptics,
          haptics,
          () => repo.saveHaptics(!haptics),
          key: hapticsKey,
        ),
        look.gap(4),
        look.toggle(
          l.settingsWellbeing,
          wellbeing,
          () => repo.saveWellbeingCheck(!wellbeing),
          key: wellbeingKey,
        ),
      ],
    );
  }
}
