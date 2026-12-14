import 'package:flutter/material.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import 'fixture.dart';

/// The prototype's whole state: a clock you can drag, and the events logged.
class ScrubberState extends ChangeNotifier {
  ScrubberState({DayClock? clock}) : clock = clock ?? fixtureClock;

  /// The prayer settings in force; a variant tests other settings.
  final DayClock clock;

  tz.TZDateTime now = tz.TZDateTime(fixtureClock.loc.zone, 2026, 12, 14, 12);
  List<LogEvent> events = fixtureSeedEvents();
  int _n = 0;

  DayContext get context => fixtureContext(now, events, clock: clock);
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

/// The prototype's clock: drag through the Mizan day (Fajr to Fajr).
class ScrubberBar extends StatelessWidget {
  const ScrubberBar(this.s, {super.key});
  final ScrubberState s;

  @override
  Widget build(BuildContext context) =>
      ListenableBuilder(listenable: s, builder: (context, _) => _bar());

  Widget _bar() {
    final w = s.window;
    final minutes = w.end.difference(w.start).inMinutes;
    final at = s.now.difference(w.start).inMinutes.clamp(0, minutes - 1);
    return Row(
      children: [
        Expanded(
          child: Slider(
            max: (minutes - 1).toDouble(),
            value: at.toDouble(),
            onChanged: (v) => s.setTime(
              tz.TZDateTime.from(
                w.start.add(Duration(minutes: v.round())),
                w.start.location,
              ),
            ),
          ),
        ),
        IconButton(icon: const Icon(Icons.restart_alt), onPressed: s.reset),
      ],
    );
  }
}
