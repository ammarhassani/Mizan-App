# Plan 02 — Executor Rulings and Carry-Forward

Plan 02 (Data Layer & Services) was executed with subagent-driven development: an engine Task 0, Tasks 1–8, a review per task, and a final whole-branch review with one fix wave. Where the plan was ambiguous, wrong, or blocked by the build machine, the executor ruled and kept going. Each ruling is listed below with its cost if wrong.

Result: 99 app tests and 257 engine tests pass, and `flutter analyze` is clean. The commits are `75aa7fc..0ea39a6` on `reboot`.

**Machine note:** this was built on Windows (Flutter 3.44.4 / Dart 3.12.2) with no Android SDK and no Xcode. **`flutter build apk --debug` and `flutter build ios --debug --no-codesign` have not been run.** Run them on the Mac before relying on the platform files (Gradle, manifest, entitlements, AppDelegate).

## Environment and dependencies

| # | Ruling | Cost if wrong |
|---|---|---|
| P1 | Platform builds are skipped on this machine; the owner runs them on the Mac. | Platform config errors surface later. |
| P10 | Each task added only its own dependencies. | — |
| Accepted | `drift`/`drift_dev` are pinned to 2.34.0, because `drift_dev` ≥ 2.34.1 needs analyzer 13, which conflicts with Flutter 3.44's `flutter_test` pins. `intl ^0.20.2` is pinned by `flutter_localizations`. | Revisit both on Flutter 3.47. |
| T6 | Android build config required by `flutter_local_notifications` 23: core library desugaring (`desugar_jdk_libs:2.1.4`), `compileSdk = 37`, AGP 9.1.1. | — |

## Engine carry fixes (Task 0)

| # | Ruling | Cost if wrong |
|---|---|---|
| P2a | When prayer times come out unordered at high latitudes, `computePrayerDay` retries with the latitude stepped 1° toward ±65° (then toward 0°), keeping the longitude, zone and settings. It no longer crashes in Tromsø, Murmansk, Longyearbyen, Reykjavik or McMurdo. | On those days, far-north users get times from a lower latitude. |
| P2b | `taskStats` takes the full item map, so tasks anchored on an axiom resolve. | — |
| P2c | `ItemHistory` sorts stably, so the later of two same-day revisions wins. | — |

## Database and repositories

| # | Ruling | Cost if wrong |
|---|---|---|
| P11 | `events.occurredAtUtc` stores **microseconds**, not the plan's milliseconds, so events round-trip losslessly. | — |
| P12 | The migration backup is `mizan.sqlite.bak-v<from>`. Every open re-creates the append-only trigger (`IF NOT EXISTS`). | — |
| P13 / P45 | Revision numbers count up per item. Same-day edits append a revision; edits dated earlier than the latest revision are rejected. | Back-dating needs a UI decision. |
| P14 | Events use plain `insert` only (REPLACE would bypass the append-only trigger). Delete-all is the only delete. | — |
| P16 / P26 | An undo carries its target's ref and is stamped at least 1 µs after its target. | — |
| P19 | Drift row classes are `ItemRevisionRow`, `EventRow`, `PathEnrollmentRow` and `SettingRow`, so they don't clash with the engine's types. | — |
| P25a | A corrupt event or revision row throws a typed `CorruptDataException`. It is never skipped, because skipping an undo would bring back an undone event. | Plan 04 needs a recovery screen. |
| P25b | A corrupt settings value falls back to its default. | A corrupt `prayerSettings` silently becomes MWL (see carry M11). |

## Live Now queue

| # | Ruling | Cost if wrong |
|---|---|---|
| P3 / P20 / P42 | `EventCache` keeps the **complete** effective history in memory, which the engine requires. Steps: load once; fetch rows inclusively from the last rowid; check the first row's identity and the count (rowids restart after delete-all); otherwise reload in full. After a failed load, it recovers on the next successful refresh. | Startup decode of 50k events takes 0.45–0.66 s on desktop. Moving it off the UI isolate is carried to plan 06. |
| P21 | The queue recomputes at each minute boundary, through an injectable ticker. Snooze can resurface up to 59 s late. | Cosmetic. |
| P22 / P28 / P44 | A settings change rebuilds the Now queue. On resume, a location that follows the device is re-read, but only if permission is already granted and no city was chosen in the meantime. A manually chosen city never changes. | — |
| P23 | With no location the provider reports `SetupRequired`. With no prayer settings it uses MWL defaults. | — |
| P40 | `databaseProvider` owns the connection. A restore swaps files, then invalidates the provider, and everything rebuilds. | — |
| P41 | `lib/app/bootstrap.dart` does the start-up work: time zones, database preparation, the container, keeping the notification scheduler running for the app's lifetime, and the resume hook. `lib/main.dart` shows an empty localized `MaterialApp` until plan 04. | — |

