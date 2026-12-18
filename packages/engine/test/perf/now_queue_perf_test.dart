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

  // DayContextLoader.load (lib/app) is a constructor over snapshots in
  // memory, and its file imports Flutter, so it cannot run here. What a data
  // change pays is measured instead: a fresh EffectiveEvents over all the
  // events, its three lazy lookup tables built (forRef, onDay,
  // forOccurrence), then the first Now queue on that snapshot.
  test('data change: resolve + lookup tables + first queue < 30 ms', () {
    final events = data.events;
    final item = ItemRef.item('habit0');
    final key = occurrenceKey(item, PerfData.today.addDays(-1), 0);
    EffectiveEvents fresh() {
      final e = EffectiveEvents(events);
      e.forRef(item);
      e.onDay(PerfData.today);
      e.forOccurrence(key);
      return e;
    }

    final tables = median(fresh);
    final withQueue = median(() {
      buildNowQueue(
        data.at(15),
        DayContext(
          clock: data.clock,
          mizanDay: PerfData.today,
          items: data.items,
          events: fresh(),
          seasons: const SeasonPack([]),
        ),
      );
    });
    print(
      'data change median: resolve + 3 lookup tables '
      '${tables.toStringAsFixed(2)} ms; with first buildNowQueue '
      '${withQueue.toStringAsFixed(2)} ms (budget 30)',
    );
    expect(withQueue, lessThan(30));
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

  test('consistencyUnits over all habits (no budget; reported)', () {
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
  });
}
