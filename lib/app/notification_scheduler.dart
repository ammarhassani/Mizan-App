import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;

import '../services/notification_service.dart';
import '../services/widget_service.dart';
import 'clock.dart';

/// Keeps the pending notifications fresh: [schedule] after any data change
/// (debounced), [runNow] on app start, resume and a permission grant. Runs
/// never overlap. Each run ends by publishing the home-screen widgets.
class NotificationScheduler {
  final NotificationService _service;
  final Clock _clock;
  final WidgetPublisher? _widgets;
  final Duration debounce;
  Timer? _timer;
  Future<void>? _running;
  bool _dirty = false, _inited = false;

  NotificationScheduler(
    this._service,
    this._clock, {
    this.debounce = const Duration(seconds: 2),
    this._widgets,
  });

  void schedule() {
    _timer?.cancel();
    _timer = Timer(debounce, runNow);
  }

  /// A call during a run queues exactly one rerun and shares its future.
  Future<void> runNow() {
    _timer?.cancel();
    final running = _running;
    if (running != null) {
      _dirty = true;
      return running;
    }
    return _running = _loop().whenComplete(() => _running = null);
  }

  /// The only permission prompt, on first need (a critical intake, a timed
  /// task, adhan; spec §6.14). Plan 04 calls this; a grant schedules at once.
  Future<bool> ensurePermission() async {
    final granted = await _service.ensurePermission();
    if (granted) await runNow();
    return granted;
  }

  Future<void> _loop() async {
    do {
      _dirty = false;
      try {
        if (!_inited) {
          await _service.init();
          _inited = true;
        }
        await _service.reschedule(from: _clock.now());
      } catch (_) {
        // ponytail: no location yet, or no plugin (tests, desktop). Nothing
        // to schedule; the next change retries. Log it if this ever hides a bug.
      }
      // Without notification permission too. A failure here never stops a
      // run: the next one publishes again.
      try {
        await _widgets?.publish();
      } catch (e) {
        debugPrint('Mizan: widget publish failed: $e');
      }
    } while (_dirty);
  }

  void dispose() => _timer?.cancel();
}
