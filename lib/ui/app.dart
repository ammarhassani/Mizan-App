import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override, ProviderListenable;

import '../app/bootstrap.dart';
import '../app/l10n_ext.dart';
import '../app/providers.dart';
import '../app/ui_providers.dart';
import '../design/route.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../services/backup_service.dart';
import 'now/now_screen.dart';
import 'onboarding/onboarding_flow.dart';
import 'review/muhasabah_screen.dart';
import 'settings/data_screen.dart' show filePortsProvider;
import 'wall.dart';

export 'wall.dart';

/// Boots and shows the app. Any failure, a corrupt row in the history
/// included, shows [RecoveryScreen] instead: never a blank screen, in the
/// saved language while the settings can still be read, else the device's.
/// Its Try again launches afresh. Returns the services it booted, if it got
/// that far.
Future<MizanServices?> launch(
  void Function(Widget app) show, {
  File? database,
  Directory? exports,
  List<Override> overrides = const [],
}) async {
  MizanServices? services;
  File? dbFile;
  Directory? outDir;
  try {
    dbFile = database ?? await defaultDatabaseFile();
    outDir = exports ?? await defaultExportDir();
    services = await boot(
      database: dbFile,
      exports: outDir,
      overrides: overrides,
    );
    final c = services.container;
    // Held for the app's lifetime, as boot holds the scheduler: Riverpod
    // pauses a provider nobody listens to, a paused stream never answers,
    // and a paused drift query stream would block the database's close (an
    // import closes it).
    Future<Object?> ready(ProviderListenable<Future<Object?>> p) =>
        c.listen(p, (_, _) {}).read();

    // Every row is read once here, so a corrupt one stops the boot instead
    // of a screen. It also warms the caches, and the first frame comes up in
    // the saved language.
    await Future.wait([
      ready(itemsProvider.future),
      ready(eventsProvider.future),
      ready(enrollmentsProvider.future),
      ready(languageProvider.future),
    ]);
    show(UncontrolledProviderScope(container: c, child: const MizanApp()));
  } catch (e, st) {
    debugPrint('Mizan could not start: $e\n$st');
    final (s, f, o) = (services, dbFile, outDir);
    // The rows when the database opens; when it will not, the file itself.
    Future<File> copy() => BackupService.exportRawFile(f!, o!);
    final Future<File> Function()? export = s != null
        ? () async {
            try {
              return await s.container
                  .read(backupServiceProvider)
                  .exportRawRows();
            } catch (_) {
              return copy();
            }
          }
        : f != null && o != null && f.existsSync()
        ? copy
        : null;
    Locale? saved;
    try {
      // Never held up for long: the screen comes first.
      final code = await s?.container
          .read(settingsRepositoryProvider)
          .languageCode()
          .timeout(const Duration(seconds: 2));
      if (code != null) saved = Locale(code == 'ar' ? 'ar' : 'en');
    } catch (_) {
      // Unreadable or slow: the device's language.
    }
    show(
      mizanMaterialApp(
        locale: saved,
        home: RecoveryScreen(
          exportRaw: export,
          asFile: s == null,
          share: s?.container.read(filePortsProvider).share,
          retry: () {
            s?.dispose();
            unawaited(
              launch(
                show,
                database: database,
                exports: exports,
                overrides: overrides,
              ),
            );
          },
        ),
      ),
    );
  }
  return services;
}

ThemeData _theme(Brightness b) => ThemeData(
  brightness: b,
  fontFamily: textFont,
  extensions: [MizanTokens.defaults()],
  splashFactory: NoSplash.splashFactory,
);

/// MaterialApp as plumbing only: the tokens on both themes, no splash, the
/// two languages. With no [locale], the device's.
MaterialApp mizanMaterialApp({
  Locale? locale,
  ThemeMode themeMode = ThemeMode.system,
  TransitionBuilder? builder,
  required Widget home,
}) => MaterialApp(
  locale: locale,
  themeMode: themeMode,
  theme: _theme(Brightness.light),
  darkTheme: _theme(Brightness.dark),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: builder,
  home: home,
);

/// The app in the saved language, theme and digits.
class MizanApp extends ConsumerWidget {
  const MizanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final arabicDigits = ref.watch(arabicDigitsProvider).value ?? false;
    return mizanMaterialApp(
      locale: ref.watch(languageProvider).value,
      themeMode: ref.watch(themeModeProvider).value ?? ThemeMode.system,
      builder: (context, child) =>
          DigitScope(arabic: arabicDigits, child: child!),
      home: const HomeGate(),
    );
  }
}

/// Onboarding until it is done, then Now.
class HomeGate extends ConsumerWidget {
  const HomeGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      switch (ref.watch(onboardingDoneProvider)) {
        // Unreadable even after the retries: never a bare wall.
        AsyncError() => RecoveryScreen(
          exportRaw: () => ref.read(backupServiceProvider).exportRawRows(),
          share: ref.read(filePortsProvider).share,
          retry: () => ref.invalidate(onboardingDoneProvider),
        ),
        AsyncData(value: false) => const OnboardingFlow(),
        AsyncData(value: true) => const _NotificationOpens(child: NowScreen()),
        _ => const WallScreen(children: []), // settings still loading
      };
}

/// Opens the screen a tapped notification asked for, over [child]: the
/// evening muhasabah reminder opens the muhasabah.
class _NotificationOpens extends ConsumerStatefulWidget {
  const _NotificationOpens({required this.child});
  final Widget child;

  @override
  ConsumerState<_NotificationOpens> createState() => _NotificationOpensState();
}

class _NotificationOpensState extends ConsumerState<_NotificationOpens> {
  late final _opens = ref.read(notificationOpensProvider);

  @override
  void initState() {
    super.initState();
    _opens.addListener(_open);
    // Tapped while the app was closed: asked for before this was built.
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  @override
  void dispose() {
    _opens.removeListener(_open);
    super.dispose();
  }

  void _open() {
    if (!mounted || _opens.value == null) return;
    _opens.value = null;
    Navigator.push(
      context,
      ClayRoute<void>(context, builder: (_) => const MuhasabahScreen()),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
