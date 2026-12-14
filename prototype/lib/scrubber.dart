import 'package:flutter/material.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import 'cards/card_shell.dart';
import 'clay/sun_arc.dart';
import 'fixture.dart';
import 'sky.dart';
import 'strings.dart';
import 'tokens.dart';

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

/// The prototype's clock: the sun on its arc through the Mizan day (Fajr
/// to Fajr), and Reset. [tokens] null is the defaults.
class ScrubberBar extends StatelessWidget {
  const ScrubberBar(this.s, {super.key, this.tokens});
  final ScrubberState s;
  final MizanTokens? tokens;

  /// One step from a key or a screen reader.
  static const step = Duration(minutes: 15);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: s,
    builder: (context, _) {
      final t = tokens ?? MizanTokens.defaults();
      final ctx = s.context, day = ctx.clock.prayerDay(ctx.mizanDay);
      final rtl = Directionality.of(context) == TextDirection.rtl;
      final look = Look(
        t,
        skyAt(
          s.now,
          day,
          brightness: Theme.of(context).brightness,
          intensity: t.skyIntensity,
          tokens: t,
        ),
        S(rtl ? Lang.ar : Lang.en),
        Theme.of(context).brightness,
      );
      final w = s.window;
      final minutes = w.end.difference(w.start).inMinutes;
      double share(DateTime x) => x.difference(w.start).inMinutes / minutes;
      tz.TZDateTime clamp(tz.TZDateTime x) => x.isBefore(w.start)
          ? w.start
          : x.isBefore(w.end)
          ? x
          : w.end.subtract(const Duration(minutes: 1));
      void move(int by) => s.setTime(clamp(s.now.add(step * by)));
      return Row(
        children: [
          Expanded(
            child: SunArc(
              value: share(s.now).clamp(0.0, 1.0),
              onChanged: (v) => s.setTime(
                clamp(
                  tz.TZDateTime.from(
                    w.start.add(Duration(minutes: (v * minutes).round())),
                    w.start.location,
                  ),
                ),
              ),
              onStep: move,
              sunrise: share(day.sunrise),
              noon: share(day.start[PrayerId.dhuhr]!),
              sunset: share(day.start[PrayerId.maghrib]!),
              ink: look.ink,
              soft: look.muted,
              focus: look.accent,
              label: look.s.timeOfDay,
              valueText: look.s.hm(s.now),
              laterText: look.s.hm(clamp(s.now.add(step))),
              earlierText: look.s.hm(clamp(s.now.subtract(step))),
            ),
          ),
          look.gap(3),
          look.link(look.s.reset, s.reset, step: t.label),
        ],
      );
    },
  );
}
