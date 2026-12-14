# Mizan 02 — Data Layer & Services Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Give the Flutter app its local database (append-only event log + item revisions), the bridge that feeds the engine and exposes a live Now queue, and the device services: location/time zone, notifications, backup/export, localization scaffold.

**Architecture:** Drift (SQLite) stores definitions as JSON produced by the engine's codecs, and events as typed rows. Repositories hide Drift. A Riverpod layer loads a `DayContext` per Mizan day and recomputes the Now queue on data change and on the clock. Services translate engine output (`PlannedNotification`) into platform calls. No screens beyond what tests need — UI is plan 04.

**Tech Stack:** `drift ^2.36.0`, `drift_flutter ^0.3.1`, `drift_dev ^2.36.0`, `build_runner ^2.17.1`, `flutter_riverpod ^3.5.0`, `path_provider ^2.1.6`, `flutter_local_notifications ^23.0.4`, `timezone ^0.11.2`, `flutter_timezone ^5.1.1`, `geolocator ^14.2.0`, `share_plus ^13.3.1`, `file_picker ^13.6.3`, `intl ^0.20.3`, `flutter_localizations` (SDK).

**Spec:** `Docs/superpowers/specs/2026-12-14-mizan-reboot-design.md` (§6.13–§6.14, §6.17, §6.19, §7.3, §7.6–§7.9). **Depends on:** plan 01 complete (`package:mizan_engine`).

## Global Constraints

- Events are append-only: no code path updates an event row; deletion only through "delete all" (spec §7.3, red line 11).
- The database file is `mizan.sqlite` in `getApplicationSupportDirectory()` (iOS: backed up by iCloud device backup; Android: covered by Auto Backup — keep `android:allowBackup="true"`).
- A migration must never lose data: copy the file to `mizan.sqlite.bak-v<old>` before migrating (spec §7.9).
- No network calls anywhere. No analytics. No accounts.
- All engine instants are `tz.TZDateTime` in the device's IANA zone from `flutter_timezone`.
- Notification permission is requested on first need only (first critical intake, first timed task with a reminder, or enabling adhan) — never at launch (spec §6.14).
- Critical-intake lock-screen text is generic unless the item's `showNameOnLockScreen` is true (red line 4).
- Commit after every task; message ends with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. **Device time zone change while open** (flying Riyadh → London) — the Now queue and the notification schedule must rebuild in the new zone; past events keep their stored zone (Task 3, Task 5 pin this).
2. **App killed during an import** — an interrupted restore must leave the previous database intact (Task 7 pins this: import writes to a temp DB, then swaps).
3. **Notification permission denied** — every feature keeps working; scheduling becomes a no-op without throwing; the settings surface shows the state (Task 6 pins this).
4. **Android exact alarms not granted** — critical/adhan fall back to inexact scheduling and the app exposes `exactAlarmsAllowed == false` for a notice (Task 6 pins this).
5. **Thousands of events** — loading a Mizan day's context must not scan the whole table: queries are bounded by `mizan_day` ranges with indexes (Task 2 pins this with a 50,000-event timing test < 200 ms on desktop test runner).

---

## File Structure

```
lib/
  data/db/database.dart            # Drift database, tables, triggers, migrations, open/backup
  data/db/database.g.dart          # generated
  data/repos/item_repository.dart  # ItemHistory CRUD via revisions
  data/repos/event_log.dart        # append-only API
  data/repos/settings_repository.dart
  data/repos/enrollment_repository.dart
  app/providers.dart               # Riverpod wiring
  app/now_controller.dart          # live NowQueue
  app/day_context_loader.dart      # DayContext for a Mizan day
  services/location_service.dart   # GPS + bundled cities + tz
  services/notification_service.dart
  services/backup_service.dart     # export JSON/CSV, import, delete all
  l10n/app_en.arb, app_ar.arb      # gen-l10n
assets/cities/cities.csv           # bundled city list
drift_schemas/                     # schema dumps for migration tests
test/data/..., test/app/..., test/services/...
```

