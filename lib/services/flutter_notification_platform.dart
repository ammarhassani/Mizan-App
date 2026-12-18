import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as fln;
import 'package:mizan_engine/mizan_engine.dart';

import 'adhan_sounds.dart';
import 'notification_service.dart';

/// Production [NotificationPlatform] over `flutter_local_notifications`.
/// Not unit-tested: it only maps types, and needs a device.
class FlutterNotificationPlatform implements NotificationPlatform {
  final _plugin = fln.FlutterLocalNotificationsPlugin();
  final _actions = StreamController<NotificationAction>.broadcast();
  Map<String, String> _labels = const {};
  Map<NotificationChannel, String> _names = const {};

  @override
  bool launchHandled = false;

  fln.AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        fln.AndroidFlutterLocalNotificationsPlugin
      >();
  fln.IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        fln.IOSFlutterLocalNotificationsPlugin
      >();

  @override
  Stream<NotificationAction> get actions => _actions.stream;

  // id, importance (spec §6.14); the name comes from init, in the app's
  // language. Adhan is the default sound's channel; a chosen sound has its
  // own (adhanChannel).
  static const _channels = {
    NotificationChannel.critical: ('critical', fln.Importance.max),
    NotificationChannel.adhan: ('adhan', fln.Importance.high),
    NotificationChannel.task: ('tasks', fln.Importance.high),
    NotificationChannel.digest: ('digest', fln.Importance.defaultImportance),
    NotificationChannel.axiom: ('axiom', fln.Importance.low),
  };

  String _name(NotificationChannel c) => _names[c] ?? _channels[c]!.$1;

  /// Again on a language change: iOS takes the new categories, and Android
  /// renames a channel created again under the same id.
  @override
  Future<void> init({
    required Map<String, String> actionLabels,
    required Map<NotificationChannel, String> channelNames,
  }) async {
    _labels = actionLabels;
    _names = channelNames;
    fln.DarwinNotificationCategory category(String id, List<String> ids) =>
        fln.DarwinNotificationCategory(
          id,
          actions: [
            for (final a in ids)
              fln.DarwinNotificationAction.plain(
                a,
                _labels[a] ?? a,
                // Opens the app, where the action is logged.
                options: {fln.DarwinNotificationActionOption.foreground},
              ),
          ],
        );
    await _plugin.initialize(
      settings: fln.InitializationSettings(
        android: const fln.AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Permission is asked on first need, never at init (spec §6.14).
        iOS: fln.DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
          notificationCategories: [
            category('critical', [
              NotificationAction.taken,
              NotificationAction.skipped,
            ]),
            category('task', [NotificationAction.done]),
          ],
        ),
      ),
      // A button, or the notification itself (OPEN).
      onDidReceiveNotificationResponse: (r) => _actions.add(
        NotificationAction(r.actionId ?? NotificationAction.open, r.payload),
      ),
    );
    final android = _android;
    if (android != null) {
      for (final MapEntry(key: c, value: (id, importance))
          in _channels.entries) {
        await android.createNotificationChannel(
          fln.AndroidNotificationChannel(id, _name(c), importance: importance),
        );
      }
    }
  }

  @override
  Future<NotificationAction?> launchAction() async {
    final d = await _plugin.getNotificationAppLaunchDetails();
    final r = d?.notificationResponse;
    if (d == null || !d.didNotificationLaunchApp || r == null) return null;
    return NotificationAction(r.actionId ?? NotificationAction.open, r.payload);
  }

  @override
  Future<bool> permissionGranted() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return (await _ios?.checkPermissions())?.isEnabled ?? false;
    }
    return await _android?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return await _ios?.requestPermissions(alert: true, sound: true) ?? false;
    }
    return await _android?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<bool> exactAlarmsAllowed() async =>
      await _android?.canScheduleExactNotifications() ?? true;

  @override
  Future<void> requestExactAlarms() async =>
      _android?.requestExactAlarmsPermission();

  @override
  Future<void> cancelAll() => _plugin.cancelAllPendingNotifications();

  @override
  Future<void> schedule(ScheduledNotification n) async {
    final (defaultId, importance) = _channels[n.channel]!;
    final sound = n.channel == NotificationChannel.adhan
        ? adhanChannel(n.sound)
        : null;
    final channelId = sound?.id ?? defaultId;
    if (sound?.androidSound case final s?) {
      // Android fixes the sound at creation; creating again changes nothing.
      await _android?.createNotificationChannel(
        fln.AndroidNotificationChannel(
          channelId,
          _name(n.channel),
          importance: importance,
          sound: s,
        ),
      );
    }
    final category = n.actionIds.contains(NotificationAction.taken)
        ? 'critical'
        : n.actionIds.isNotEmpty
        ? 'task'
        : null;
    await _plugin.zonedSchedule(
      id: n.id,
      scheduledDate: n.at,
      title: n.title,
      body: n.body,
      payload: n.payload,
      androidScheduleMode: n.exact
          ? fln.AndroidScheduleMode.exactAllowWhileIdle
          : fln.AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: fln.NotificationDetails(
        android: fln.AndroidNotificationDetails(
          channelId,
          _name(n.channel),
          importance: importance,
          sound: sound?.androidSound,
          priority: switch (importance) {
            fln.Importance.max => fln.Priority.max,
            fln.Importance.high => fln.Priority.high,
            fln.Importance.low => fln.Priority.low,
            _ => fln.Priority.defaultPriority,
          },
          actions: [
            for (final a in n.actionIds)
              fln.AndroidNotificationAction(
                a,
                _labels[a] ?? a,
                showsUserInterface: true, // logged in the foreground app
              ),
          ],
        ),
        iOS: fln.DarwinNotificationDetails(
          categoryIdentifier: category,
          sound: sound?.iosSound,
          interruptionLevel: switch (n.level) {
            InterruptionLevel.passive => fln.InterruptionLevel.passive,
            InterruptionLevel.active => fln.InterruptionLevel.active,
            InterruptionLevel.timeSensitive =>
              fln.InterruptionLevel.timeSensitive,
          },
        ),
      ),
    );
  }
}
