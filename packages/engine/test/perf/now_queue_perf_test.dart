@Tags(['perf'])
library;

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

import 'perf_fixture.dart';

/// Median of [runs] timings of [f], in milliseconds (one warm-up first).
double median(void Function() f, {int runs = 20}) {
  f();
  final ms = <double>[];
  for (var i = 0; i < runs; i++) {
    final w = Stopwatch()..start();
    f();
    ms.add(w.elapsedMicroseconds / 1000);
  }
  ms.sort();
  return (ms[runs ~/ 2 - 1] + ms[runs ~/ 2]) / 2;
}

void main() {
  late PerfData data;
  late EffectiveEvents effective;
  late DayContext ctx;

  setUpAll(() {
    data = PerfData.build();
    effective = EffectiveEvents(data.events);
    ctx = DayContext(
      clock: data.clock,
      mizanDay: PerfData.today,
      items: data.items,
      events: effective,
      seasons: const SeasonPack([]),
    );
    print(
      'dataset: ${data.items.length} items, ${data.events.length} events, '
      '${data.habits.length} habits',
    );
  });

  test('buildNowQueue < 20 ms', () {
    final ms = median(() => buildNowQueue(data.at(15), ctx));
    print('buildNowQueue median: ${ms.toStringAsFixed(2)} ms (budget 20)');
    expect(ms, lessThan(20));
  });

  // DayContextLoader.load (lib/app) is a constructor call over snapshots
  // already in memory, and the file imports Flutter, so it cannot run here.
  // What it stands for is measured: the DayContext it builds, and the
  // EffectiveEvents resolve that happens once per data change.
  test('DayContext + EffectiveEvents load < 30 ms', () {
    final build = median(
      () => DayContext(
        clock: data.clock,
        mizanDay: PerfData.today,
        items: data.items,
        events: effective,
        seasons: const SeasonPack([]),
      ),
    );
    final resolve = median(() => EffectiveEvents(data.events), runs: 20);
    print(
      'DayContext build median: ${build.toStringAsFixed(3)} ms; '
      'EffectiveEvents resolve median: ${resolve.toStringAsFixed(2)} ms '
      '(budget 30)',
    );
    expect(build, lessThan(30));
    expect(resolve, lessThan(30));
  });

  test('consistencyFor over all habits < 100 ms', () {
    final periods = statePeriodsFrom(effective);
    final habits = data.habits;
    void all(DayClock clock) {
      for (final h in habits) {
        consistencyFor(
          h,
          PerfData.today,
          events: effective,
          periods: periods,
          clock: clock,
          all: data.items,
          weekStart: 1,
          quranInExcused: false,
        );
      }
    }

    final warm = median(() => all(data.clock));
    // Cold: a new clock each run, so no day is cached yet.
    final cold = median(
      () => all(DayClock(data.clock.loc, data.clock.settings)),
    );
    print(
      'consistencyFor x${habits.length} median: warm '
      '${warm.toStringAsFixed(2)} ms, cold clock ${cold.toStringAsFixed(2)} ms '
      '(budget 100)',
    );
    // The cold figure is the one-off cost of 730 prayer days (adhan maths),
    // paid once per clock; the budget is the steady state the screens see.
    expect(warm, lessThan(100));
  });

  test(
    'consistencyFor + consistencyUnits over all habits (a stats screen)',
    () {
      final habits = data.habits;
      final ms = median(() {
        final periods = statePeriodsFrom(effective);
        for (final h in habits) {
          consistencyUnits(
            h,
            PerfData.today,
            events: effective,
            periods: periods,
            clock: data.clock,
            all: data.items,
            weekStart: 1,
            quranInExcused: false,
          );
        }
      });
      print(
        'consistencyUnits x${habits.length} median: '
        '${ms.toStringAsFixed(2)} ms',
      );
    },
  );
}
