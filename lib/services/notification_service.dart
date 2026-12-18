import 'dart:async';
import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../app/day_context_loader.dart';
import '../app/l10n_ext.dart';
import '../app/now_controller.dart';
import '../app/providers.dart' show SetupRequired;
import '../data/repos/settings_repository.dart';
import '../l10n/app_localizations.dart';
import '../l10n/digits.dart';
import 'adhan_sounds.dart';

/// A tapped notification button, or [open]: the notification itself.
/// [payload] is the JSON the notification was scheduled with.
class NotificationAction {
  static const taken = 'TAKEN', skipped = 'SKIPPED', done = 'DONE';
  static const open = 'OPEN';
  final String id;
  final String? payload;
  const NotificationAction(this.id, this.payload);
}

/// One platform notification, fully resolved (text, id, exactness).
class ScheduledNotification {
  final int id;
  final NotificationChannel channel;
  final tz.TZDateTime at;
  final String title;

  /// The day's wording from the content's rotations (plan 05); null when
  /// the content cannot be read.
  final String? body;
  final String? payload;
  final InterruptionLevel level;
  final bool exact;

  /// The chosen adhan sound (`'default'` or a cleared id); adhan only.
  final String sound;

  /// [NotificationAction] ids shown as buttons.
  final List<String> actionIds;
  const ScheduledNotification({
    required this.id,
    required this.channel,
    required this.at,
    required this.title,
    this.body,
    this.payload,
    required this.level,
    required this.exact,
    this.sound = 'default',
    this.actionIds = const [],
  });
}

/// The seam over `flutter_local_notifications`; all logic lives in
/// [NotificationService].
abstract class NotificationPlatform {
  /// Set once [launchAction] was handled. The plugin returns the same launch
  /// response for the whole process, and the platform lives as long, while
  /// the service is rebuilt on every database swap.
  bool launchHandled = false;

  /// [actionLabels] maps each [NotificationAction] id to its button text,
  /// [channelNames] each channel to its name, in the app's language. Called
  /// again when the language changes.
  Future<void> init({
    required Map<String, String> actionLabels,
    required Map<NotificationChannel, String> channelNames,
  });
  Future<bool> permissionGranted();

  /// The only call that may show a permission prompt.
  Future<bool> requestPermission();
  Future<bool> exactAlarmsAllowed();
  Future<void> requestExactAlarms();

  /// The button that launched the app from a closed state, if any.
  Future<NotificationAction?> launchAction();
  Future<void> cancelAll();
  Future<void> schedule(ScheduledNotification n);
  Stream<NotificationAction> get actions;
}

/// The saved language; unset (before onboarding), [device]'s if the app has
/// it, else English. What notifications and widgets speak.
Future<AppLocalizations> savedL10n(
  SettingsRepository settings,
  Locale device,
) async {
  final code = device.languageCode;
  final known = AppLocalizations.supportedLocales.any(
    (l) => l.languageCode == code,
  );
  return lookupAppLocalizations(
    Locale(await settings.languageCode() ?? (known ? code : 'en')),
  );
}

/// FNV-1a 32-bit over the UTF-8 bytes, masked to 31 bits (a platform id).
int notificationId(String id) {
  var h = 0x811c9dc5;
  for (final b in utf8.encode(id)) {
    h = ((h ^ b) * 0x01000193) & 0xffffffff;
  }
  return h & 0x7fffffff;
}

/// Turns the engine's notification plan into platform calls and handles
/// notification buttons. Never asks for permission except in
/// [ensurePermission] (spec §6.14).
class NotificationService {
  final NotificationPlatform platform;
  final SettingsRepository settings;
  final Future<DayContextLoader> Function() loadDay;
  final Future<LogActions> Function() logActions;

  /// The device's locale; injected for tests.
  final Locale Function() deviceLocale;

  /// The bundled copy, for the rotated wording.
  final Future<CopyPack> Function() copy;

  /// The cleared adhan sounds; a saved sound outside it plays the default.
  final List<AdhanSound> Function() adhanSounds;

  /// The screen a tapped notification asked for ('muhasabah'), until the
  /// app opens it.
  final ValueNotifier<String?> opens;
  StreamSubscription<NotificationAction>? _sub;

