import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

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

  /// Appends [events] for [ref] in one transaction, the first stamped now
  /// and each next 1 ms later: an end and the start that replaces it are
  /// written together, never at one instant.
  Future<void> logAll(
    ItemRef ref,
    List<(EventKind, Map<String, Object?>)> events,
  ) {
    final t = _clock.now();
    return _log.appendAll([
      for (final (i, (kind, payload)) in events.indexed)
        _day.stamp(
          id: newEventId(),
          at: t.add(Duration(milliseconds: i)),
          ref: ref,
          kind: kind,
          payload: payload,
        ),
    ]);
  }

  /// Appends an event that belongs to Mizan day [day]: stamped now when
  /// that is today, else as far into [day] as now is into today (kept inside
  /// it), so its day is [day] and events logged in order stay in order.
  Future<LogEvent> logOn(
    CivilDate day,
    EventKind kind, {
    required ItemRef ref,
    Map<String, Object?> payload = const {},
  }) async {
    final now = _clock.now();
    final e = _day.stamp(
      id: newEventId(),
      at: _inDay(now, day),
      ref: ref,
      kind: kind,
      payload: payload,
    );
    await _log.append(e);
    return e;
  }

  tz.TZDateTime _inDay(tz.TZDateTime now, CivilDate day) {
    final today = _day.mizanDayOf(now);
    if (today == day) return now;
    final w = _day.mizanDayWindow(day);
    final into = now.difference(_day.mizanDayWindow(today).start);
    final room = w.end.difference(w.start) - const Duration(milliseconds: 1);
    return w.start.add(into > room ? room : into);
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
