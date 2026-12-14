import 'package:flutter/foundation.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import 'fixture.dart';

/// The prototype's whole state: a clock you can drag, and the events logged.
class ScrubberState extends ChangeNotifier {
  tz.TZDateTime now = tz.TZDateTime(fixtureClock.loc.zone, 2026, 12, 14, 12);
  List<LogEvent> events = fixtureSeedEvents();
  int _n = 0;

  DayContext get context => fixtureContext(now, events);
  NowQueue get queue => buildNowQueue(now, context);

  /// The Mizan day being scrubbed: Fajr to next Fajr.
  TimeWindow get window => fixtureClock.mizanDayWindow(fixtureDay);

  void setTime(tz.TZDateTime t) {
    // Minute resolution.
    now = tz.TZDateTime(t.location, t.year, t.month, t.day, t.hour, t.minute);
    notifyListeners();
  }

  void log(
    ItemRef ref,
    EventKind kind, {
    String? occurrenceKey,
    double? amount,
  }) {
    events = [
      ...events,
      fixtureClock.stamp(
        id: 'p${_n++}',
        at: now,
        ref: ref,
        kind: kind,
        occurrenceKey: occurrenceKey,
        amount: amount,
      ),
    ];
    notifyListeners();
  }

  void reset() {
    now = tz.TZDateTime(fixtureClock.loc.zone, 2026, 12, 14, 12);
    events = fixtureSeedEvents();
    notifyListeners();
  }
}