  /// The language the platform was started in.
  String? _lang;

  NotificationService({
    required this.platform,
    required this.settings,
    required this.loadDay,
    required this.logActions,
    Locale Function()? deviceLocale,
    Future<CopyPack> Function()? copy,
    List<AdhanSound> Function()? adhanSounds,
    ValueNotifier<String?>? opens,
  }) : deviceLocale =
           deviceLocale ?? (() => PlatformDispatcher.instance.locale),
       copy = copy ?? (() async => const CopyPack()),
       adhanSounds = adhanSounds ?? (() => kAdhanSounds),
       opens = opens ?? ValueNotifier(null);

  Stream<NotificationAction> get actions => platform.actions;

  Future<AppLocalizations> _l10n() => savedL10n(settings, deviceLocale());

  Future<void> init() async {
    final l = await _l10n();
    // Subscribe first, so no tap is dropped while the platform starts.
    await _sub?.cancel();
    _sub = platform.actions.listen(_onAction);
    await _start(l);
    // A button tapped while the app was closed arrives only as launch details.
    if (platform.launchHandled) return;
    platform.launchHandled = true;
    final launch = await platform.launchAction();
    if (launch != null) await _onAction(launch);
  }

  /// Button labels and channel names in [l]'s language.
  Future<void> _start(AppLocalizations l) async {
    _lang = l.localeName;
    await platform.init(
      actionLabels: {
        NotificationAction.taken: l.taken,
        NotificationAction.skipped: l.skipped,
        NotificationAction.done: l.done,
      },
      channelNames: {
        NotificationChannel.critical: l.channelCritical,
        NotificationChannel.task: l.channelTasks,
        NotificationChannel.adhan: l.channelAdhan,
        NotificationChannel.digest: l.channelDigest,
        NotificationChannel.axiom: l.channelAxiom,
      },
    );
  }

  Future<void> dispose() async => _sub?.cancel();

  Future<bool> permissionGranted() => platform.permissionGranted();
  Future<bool> exactAlarmsAllowed() => platform.exactAlarmsAllowed();
  Future<void> requestExactAlarms() => platform.requestExactAlarms();

  /// Call on first need (a critical intake, a timed task, adhan enabled).
  /// Marks notifications as asked, so no other need asks again.
  Future<bool> ensurePermission() async {
    await settings.setNotificationsAsked();
    return await platform.permissionGranted() ||
        await platform.requestPermission();
  }

  /// Replaces every pending notification with the current plan. Without
  /// permission it does nothing. With no location (delete all, before
  /// onboarding) nothing may fire, so everything is cancelled; a corrupt row
  /// throws and keeps the last good plan (a medicine reminder keeps firing).
  Future<void> reschedule({required tz.TZDateTime from}) async {
    final l = await _l10n();
    // The language changed since the platform started: its buttons and
    // channels follow, with or without permission.
    if (_lang != null && _lang != l.localeName) await _start(l);
    if (!await platform.permissionGranted()) return;
    final DayContextLoader loader;
    try {
      loader = await loadDay();
    } on SetupRequired {
      return platform.cancelAll();
    }
    final prefs = await settings.notificationPrefs();
    final plan = planNotifications(
      from: from,
      contextFor: loader.load,
      prefs: prefs,
    );
    final arabic = await settings.arabicDigits();
    final exactOk = await platform.exactAlarmsAllowed();
    CopyPack? words;
    try {
      words = await copy();
    } catch (_) {} // no rotation: the titles alone
    await platform.cancelAll();
    for (final n in plan) {
      // The plugin refuses a time that has already passed.
      if (!n.at.isAfter(from)) continue;
      ScheduledNotification make(bool exact) => ScheduledNotification(
        id: notificationId(n.id),
        channel: n.channel,
        at: n.at,
        title: _title(n, l, arabic),
        body: _body(n, words, loader.clock.mizanDayOf(n.at), l, arabic),
        payload: n.templateId == 'muhasabah'
            ? jsonEncode({'open': 'muhasabah'})
            : n.ref == null
            ? null
            : jsonEncode({'ref': n.ref!.key, 'occurrenceKey': n.occurrenceKey}),
        level: n.level,
        exact: exact,
        sound: resolveAdhanSound(prefs.adhanSound, adhanSounds()),
        actionIds: switch (n.channel) {
          NotificationChannel.critical when n.ref != null => const [
            NotificationAction.taken,
            NotificationAction.skipped,
          ],
          NotificationChannel.task when n.ref != null => const [
            NotificationAction.done,
          ],
          _ => const [],
        },
      );
      final exact = n.exact && exactOk;
      try {
        await platform.schedule(make(exact));
      } catch (_) {
        // One refusal (say, exact alarms revoked mid-run) must not drop the
        // rest: retry this one inexact, then move on.
        try {
          if (exact) await platform.schedule(make(false));
        } catch (_) {}
      }
    }
  }

