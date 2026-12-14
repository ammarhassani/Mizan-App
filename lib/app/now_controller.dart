import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/ids.dart';
import '../data/repos/event_log.dart';
import 'clock.dart';
import 'providers.dart';

/// The Now queue: rebuilt when items, events or settings change, and
/// recomputed at every minute boundary from the same snapshot.
final nowQueueProvider = StreamProvider<NowQueue>((ref) async* {
  final clock = ref.watch(clockProvider);
  final loader = await ref.watch(dayContextLoaderProvider.future);
  NowQueue at(tz.TZDateTime t) {
    final now = tz.TZDateTime.from(t, loader.clock.loc.zone);
    return buildNowQueue(now, loader.load(loader.clock.mizanDayOf(now)));
  }

  yield at(clock.now());
  // yield*, not await-for: a rebuild must be able to cancel it at once.
  yield* clock.ticks.map(at);
}, retry: appRetry);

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
