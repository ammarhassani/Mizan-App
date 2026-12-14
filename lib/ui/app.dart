import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override, ProviderListenable;

import '../app/bootstrap.dart';
import '../app/l10n_ext.dart';
import '../app/providers.dart';
import '../app/ui_providers.dart';
import '../design/clay/slab.dart';
import '../design/look.dart';
import '../design/route.dart';
import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import 'menu_screen.dart';

/// Boots and shows the app. Any failure, a corrupt row in the history
/// included, shows [RecoveryScreen] instead: never a blank screen. Its Try
/// again launches afresh. Returns the services it booted, if it got that far.
Future<MizanServices?> launch(
  void Function(Widget app) show, {
  File? database,
  Directory? exports,
  List<Override> overrides = const [],
}) async {
  MizanServices? services;
  try {
    services = await boot(
      database: database,
      exports: exports,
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
    final s = services;
    show(
      mizanMaterialApp(
        home: RecoveryScreen(
          exportRaw: s?.container.read(backupServiceProvider).exportRawRows,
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
  Widget build(BuildContext context, WidgetRef ref) => switch (ref
      .watch(onboardingDoneProvider)
      .value) {
    null => const WallScreen(children: []), // settings still loading
    false => const ComingSoon(), // ponytail: Task 12 puts OnboardingFlow here
    true => const ComingSoon(menu: true), // ponytail: Task 4's NowScreen
  };
}

/// A screen: the plaster wall inside the safe area, scrolling when the words
/// outgrow it, with the back mark on any screen pushed over another.
class WallScreen extends StatelessWidget {
  const WallScreen({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final t = look.t;
    return ColoredBox(
      color: look.wall,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsetsDirectional.fromSTEB(
            t.space(5),
            t.space(2),
            t.space(5),
            t.space(6),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (ModalRoute.of(context)?.canPop ?? false)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Semantics(
                    label: context.l10n.back,
                    child: Tap(
                      onTap: () => Navigator.maybePop(context),
                      focus: look.focus,
                      radius: t.radius,
                      builder: (context, down) => SizedBox.square(
                        dimension: 48,
                        child: Center(
                          child: look.glyph(
                            Glyph.back,
                            size: 24,
                            color: down ? look.muted : look.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              else
                look.gap(7),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

/// Stands in for a screen a later task builds (Now's carries the menu link).
// ponytail: each later task replaces its use of this; delete it after the last.
class ComingSoon extends StatelessWidget {
  const ComingSoon({super.key, this.menu = false});
  final bool menu;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final l = context.l10n;
    return WallScreen(
      children: [
        look.text(l.comingSoon, look.t.body, color: look.muted),
        if (menu) ...[
          look.gap(4),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: look.link(
              l.menu,
              () => Navigator.push(
                context,
                ClayRoute<void>(context, builder: (_) => const MenuScreen()),
              ),
              step: look.t.body,
            ),
          ),
        ],
      ],
    );
  }
}

/// Shown when the app cannot start or its data cannot be read. Nothing is
/// deleted here: it offers a raw export of every row, then another try.
class RecoveryScreen extends StatefulWidget {
  const RecoveryScreen({
    super.key,
    required this.exportRaw,
    required this.retry,
  });

  /// Writes the raw rows to a file. Null when the boot failed before the
  /// database opened: there is nothing to read.
  final Future<File> Function()? exportRaw;
  final VoidCallback retry;

  @override
  State<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends State<RecoveryScreen> {
  String? _path;
  var _failed = false;

  Future<void> _export() async {
    try {
      final f = await widget.exportRaw!();
      if (!mounted) return;
      setState(() {
        _path = f.path;
        _failed = false;
      });
    } catch (e) {
      debugPrint('Mizan raw export failed: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    final t = look.t;
    final l = context.l10n;
    final canExport = widget.exportRaw != null;
    return WallScreen(
      children: [
        look.text(l.recoveryTitle, t.title, weight: FontWeight.w600),
        look.gap(3),
        look.text(l.recoveryBody, t.body),
        if (canExport) ...[
          look.gap(1),
          look.text(l.recoveryExportFirst, t.body, color: look.muted),
          look.gap(6),
          look.slab(l.exportRawData, _export, accent: true),
          if (_path case final path?) ...[
            look.gap(3),
            look.text(l.exportedTo, t.secondary, color: look.muted),
            // A path reads left to right in either language.
            Text(
              path,
              textDirection: TextDirection.ltr,
              style: look.style(t.secondary, path),
            ),
          ],
          if (_failed) ...[look.gap(3), look.text(l.exportFailed, t.secondary)],
        ],
        look.gap(canExport ? 4 : 6),
        look.slab(l.tryAgain, widget.retry, accent: !canExport),
      ],
    );
  }
}
