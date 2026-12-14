import 'dart:async';

import '../services/notification_service.dart';
import 'clock.dart';

/// Keeps the pending notifications fresh: [schedule] after any data change
/// (debounced), [runNow] on app start and resume.
class NotificationScheduler {
  final NotificationService _service;
  final Clock _clock;
  final Duration debounce;
  Timer? _timer;

  NotificationScheduler(
    this._service,
    this._clock, {
    this.debounce = const Duration(seconds: 2),
  });

  void schedule() {
    _timer?.cancel();
    _timer = Timer(debounce, runNow);
  }

  Future<void> runNow() async {
    _timer?.cancel();
    try {
      await _service.reschedule(from: _clock.now());
    } catch (_) {
      // ponytail: no location yet, or no plugin (tests, desktop). Nothing
      // to schedule; the next change retries. Log it if this ever hides a bug.
    }
  }

  void dispose() => _timer?.cancel();
}