---

### Task 1: Database schema, append-only trigger, safe open

**Files:**
- Create: `lib/data/db/database.dart`, `build.yaml` (drift options), `drift_schemas/drift_schema_v1.json` (via `dart run drift_dev make-migrations`)
- Modify: `pubspec.yaml` (dependencies above)
- Test: `test/data/database_test.dart`

**Interfaces:**
- Produces: `class MizanDatabase extends _$MizanDatabase` with tables:
  - `ItemRevisions` — `itemId TEXT`, `revision INT`, `effectiveFrom TEXT` (ISO Mizan day), `json TEXT`, `createdAtUtc INT`; PK `(itemId, revision)`.
  - `Events` — `id TEXT PK`, `occurredAtUtc INT` (ms), `mizanDay TEXT`, `hijri TEXT`, `tzName TEXT`, `refKey TEXT`, `occurrenceKey TEXT NULL`, `kind TEXT`, `amount REAL NULL`, `payload TEXT` (JSON); indexes `(mizanDay)`, `(refKey, mizanDay)`, `(occurrenceKey)`.
  - `PathEnrollments` — `itemId TEXT PK`, `pathId TEXT`, `contentVersion INT`, `floor REAL`, `startedOn TEXT`.
  - `SettingsKv` — `key TEXT PK`, `json TEXT`.
  - Trigger created in `onCreate`/migrations: `CREATE TRIGGER events_no_update BEFORE UPDATE ON events BEGIN SELECT RAISE(ABORT, 'events are append-only'); END;`
- `MizanDatabase.forTesting(QueryExecutor e)`; `Future<MizanDatabase> openMizanDatabase()` — resolves `mizan.sqlite` under application support; if it exists and its `PRAGMA user_version` is below `schemaVersion`, copies it to `mizan.sqlite.bak-v<old>` first; uses `driftDatabase(name: ...)` from `drift_flutter` with the resolved path.

- [ ] **Step 1: Write failing tests** (in-memory `NativeDatabase.memory()`): tables exist; inserting an event works; `UPDATE events SET kind='x'` throws with `events are append-only`; the backup helper `backupBeforeMigration(File db, int from, int to)` creates `mizan.sqlite.bak-v1` when `from < to` and nothing when equal.
- [ ] **Step 2: Run** `flutter test test/data/database_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement**, then `dart run build_runner build --delete-conflicting-outputs` and `dart run drift_dev make-migrations`.
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(data): drift schema with append-only events and safe open`

---

### Task 2: Repositories — items, events, settings, enrollments

**Files:**
- Create: `lib/data/repos/{item_repository,event_log,settings_repository,enrollment_repository}.dart`
- Test: `test/data/repos_test.dart`

**Interfaces:**
- Consumes: `MizanDatabase`; engine `Item`, `ItemHistory`, `ItemRevision`, `LogEvent`, `PrayerSettings`, `PathEnrollment`.
- Produces:
  - `class ItemRepository { Future<void> create(Item item, CivilDate effectiveFrom); Future<void> update(Item item, CivilDate effectiveFrom); Future<void> archive(String id, CivilDate effectiveFrom); Future<Map<String, ItemHistory>> loadAll(); Stream<Map<String, ItemHistory>> watchAll(); }` — `update` appends a revision (never rewrites one); throws `ArgumentError` with the messages from `Item.validate()` when invalid.
  - `class EventLog { Future<void> append(LogEvent e); Future<void> appendAll(List<LogEvent> es); Future<List<LogEvent>> range(CivilDate from, CivilDate to); Future<List<LogEvent>> forRef(ItemRef ref, {CivilDate? from}); Future<List<LogEvent>> all(); Stream<int> watchVersion(); Future<void> undo(String eventId, {required DayClock clock, required tz.TZDateTime at}); Future<void> deleteAll(); }` — `undo` appends an `undo` event with `payload {'eventId': id}`; `watchVersion` emits on every append.
  - `class SettingsRepository { Future<PrayerSettings?> prayerSettings(); Future<void> savePrayerSettings(PrayerSettings s); Future<GeoLocation?> location(); Future<void> saveLocation(GeoLocation l, {String? cityLabel}); Future<NotificationPrefs> notificationPrefs(); Future<void> saveNotificationPrefs(NotificationPrefs p); Future<String?> languageCode(); Future<void> saveLanguageCode(String code); Future<bool> arabicDigits(); Future<void> saveArabicDigits(bool v); Future<bool> onboardingDone(); Future<void> setOnboardingDone(); }`
  - `class EnrollmentRepository { Future<void> enroll(PathEnrollment e); Future<Map<String, PathEnrollment>> all(); }`