## Localization, location, notifications, backup

| # | Ruling | Cost if wrong |
|---|---|---|
| P7 | Arabic ARB strings carry `"x-review": "native-arabic"`. Plurals interpolate `{count}` in Western digits, and callers apply `formatDigits`. | Plan 04 must apply `formatDigits` consistently. |
| P27 | The city CSV comes from GeoNames cities15000 (34,280 rows, 1.9 MB). Columns: `name,country,lat,lng,tz,population,ascii`. Search runs over the Latin name and the ASCII name. **Arabic-script search is not supported yet.** | Searching "الرياض" finds nothing until it is added. |
| P29–P32, P37, P38, P43, P47 | Notifications:<br>• Text is localized through `AppLocalizations`.<br>• The payload is `{ref, occurrenceKey}`.<br>• TAKEN/SKIPPED/DONE open the app and log the matching event. A cold-start launch action is handled once per process.<br>• `reschedule` never asks for permission.<br>• Runs are serialized. A failing item is retried inexact once.<br>• The language falls back to the device locale (ar/en). | — |
| P9 | The platform notification id is FNV-1a 32-bit, masked to 31 bits. | — |
| T6 | Exact alarms: the app uses `SCHEDULE_EXACT_ALARM` with the user-grant flow (see `Docs/release/play-exact-alarm.md`). | Play may also accept `USE_EXACT_ALARM`; revisit at release. |
| P39 | On `SetupRequired` (for example after delete-all) all pending notifications are cancelled. On `CorruptDataException` the last good plan is kept. A user with a location but no items still gets adhan. | — |
| P33 / P34 / P46 | Backup returns `File`s; plan 04 adds the share and pick plugins.<br>• Import is a full **restore**: validate first, write a temp DB, then two renames. `mizan.sqlite.pre-import` is kept, and an interrupted swap is recovered at start-up.<br>• Import failures return an `ImportError` code; plan 04 localizes them. | — |
| P39 | Delete-all empties the tables and runs `VACUUM`. It also deletes `.pre-import`, `.bak-v*`, the temp-import sidecars, and every file in `<temp>/exports`. | Plan 04 must keep exports only in `<temp>/exports`. |
| Owner | Notification budget order: medicine first (decided 2026-12-14). | — |

Plan text correction: plan 02's Global Constraint "all engine instants in the device's IANA zone" is stale. The engine uses the **location's** zone (plan 01 R79). The device zone matters only for a location that follows the device.

## Carry-forward

**Plan 03 (prototype):** none from plan 02. The prototype uses the engine directly with an in-memory fixture.

**Plan 04 (screens):**
- **Recovery and import:**
  - A recovery screen for `CorruptDataException`, with a raw-row export. Add that export to `BackupService`, and wrap export reads in one transaction.
  - Map `ImportError` codes to localized text; `invalidData` also covers disk and I/O failures.
- **Localization:**
  - Localize the Android notification channel names, and refresh action labels when the language changes.
  - Add an Arabic `InfoPlist.strings`.
  - Add Arabic-script city search (GeoNames alternate names, lang=ar).
- **Notifications:**
  - Call `NotificationScheduler.ensurePermission()` on first need: adding a critical intake or a timed task, or enabling adhan.
  - Make digests list what's due (spec §6.14), not just a count.
- **Settings:**
  - Surface "review prayer settings" when stored settings are corrupt, instead of silently using MWL.
  - Decide how back-dated item edits work.
- **Start-up and data:**
  - Wrap `boot()` in `main()` with error handling (a corrupt DB file today gives a blank start).
  - Keep exports in `<temp>/exports`.
  - Mention in the privacy copy that `.pre-import` keeps the old data until delete-all.
- **From plan 01:**
  - A timed task card shows the item's own time.
  - A night habit's previous day reads as missed until the make-up is logged.
  - Snooze and Skip on prayer cards.
  - Align the four definitions of "travelling".
  - Excused-break banner wording.

**Plan 06 (polish and release):**
- **Background refresh.** Use BGAppRefreshTask / WorkManager. Today the 48 h window stops getting topped up if the app isn't opened for two days, which matters most for critical intake. Consider a longer critical-intake horizon on Android.
- **Android packaging:**
  - Exclude `.pre-import` and `.bak-v*` from Auto Backup (25 MB cap).
  - Add a monochrome notification icon plus `keep.xml`.
- **Runtime:**
  - Decode 50k events off the UI isolate.
  - Detect zone changes while the app stays in the foreground.
- **Minor hardening:**
  - Guard notification-plan writes after a DB swap (a small stale-alarm window).
  - Delete the import-tmp `-journal` on prepare.
  - Recreate the export folder before writing.
  - Assert that `outDir` is not the DB folder.
