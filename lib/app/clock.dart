import 'dart:async';

import 'package:timezone/timezone.dart' as tz;

abstract class Clock {
  tz.TZDateTime now();

  /// Fires at every minute boundary. Engine instants are minute-precise, so
  /// the next minute is always the earliest instant the queue can change at.
  Stream<tz.TZDateTime> get ticks;

  /// Pushes a tick now (app resumed: time may have jumped).
  void poke();
}

class SystemClock implements Clock {
  final tz.Location location;
  final _pokes = StreamController<void>.broadcast();
  SystemClock(this.location);

  @override
  tz.TZDateTime now() => tz.TZDateTime.now(location);

  @override
  void poke() => _pokes.add(null);

  @override
  Stream<tz.TZDateTime> get ticks {
    Timer? timer;
    StreamSubscription<void>? poked;
    late final StreamController<tz.TZDateTime> out;
    void arm() {
      // Re-aimed each time, so an early timer or a clock change self-heals.
      final ms = now().millisecondsSinceEpoch % 60000;
      timer = Timer(Duration(milliseconds: 60000 - ms), () {
        out.add(now());
        arm();
      });
    }

    out = StreamController(
      onListen: () {
        poked = _pokes.stream.listen((_) => out.add(now()));
        arm();
      },
      // Paused (screen hidden): no pile-up of ticks; catch up on resume.
      onPause: () => timer?.cancel(),
      onResume: () {
        out.add(now());
        arm();
      },
      onCancel: () {
        timer?.cancel();
        poked?.cancel();
      },
    );
    return out.stream;
  }
}

/// For tests: [set] and [advance] move time and tick.
class FakeClock implements Clock {
  tz.TZDateTime _now;
  final _ticks = StreamController<tz.TZDateTime>.broadcast();
  FakeClock(this._now);

  @override
  tz.TZDateTime now() => _now;

  @override
  Stream<tz.TZDateTime> get ticks => _ticks.stream;

  void set(tz.TZDateTime t) => _ticks.add(_now = t);
  void advance(Duration d) => set(_now.add(d));

  @override
  void poke() => _ticks.add(_now);
}