- [ ] **Step 1: Write failing tests** — create + update keeps two revisions and `ItemHistory.at` returns the right one; invalid item rejected with its validation message; append/range by Mizan day; `undo` appends and the engine's `EffectiveEvents` drops the target; settings round trip; a 50,000-event insert followed by `range` over 3 days completes in < 200 ms (`Stopwatch`).
- [ ] **Step 2: Run** `flutter test test/data/repos_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(data): repositories over the event log and item revisions`

---

### Task 3: Day context loader and live Now controller

**Files:**
- Create: `lib/app/{providers,day_context_loader,now_controller}.dart`
- Test: `test/app/now_controller_test.dart`

**Interfaces:**
- Consumes: repositories (Task 2); engine `DayClock`, `DayContext`, `buildNowQueue`, `SeasonPack`, `PathDef`.
- Produces:
  - `abstract class Clock { tz.TZDateTime now(); }` with `SystemClock(tz.Location)` and `FakeClock` (test).
  - `class ContentBundle { SeasonPack seasons; Map<String, PathDef> paths; static Future<ContentBundle> load(AssetBundle b); }` — reads every JSON under `assets/content/seasons/` and `assets/content/paths/` (declare both folders in `pubspec.yaml` `assets:`).
  - `class DayContextLoader { Future<DayContext> load(CivilDate mizanDay); }` — events loaded for `[mizanDay − 62 days, mizanDay + 1]` (covers consistency window, reserves month and head-start lookback); items and settings from repositories.
  - Riverpod: `clockProvider`, `databaseProvider`, `itemRepositoryProvider`, `eventLogProvider`, `settingsRepositoryProvider`, `contentProvider` (FutureProvider), `dayClockProvider`, `nowQueueProvider` (`StreamProvider<NowQueue>`).
  - `nowQueueProvider` recomputes when: `EventLog.watchVersion` or `ItemRepository.watchAll` emits; the next relevant instant arrives (earliest of: next minute boundary, next card start/end, next prayer start, next axiom boundary); the device time zone changes (`FlutterTimezone.getLocalTimezone()` checked on app resume).
  - `Future<void> log(EventKind kind, {required ItemRef ref, String? occurrenceKey, double? amount, Map<String, Object?> payload})` on a `LogActions` class — stamps via `DayClock.stamp` with a UUID v4 id (use `Random.secure()` hex; no new dependency).

- [ ] **Step 1: Write failing tests** (in-memory DB, `FakeClock` at Riyadh 2026-12-14 08:05, fixture items from plan 01 Task 13): first emission shows metformin; `log(taken)` → next emission has no metformin card; advancing the fake clock to 12:00 emits a queue with the Dhuhr card without any data change; switching the location's zone to `Europe/London` rebuilds with London prayer times.
- [ ] **Step 2: Run** `flutter test test/app/now_controller_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): day context loader and live now queue`

---

### Task 4: Localization scaffold

**Files:**
- Create: `l10n.yaml`, `lib/l10n/app_en.arb`, `lib/l10n/app_ar.arb`, `lib/l10n/digits.dart`
- Modify: `pubspec.yaml` (`flutter: generate: true`, `flutter_localizations`)
- Test: `test/l10n/digits_test.dart`, `test/l10n/arb_parity_test.dart`

