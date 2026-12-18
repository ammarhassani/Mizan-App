# Performance

Measured on the Windows dev PC (engine) and the `mizan_pixel` emulator (cold start). Budgets are from plan 06, Task 10.

## The dataset

`packages/engine/test/perf/perf_fixture.dart` builds it: 60 items (10 habits, 5 intakes with 2 critical at 3 doses each, 3 axioms, 42 tasks) and 37,970 events over two years (15 Dec 2024 to 13 Dec 2026). No path enrolments: the engine's queue does not read them.

## Engine benchmarks

Median of 20 runs after one warm-up, `dart test`:

| Operation | Median | Budget |
|---|---|---|
| `buildNowQueue` | 7.8 ms | < 20 ms |
| `DayContext` build (what `DayContextLoader.load` does) | < 0.001 ms | < 30 ms |
| `EffectiveEvents` resolve of all 37,970 events (once per data change) | 8.8 ms | < 30 ms |
| `consistencyFor` over the 10 habits, warm | 6.5 ms | < 100 ms |
| `consistencyFor` over the 10 habits, brand-new clock | about 180-220 ms | not budgeted |
| `consistencyUnits` over the 10 habits | 10.8 ms | none |

- `DayContextLoader` sits in `lib/app/day_context_loader.dart` with Flutter imports (`AssetBundle`), so it cannot run under `dart test`. `load` is only a `DayContext` constructor over snapshots already in memory, so that is what is timed. The cost of a data change is the `EffectiveEvents` resolve.
- The first run of `consistencyFor` was 200 ms, over budget. The cause: `DayClock.hijriDaytime` was recomputed for each unit of each habit. It is now cached per clock (`packages/engine/lib/src/calendar/day_clock.dart`), and the warm figure fell from about 200 ms to 6.5 ms.
- The cold figure is dominated by the adhan maths for 730 prayer days (about 130 ms, in `prayerDay`). It is paid once per `DayClock`, which lives until a setting changes, so it is the first open of Stats after launch. The Now queue pays the same for its own days.
- The engine's other timing tests (`EventCache` 50,000 events and `EventLog` 50,000 events, in `test/app/event_cache_test.dart` and `test/data/repos_test.dart`) belong to the root app, so the engine's `perf` tag does not cover them. If either flakes under load again, tag them `perf` in the root `dart_test.yaml`.

Run: `cd packages/engine && dart test -t perf --run-skipped`. The `perf` tag is skipped by default (`packages/engine/dart_test.yaml`).

## Stats and habit screens

`StatsScreen` and `HabitScreen` watch `nowViewProvider`, which emits on every minute tick, and used to recount every habit's whole history each time. `lib/app/habit_stats.dart` now memoizes `consistencyFor` and `consistencyUnits` per habit. The key is the items snapshot, the events snapshot, the day clock (settings) and the Mizan day. Any data or settings change builds new snapshots, and the Mizan day rolling over changes the day. Test: `stats recompute only on change` (`test/ui/review/stats_test.dart`): five minutes of ticks, with no data change, recompute nothing.

## Database size (Auto Backup, R3)

The dataset above, written through the app's own `ItemRepository` and `EventLog` into an on-disk drift/SQLite file, then `PRAGMA wal_checkpoint(TRUNCATE)`:

- **8,454,144 bytes (8.1 MiB)**, with no WAL left.
- The Android Auto Backup limit is 25 MB. The margin is about 16.9 MB; the file is a third of the limit.

At the same rate (about 220 bytes an event), the limit is reached at about 110,000 events, around six years of this use.

## Cold start

`flutter build apk --profile`, on the `mizan_pixel` emulator (`emulator-5554`, a profile build on an emulator, not a phone):

```
flutter emulators --launch mizan_pixel
adb -s emulator-5554 install -r build\app\outputs\flutter-apk\app-profile.apk
adb -s emulator-5554 shell am force-stop com.mizanapp.app
adb -s emulator-5554 shell am start -W -n com.mizanapp.app/.MainActivity
adb -s emulator-5554 emu kill
```

`TotalTime` of 6 runs, in ms: 2193, 1967, 2087, 2650, 2104, 2035. **Median 2096 ms.**

This is over the 2000 ms line, so it is flagged. It is not a gate. It is an emulator (software GPU, shared with the host), the first start also loads Flutter and the Dart snapshot, and the app had no data of its own (a fresh install, not a populated Now). Recheck on a real device before release.
