import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/repos/enrollment_repository.dart';
import '../data/repos/settings_repository.dart';
import 'novelty.dart';
import 'providers.dart';

/// [read] from the settings, again after every settings write (as
/// [dayClockProvider] does: listening before the read, so no write slips
/// between them).
StreamProvider<T> _setting<T>(Future<T> Function(SettingsRepository) read) =>
    StreamProvider<T>((ref) {
      final s = ref.watch(settingsRepositoryProvider);
      final sub = s.watch().listen((_) => ref.invalidateSelf());
      ref.onDispose(sub.cancel);
      return Stream.fromFuture(read(s));
    }, retry: appRetry);

/// The saved language; until one is saved, the device's: Arabic on an
/// Arabic device, English on any other.
final languageProvider = _setting<Locale>((s) async {
  final code =
      await s.languageCode() ??
      WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  return Locale(code == 'ar' ? 'ar' : 'en');
});

/// Numbers in Arabic-Indic digits; read through `context.n`.
final arabicDigitsProvider = _setting((s) => s.arabicDigits());
final themeModeProvider = _setting(
  (s) async => ThemeMode.values.byName(await s.themeMode()),
);
final onboardingDoneProvider = _setting((s) => s.onboardingDone());

/// The saved prayer settings cannot be read: Settings asks for a review.
final prayerSettingsCorruptProvider = _setting(
  (s) => s.prayerSettingsCorrupt(),
);
final notificationPrefsProvider = _setting((s) => s.notificationPrefs());
final hapticsProvider = _setting((s) => s.haptics());
final wellbeingCheckProvider = _setting((s) => s.wellbeingCheck());
final stepUpDeclinesProvider = _setting((s) => s.stepUpDeclines());

/// The prayers the user keeps: habit anchors are suggested from these.
final keptPrayersProvider = _setting((s) => s.keptPrayers());

final enrollmentRepositoryProvider = Provider(
  (ref) => EnrollmentRepository(ref.watch(databaseProvider)),
);

/// Path enrollments by item id, live.
final enrollmentsProvider = StreamProvider(
  (ref) => ref.watch(enrollmentRepositoryProvider).watchAll(),
  retry: appRetry,
);

/// The first day of use (spec §6.16), read once: onboarding stores it; an
/// install from before that stores its fallback here, one write ever.
final firstDayProvider = FutureProvider<CivilDate>((ref) async {
  final clock = ref.watch(clockProvider);
  final day = await ref.read(dayClockProvider.future);
  return ref
      .read(settingsRepositoryProvider)
      .firstDay(day.mizanDayOf(tz.TZDateTime.from(clock.now(), day.loc.zone)));
}, retry: appRetry);

/// What the Now screen draws from: the instant (in the location's zone), the
/// queue, and the day it was built from.
class NowView {
  const NowView(this.now, this.queue, this.ctx);
  final tz.TZDateTime now;
  final NowQueue queue;
  final DayContext ctx;
}

/// The Now queue, rebuilt when items, events or settings change and
/// recomputed at every minute boundary from the same snapshot, with the
/// instant and the day it was built from. The one source for Now.
final nowViewProvider = StreamProvider<NowView>((ref) async* {
  final clock = ref.watch(clockProvider);
  final declines = ref.watch(stepUpDeclinesProvider.future);
  final loader = await ref.watch(dayContextLoaderProvider.future);
  final first = await ref.watch(firstDayProvider.future);
  final noDeclines = await declines;
  NowView at(tz.TZDateTime t) {
    final now = tz.TZDateTime.from(t, loader.clock.loc.zone);
    final ctx = loader.load(loader.clock.mizanDayOf(now));
    return NowView(
      now,
      buildNowQueue(
        now,
        ctx,
        // The fresh-start card is new content: held in the novelty window.
        freshStartAllowed: noveltyAllows(
          firstDay: first,
          today: ctx.mizanDay,
          lastIntroduced: lastIntroducedOn(ctx.events, noDeclines),
        ),
      ),
      ctx,
    );
  }

  yield at(clock.now());
  // yield*, not await-for: a rebuild must be able to cancel it at once.
  yield* clock.ticks.map(at);
}, retry: appRetry);

/// Whether a new offer (a step-up) may show now: the 90-day novelty window
/// (spec §6.16). The next rung after a completion is not gated by this.
final noveltyOpenProvider = FutureProvider<bool>((ref) async {
  final view = ref.watch(nowViewProvider).value;
  if (view == null) return false;
  final declines = await ref.watch(stepUpDeclinesProvider.future);
  final first = await ref.watch(firstDayProvider.future);
  return noveltyAllows(
    firstDay: first,
    today: view.ctx.mizanDay,
    lastIntroduced: lastIntroducedOn(view.ctx.events, declines),
  );
}, retry: appRetry);