**Interfaces:**
- Produces: `AppLocalizations` (gen-l10n) with at least the keys every later plan needs: `reminderGeneric`, `reminderNamed(name)`, `digestTitle(count)`, `endCardUntil(prayer, time)`, `welcomeBack`, `alhamdulillah`, `prayerFajr`…`prayerIsha`, `jumuah`, `taken`, `skipped`, `notSure`, `todaysListLeft(count)`, `factRungDone(rung)`, `factStepReached(step, of)`, `factBestRun(run)`, `factCountSinceRamadan(n)`, `factCountSinceMonth(n)`; `String formatDigits(String s, {required bool arabic})` maps `0-9` ↔ `٠-٩`.
- Arabic copy follows spec §6.10/§6.14 tone: no self-praise, no fear or guilt; mark every Arabic string with `"@key": {"description": "...", "x-review": "native-arabic"}` so the pre-release review can find them.

- [ ] **Step 1: Write failing tests** — `formatDigits('12:05', arabic: true) == '١٢:٠٥'`; ARB parity: every key in `app_en.arb` exists in `app_ar.arb` and vice versa.
- [ ] **Step 2: Run** `flutter test test/l10n` — Expected: FAIL.
- [ ] **Step 3: Implement**, run `flutter gen-l10n`.
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(l10n): arabic and english scaffold with digit formatting`

---

### Task 5: Location and time zone service

**Files:**
- Create: `lib/services/location_service.dart`, `assets/cities/cities.csv`, `tool/build_cities.dart`
- Modify: `ios/Runner/Info.plist` (`NSLocationWhenInUseUsageDescription`), `android/app/src/main/AndroidManifest.xml` (`ACCESS_COARSE_LOCATION`)
- Test: `test/services/location_service_test.dart`

**Interfaces:**
- Produces:
  - `class City { String name; String countryCode; double lat; double lng; String tzName; }`
  - `class LocationService { Future<GeoLocation?> fromDevice(); Future<List<City>> search(String query, {int limit = 20}); Future<String> deviceTimeZone(); CalcMethod suggestedMethodFor(String countryCode); }` — `fromDevice` requests when-in-use permission only when called, uses `geolocator` with low accuracy and a 10 s timeout, and pairs coordinates with `deviceTimeZone()`; returns null on denial (no throw). `suggestedMethodFor` delegates to the engine's `suggestedMethod`.
  - `tool/build_cities.dart` (run once on the build machine, output committed): downloads GeoNames `cities15000.zip` (CC BY 4.0), writes `assets/cities/cities.csv` with columns `name,country,lat,lng,tz`, sorted by name. Add the attribution line "City data © GeoNames, CC BY 4.0" to `README.md`.

- [ ] **Step 1: Write failing tests** — `search('Riy')` returns Riyadh/SA/Asia/Riyadh first; `search('')` returns empty; `suggestedMethodFor('EG') == CalcMethod.egyptian`; `fromDevice` returns null when the injected geolocator fake reports denied.
- [ ] **Step 2: Run** `flutter test test/services/location_service_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement**; run `dart run tool/build_cities.dart` and commit the CSV.
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(services): offline city search and device location`

---

### Task 6: Notification service

**Files:**
- Create: `lib/services/notification_service.dart`
- Modify: `ios/Runner/AppDelegate.swift` (plugin registration per `flutter_local_notifications` README), `ios/Runner/Runner.entitlements` (`com.apple.developer.usernotifications.time-sensitive`), `android/app/src/main/AndroidManifest.xml` (`POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, the plugin's boot and action receivers)
- Test: `test/services/notification_service_test.dart`