  String _title(PlannedNotification n, AppLocalizations l, bool arabic) {
    final name = n.args['name'] ?? '';
    return switch (n.templateId) {
      'reminder.named' => l.reminderNamed(name),
      'task.upcoming' => l.taskUpcoming(name),
      'adhan' => l.adhanNow(_prayerName(n.args['prayer'], l)),
      'muhasabah' => l.menuMuhasabah,
      'digest' => formatDigits(
        l.digestTitle(int.tryParse(n.args['count'] ?? '') ?? 0),
        arabic: arabic,
      ),
      'axiom.start' => l.axiomStarting(name),
      _ => l.reminderGeneric, // reminder.generic, and the safe fallback
    };
  }

  String _prayerName(String? id, AppLocalizations l) =>
      switch (PrayerId.values.asNameMap()[id]) {
        final p? => prayerWord(l, p),
        null => '',
      };

  /// The day's variant of [n]'s wording, its placeholders filled: the
  /// prayer by name, the names joined with the language's comma, every
  /// number in the user's digits. Null without a variant.
  String? _body(
    PlannedNotification n,
    CopyPack? words,
    CivilDate day,
    AppLocalizations l,
    bool arabic,
  ) {
    final Map<String, String> variant;
    try {
      variant = words!.rotation(n.templateId, day);
    } catch (_) {
      return null;
    }
    final lang = l.localeName;
    String digits(Object v) => formatDigits('$v', arabic: arabic);
    final count = int.tryParse(n.args['count'] ?? '') ?? 0;
    // Red line 4: the engine never puts a critical intake's name here.
    final names = [
      for (final x in jsonDecode(n.args['names'] ?? '[]') as List) '$x',
    ];
    // Every one open is a critical dose, never named: no list to give, so
    // the title alone ("1 reminder"), never "Up next (1): and 1 more".
    if (n.templateId == 'digest' && names.isEmpty) return null;
    final fill = {
      'name': n.args['name'] ?? '',
      'prayer': _prayerName(n.args['prayer'], l),
      'count': digits(count),
      'names': joinWords([
        ...names,
        if (count > names.length) l.digestMore(digits(count - names.length)),
      ], lang),
    };
    final text = (variant[lang] ?? variant['en'] ?? '').replaceAllMapped(
      RegExp(r'\{(\w+)\}'),
      (m) => fill[m[1]] ?? m[0]!,
    );
    // An empty variant: the title alone, never a blank body.
    return text.trim().isEmpty ? null : text;
  }

  Future<void> _onAction(NotificationAction a) async {
    if (a.id == NotificationAction.open) {
      try {
        final screen = (jsonDecode(a.payload!) as Map)['open'];
        if (screen is String) opens.value = screen;
      } catch (_) {} // not one of ours: the app just opens
      return;
    }
    final kind = switch (a.id) {
      NotificationAction.taken => EventKind.taken,
      NotificationAction.skipped => EventKind.doseSkipped,
      NotificationAction.done => EventKind.done,
      _ => null,
    };
    if (kind == null || a.payload == null) return;
    try {
      final p = (jsonDecode(a.payload!) as Map).cast<String, Object?>();
      final key = p['occurrenceKey'] as String?;
      if (key == null) return; // no specific occurrence: log nothing
      await (await logActions()).log(
        kind,
        ref: ItemRef.parse(p['ref'] as String),
        occurrenceKey: key,
      );
    } catch (_) {
      return; // a payload we did not write, or a log failure: never unhandled
    }
  }
}
