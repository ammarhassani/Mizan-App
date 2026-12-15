import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../data/ids.dart';
import '../data/repos/event_log.dart';
import 'clock.dart';
import 'providers.dart';

/// Writes to the log; the Now queue picks every write up via the cache.
class LogActions {
  final EventLog _log;
  final Clock _clock;
  final DayClock _day;
  LogActions(this._log, this._clock, this._day);

  /// Appends and returns the event (its id is what [undo] takes).
  Future<LogEvent> log(
    EventKind kind, {
    required ItemRef ref,
    String? occurrenceKey,
    double? amount,
    Map<String, Object?> payload = const {},
  }) async {
    final e = _day.stamp(
      id: newEventId(),
      at: _clock.now(),
      ref: ref,
      kind: kind,
      occurrenceKey: occurrenceKey,
      amount: amount,
      payload: payload,
    );
    await _log.append(e);
    return e;
  }

  /// Appends an event that belongs to Mizan day [day]: stamped now when
  /// that is today, else at the day's first instant, so its day is [day].
  Future<LogEvent> logOn(
    CivilDate day,
    EventKind kind, {
    required ItemRef ref,
    Map<String, Object?> payload = const {},
  }) async {
    final now = _clock.now();
    final e = _day.stamp(
      id: newEventId(),
      at: _day.mizanDayOf(now) == day ? now : _day.mizanDayWindow(day).start,
      ref: ref,
      kind: kind,
      payload: payload,
    );
    await _log.append(e);
    return e;
  }

  Future<void> undo(String eventId) =>
      _log.undo(eventId, clock: _day, at: _clock.now());
}

final logActionsProvider = FutureProvider<LogActions>(
  (ref) async => LogActions(
    ref.watch(eventLogProvider),
    ref.watch(clockProvider),
    await ref.watch(dayClockProvider.future),
  ),
  retry: appRetry,
);