**Interfaces:**
- Consumes: engine `planNotifications`, `PlannedNotification`, `NotificationPrefs`; `AppLocalizations` for text.
- Produces:
  - `class NotificationService { Future<void> init(); Future<bool> ensurePermission(); Future<bool> exactAlarmsAllowed(); Future<void> reschedule({required tz.TZDateTime from}); Stream<NotificationAction> actions; }`
  - Android channels: `critical` (max importance), `adhan` (high, custom sound from `assets/audio/adhan/` copied into `android/app/src/main/res/raw/` once licensing is cleared — until then default sound), `tasks` (high), `digest` (default), `axiom` (low).
  - iOS: `InterruptionLevel` mapped 1:1 from the engine's level.
  - Scheduling: `reschedule` cancels all pending, then schedules the `planNotifications` result with `zonedSchedule` using `AndroidScheduleMode.exactAllowWhileIdle` when `exact && exactAlarmsAllowed()`, else `inexactAllowWhileIdle`. Notification `id` = stable 31-bit hash of `PlannedNotification.id`.
  - Actions: critical intake → `TAKEN`, `SKIPPED`; digests and tasks → `DONE` where supported; each action appends the matching event through `LogActions` (`taken`, `doseSkipped`, `done`).
  - `reschedule` is called on: app start, app resume, any `EventLog`/`ItemRepository` change (debounced 2 s), settings change, time zone or location change.
  - If permission is denied, `reschedule` returns without scheduling and without throwing.

- [ ] **Step 1: Write failing tests** with a fake plugin adapter (`NotificationPlatform` interface wrapping the plugin, injected): budget respected (≤ 64 scheduled); critical scheduled exact when allowed and inexact when not; permission denied → zero calls and no exception; a `TAKEN` action appends a `taken` event with the occurrence key; calling `reschedule` twice produces identical ids.
- [ ] **Step 2: Run** `flutter test test/services/notification_service_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement.** Before choosing `SCHEDULE_EXACT_ALARM` vs `USE_EXACT_ALARM`, read the current Google Play "Exact alarm permission" policy page and record the decision and its date in `Docs/release/play-exact-alarm.md` (spec §7.7).
- [ ] **Step 4: Run** — Expected: PASS. Then `flutter build apk --debug` and `flutter build ios --debug --no-codesign` — Expected: both succeed.
- [ ] **Step 5: Commit** `feat(services): prioritized local notifications with actions`

---

### Task 7: Backup — export, import, delete all

**Files:**
- Create: `lib/services/backup_service.dart`
- Test: `test/services/backup_service_test.dart`

**Interfaces:**
- Produces:
  - `class BackupService { Future<File> exportJson(); Future<File> exportEventsCsv(); Future<ImportResult> importJson(File f); Future<void> deleteAll(); }`
  - JSON format `{"format": "mizan-backup", "version": 1, "exportedAtUtc": iso, "itemRevisions": [...], "events": [...], "enrollments": [...], "settings": {...}}` — events use the engine's `LogEvent.toJson`.
  - CSV columns: `id,occurred_at_utc,mizan_day,hijri,tz,ref,occurrence,kind,amount,payload_json`.
  - `importJson` validates `format`/`version` and every item revision (`Item.validate()`), writes into a new temporary database file, and only on success closes the live DB and swaps files (keeping `mizan.sqlite.pre-import`); on any failure the live DB is untouched and `ImportResult.error` explains why.
  - Sharing via `share_plus`; picking via `file_picker` (wired in plan 04 screens).

- [ ] **Step 1: Write failing tests** — export → import into an empty DB reproduces identical item histories and effective events; a file with `version: 99` is rejected and the live DB unchanged; a corrupted event in the middle aborts with the live DB unchanged; CSV has a header plus one row per event; `deleteAll` empties all four tables.
- [ ] **Step 2: Run** `flutter test test/services/backup_service_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(services): json/csv export and atomic import`

---

### Task 8: Verification

- [ ] **Step 1: Run** `flutter analyze && flutter test && (cd packages/engine && dart test)` — Expected: no analyzer issues; all tests PASS.
- [ ] **Step 2: Run** `flutter build apk --debug && flutter build ios --debug --no-codesign` — Expected: both succeed.
- [ ] **Step 3: Commit** any fixes: `chore: data layer verification fixes` (skip if nothing changed).
