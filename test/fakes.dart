import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/services/notification_service.dart';
import 'package:mizan/services/widget_service.dart';
import 'package:mizan_engine/mizan_engine.dart' show NotificationChannel;

class FakePlatform implements NotificationPlatform {
  @override
  bool launchHandled = false;
  bool granted = true, exactAllowed = true, grantOnRequest = false;
  int permissionRequests = 0, cancels = 0, initCalls = 0, exactRequests = 0;
  Map<String, String> actionLabels = const {};
  Map<NotificationChannel, String> channelNames = const {};
  Duration scheduleDelay = Duration.zero;
  bool failExact = false;
  NotificationAction? launch;
  final scheduled = <ScheduledNotification>[];
  final _actions = StreamController<NotificationAction>.broadcast();

  @override
  Stream<NotificationAction> get actions => _actions.stream;
  void tap(NotificationAction a) => _actions.add(a);

  @override
  Future<void> init({
    required Map<String, String> actionLabels,
    required Map<NotificationChannel, String> channelNames,
  }) async {
    initCalls++;
    this.actionLabels = actionLabels;
    this.channelNames = channelNames;
  }

  @override
  Future<NotificationAction?> launchAction() async => launch;
  @override
  Future<bool> permissionGranted() async => granted;
  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    if (grantOnRequest) granted = true;
    return granted;
  }

  @override
  Future<bool> exactAlarmsAllowed() async => exactAllowed;
  @override
  Future<void> requestExactAlarms() async => exactRequests++;
  @override
  Future<void> cancelAll() async {
    cancels++;
    scheduled.clear();
  }

  @override
  Future<void> schedule(ScheduledNotification n) async {
    if (scheduleDelay > Duration.zero) {
      await Future<void>.delayed(scheduleDelay);
    }
    if (failExact && n.exact) throw StateError("exact alarm refused");
    scheduled.add(n);
  }
}

class FakeWidgetPlatform implements WidgetPlatform {
  /// Every snapshot saved, in order.
  final saved = <String>[];
  int refreshes = 0;
  bool fail = false;

  /// The latest snapshot, decoded.
  Map<String, Object?> get last => (jsonDecode(saved.last) as Map).cast();

  @override
  Future<void> save(String json) async {
    if (fail) throw StateError('no widget storage');
    saved.add(json);
  }

  @override
  Future<void> refresh() async => refreshes++;
}

/// Polls [probe] until it returns a value.
Future<T> eventually<T>(T? Function() probe) async {
  for (var i = 0; i < 500; i++) {
    final v = probe();
    if (v != null) return v;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('timed out');
}
