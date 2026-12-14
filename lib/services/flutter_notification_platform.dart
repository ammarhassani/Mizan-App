import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as fln;
import 'package:mizan_engine/mizan_engine.dart';

import 'notification_service.dart';

/// Production [NotificationPlatform] over `flutter_local_notifications`.
/// Not unit-tested: it only maps types, and needs a device.
class FlutterNotificationPlatform implements NotificationPlatform {
  final _plugin = fln.FlutterLocalNotificationsPlugin();
  final _actions = StreamController<NotificationAction>.broadcast();
  Map<String, String> _labels = const {};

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

  // id, name, importance (spec §6.14). ponytail: adhan audio waits for
  // licensing, so it uses the default sound.
  static const _channels = {
    NotificationChannel.critical: (
      'critical',
      'Critical reminders',
      fln.Importance.max,
    ),
    NotificationChannel.adhan: ('adhan', 'Adhan', fln.Importance.high),
    NotificationChannel.task: ('tasks', 'Tasks', fln.Importance.high),
    NotificationChannel.digest: (
      'digest',
      'Digest',
      fln.Importance.defaultImportance,
    ),
    NotificationChannel.axiom: ('axiom', 'Day blocks', fln.Importance.low),
  };

  @override
  Future<void> init({required Map<String, String> actionLabels}) async {
    _labels = actionLabels;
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
      onDidReceiveNotificationResponse: (r) {
        if (r.actionId != null) {
          _actions.add(NotificationAction(r.actionId!, r.payload));
        }
      },
    );
    final android = _android;
    if (android != null) {
      for (final (id, name, importance) in _channels.values) {
        await android.createNotificationChannel(
          fln.AndroidNotificationChannel(id, name, importance: importance),
        );
      }
    }
  }

  @override
  Future<NotificationAction?> launchAction() async {
    final d = await _plugin.getNotificationAppLaunchDetails();
    final r = d?.notificationResponse;
    if (d == null || !d.didNotificationLaunchApp || r?.actionId == null) {
      return null;
    }
    return NotificationAction(r!.actionId!, r.payload);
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
  Future<void> schedule(ScheduledNotification n) {
    final (channelId, channelName, importance) = _channels[n.channel]!;
    final category = n.actionIds.contains(NotificationAction.taken)
        ? 'critical'
        : n.actionIds.isNotEmpty
        ? 'task'
        : null;
    return _plugin.zonedSchedule(
      id: n.id,
      scheduledDate: n.at,
      title: n.title,
      payload: n.payload,
      androidScheduleMode: n.exact
          ? fln.AndroidScheduleMode.exactAllowWhileIdle
          : fln.AndroidScheduleMode.inexactAllowWhileIdle,
      notificationDetails: fln.NotificationDetails(
        android: fln.AndroidNotificationDetails(
          channelId,
          channelName,
          importance: importance,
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
