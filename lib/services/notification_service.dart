import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../app/day_context_loader.dart';
import '../app/now_controller.dart';
import '../data/repos/settings_repository.dart';
import '../l10n/app_localizations.dart';
import '../l10n/digits.dart';

/// A tapped notification button. [payload] is the JSON the notification
/// was scheduled with.
class NotificationAction {
  static const taken = 'TAKEN', skipped = 'SKIPPED', done = 'DONE';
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
  final String? payload;
  final InterruptionLevel level;
  final bool exact;

  /// [NotificationAction] ids shown as buttons.
  final List<String> actionIds;
  const ScheduledNotification({
    required this.id,
    required this.channel,
    required this.at,
    required this.title,
    this.payload,
    required this.level,
    required this.exact,
    this.actionIds = const [],
  });
}

/// The seam over `flutter_local_notifications`; all logic lives in
/// [NotificationService].
abstract class NotificationPlatform {
  /// [actionLabels] maps each [NotificationAction] id to its button text.
  Future<void> init({required Map<String, String> actionLabels});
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
  StreamSubscription<NotificationAction>? _sub;

  NotificationService({
    required this.platform,
    required this.settings,
    required this.loadDay,
    required this.logActions,
  });

  Stream<NotificationAction> get actions => platform.actions;

  Future<AppLocalizations> _l10n() async =>
      lookupAppLocalizations(Locale(await settings.languageCode() ?? 'en'));

  Future<void> init() async {
    final l = await _l10n();
    // Subscribe first, so no tap is dropped while the platform starts.
    await _sub?.cancel();
    _sub = platform.actions.listen(_onAction);
    await platform.init(
      actionLabels: {
        NotificationAction.taken: l.taken,
        NotificationAction.skipped: l.skipped,
        NotificationAction.done: l.done,
      },
    );
    // A button tapped while the app was closed arrives only as launch details.
    final launch = await platform.launchAction();
    if (launch != null) await _onAction(launch);
  }

  Future<void> dispose() async => _sub?.cancel();

  Future<bool> permissionGranted() => platform.permissionGranted();
  Future<bool> exactAlarmsAllowed() => platform.exactAlarmsAllowed();
  Future<void> requestExactAlarms() => platform.requestExactAlarms();

  /// Call on first need (a critical intake, a timed task, adhan enabled).
  Future<bool> ensurePermission() async =>
      await platform.permissionGranted() || await platform.requestPermission();

  /// Replaces every pending notification with the current plan. Without
  /// permission it does nothing.
  Future<void> reschedule({required tz.TZDateTime from}) async {
    if (!await platform.permissionGranted()) return;
    final loader = await loadDay();
    final plan = planNotifications(
      from: from,
      contextFor: loader.load,
      prefs: await settings.notificationPrefs(),
    );
    final l = await _l10n();
    final arabic = await settings.arabicDigits();
    final exactOk = await platform.exactAlarmsAllowed();
    await platform.cancelAll();
    for (final n in plan) {
      // The plugin refuses a time that has already passed.
      if (!n.at.isAfter(from)) continue;
      ScheduledNotification make(bool exact) => ScheduledNotification(
        id: notificationId(n.id),
        channel: n.channel,
        at: n.at,
        title: _title(n, l, arabic),
        payload: n.ref == null
            ? null
            : jsonEncode({'ref': n.ref!.key, 'occurrenceKey': n.occurrenceKey}),
        level: n.level,
        exact: exact,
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
      'digest' => formatDigits(
        l.digestTitle(int.tryParse(n.args['count'] ?? '') ?? 0),
        arabic: arabic,
      ),
      'axiom.start' => l.axiomStarting(name),
      _ => l.reminderGeneric, // reminder.generic, and the safe fallback
    };
  }

  String _prayerName(String? id, AppLocalizations l) => switch (id) {
    'fajr' => l.prayerFajr,
    'dhuhr' => l.prayerDhuhr,
    'asr' => l.prayerAsr,
    'maghrib' => l.prayerMaghrib,
    'isha' => l.prayerIsha,
    _ => '',
  };

  Future<void> _onAction(NotificationAction a) async {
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
