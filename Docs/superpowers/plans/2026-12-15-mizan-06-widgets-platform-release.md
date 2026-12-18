# Mizan 06: Widgets, Platform Polish and Release Prep Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. Do **not** use the frontend-design skill (owner rulings R19 and R20: Claude Design owns the look).

**Goal:** make Mizan ready for the owner's daily use and for the release gates. This plan covers:
- home widgets on Android and iOS;
- background rescheduling;
- the adhan sound, behind a licence check;
- Android reliability and data-safety drills;
- accessibility and performance passes;
- the 90-day novelty rule;
- the release checklist.

**Architecture:**
- **Shared Dart core.** The Dart side builds one JSON *widget snapshot* from the same engine output as Now, and publishes it with `home_widget` after every notification replan, so one trigger keeps both fresh.
- **Native widgets** read only that snapshot. Android uses RemoteViews in Kotlin; iOS uses WidgetKit in Swift.
- **Widget taps.** A widget's Done or quick-add runs a headless Dart callback. It boots the app's services without UI, checks the tap against a fresh queue, writes through `LogActions`, then replans and republishes.
- **Background replan.** A periodic `workmanager` task runs the same headless path.

**Tech Stack:**
- Flutter 3.44+ and `mizan_engine` (workspace).
- New dependencies: `home_widget` (0.9 or later) and `workmanager` (0.10 or later), added with `flutter pub add`. Record the resolved versions in the task report.
- Native code: Kotlin RemoteViews on Android; SwiftUI WidgetKit and AppIntents on iOS 17+.

**Spec:** `Docs/superpowers/specs/2026-12-14-mizan-reboot-design.md`: §6.14, §6.15, §6.16 (the 90-day window), §6.17 (sounds), §7.6–§7.9, §8.

**Read with:**
- `Docs/superpowers/plans/2026-12-14-mizan-04-rulings.md`: rulings R1–R32 (R23 and R32 confirmed by the owner) and the carry-forward list.
- `Docs/app/REVIEW.md`.
- `Docs/fiqh/2026-12-14-decisions.md`.

**Depends on:** plans 01–05 complete.

**Where each part runs:**
- **Part A (Tasks 1–12)** runs on the Windows PC with the `mizan_pixel` emulator. After Part A, the final whole-branch review runs. When its verification passes, push with `git push origin reboot --follow-tags`.
- **Part B (Tasks 13–14)** needs Xcode and runs in a session on the owner's Mac. Part B gets its own review and push.

**Not in this plan:**
- Live Activities and the Apple Watch (M2).
- Integrations (M3).
- Visual design, the app icon and the splash screen (Claude Design).
- Public release itself (a separate step after M1, spec §8).

## Global Constraints

- **Red lines** (spec §9) apply to widgets, background work and copy:
  - Nothing ranks above prayer.
  - No points, streak-loss copy, red or "overdue".
  - No "late" inside a valid window.
  - No game elements and no Done for critical intake.
  - Critical item names stay hidden by default wherever they can be seen without unlocking the phone. Home-screen widgets count, just like the lock screen; the per-item `showNameOnLockScreen` decides.
  - Excused states never ask a reason, never appear in summaries, and no prayer is named while prayers are hidden.
  - No data leaves the device.
- **No network.** The release Android manifest must not request `android.permission.INTERNET`. Widgets and background tasks use local storage only.
- **Design ownership (R19/R20):**
  - Flutter visuals compose `lib/design/` pieces only.
  - Colours are defined only in `lib/design/tokens.dart`.
  - Native widget code never hardcodes a colour: it reads the palette from the snapshot.
  - Native layouts are plain and functional; Claude Design restyles them later.
- **Strings:**
  - Every user-facing string the app shows is an ARB key in `lib/l10n/app_en.arb` and `app_ar.arb`, and every Arabic key carries `"x-review": "native-arabic"`.
  - Widget text arrives already localized in the snapshot.
  - The only native strings are the widget-picker names and descriptions. They live in Android `strings.xml` (`values/` and `values-ar/`) and iOS `Localizable.strings` (`en`, `ar`).
  - Every number goes through `formatDigits` (`lib/l10n/digits.dart`) according to the digit setting.
- **RTL:**
  - Flutter code uses directional insets and alignment only.
  - Native widgets set the layout direction from the snapshot's `rtl`, not from the device locale, because the app has its own language setting.
- **Permissions** are asked on first need only. Plan 06 adds no new runtime permission. In particular, no `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` (Play policy) and no background location.
- **Notifications (§7.6):**
  - The rolling window is about 48 hours, with at most 64 pending on iOS.
  - The priority order is critical intake > timed tasks > adhan > digests.
  - Every new write path (a widget tap, a background run) replans through `NotificationScheduler`.
- **Engine purity:** `packages/engine` stays pure Dart, and engine changes are test-first.
- **Fiqh:** any new worship wording or ruling is sourced only from Ibn Baz, Ibn Uthaymeen, or the Permanent Committee / Council of Senior Scholars.
- **Builds:**
  - Use this Windows PC: Flutter, JDK 21 and the Android SDK.
  - The emulator is `flutter emulators --launch mizan_pixel`, then `emulator-5554`.
  - Never kill all `dart.exe` or `java.exe` processes. Kill by PID only.
  - Shut the emulator down after use with `adb emu kill`.
- **Commits:**
  - Commit after every task, staging only that task's files.
  - The message ends with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
  - Do not push until the final review of Part A passes.
- **Verification before every commit:**
  - `cd packages/engine && dart analyze && dart test`
  - root `flutter analyze && flutter test`

## Review Focus

1. **A stale widget tap.** The item was already done in the app, the Mizan day rolled over at Fajr, or the item was stopped. Expected: nothing is logged twice or to the wrong day, and the widget refreshes. Pinned in Task 4 (`stale taps log nothing`).
2. **The phone is not opened for three or more days.**
   - Expected: notifications keep arriving through the background replan.
   - Expected: a widget never shows a past item as "next", and shows a neutral state once its snapshot runs out.
   - Pinned in Task 2 (`replan after three days untouched`), Task 3 (`validUntil`) and Task 5 (`expired snapshot shows the neutral state`).
3. **A settings change.** This covers language, digits, theme, Calm mode, or Excused starting. Expected: every widget republishes at once, with no stale English and no prayer name after Excused begins. Pinned in Task 3 (`settings change republishes`).
4. **A widget write while the app holds the database in another isolate.** Expected: the app shows the new log when it comes back to the front, and no write is lost. Pinned in Task 2 (`resume re-reads writes from another connection`) and Task 4.
5. **The release build (R8 shrinking).** Expected: scheduled notifications, the boot receiver and widget taps still work. Pinned in Task 7 (the release-APK drill).

---

## File Structure

```
lib/app/headless.dart              runHeadless: boot services without UI, run, dispose (Task 2)
lib/app/widget_snapshot.dart       buildWidgetSnapshot: pure, engine output → snapshot JSON (Task 3)
lib/services/background_service.dart   workmanager callbackDispatcher, kReplanTask (Task 2)
lib/services/widget_service.dart   WidgetPlatform (home_widget), WidgetPublisher (Task 3)
lib/services/widget_actions.dart   widgetCallback, handleWidgetUri (Task 4)
lib/services/adhan_sounds.dart     kAdhanSounds (cleared sounds only) (Task 6)
lib/services/platform_service.dart MethodChannel 'mizan/platform' (Task 7)
lib/ui/settings/reliability_screen.dart  "Reminders not arriving?" (Task 7)
packages/engine/lib/src/paths/novelty.dart  noveltyAllows (Task 1)
android/app/src/main/kotlin/com/mizanapp/app/widgets/  Snapshot.kt + 3 providers (Task 5)
android/app/src/main/res/{layout,xml,values,values-ar}/  widget layouts, info, strings (Tasks 5, 8, 12)
ios/MizanWidgets/                  WidgetKit extension (Task 13, Mac)
Docs/release/{CHECKLIST.md, adhan-audio.md, hadith-check.md}  (Tasks 6, 12)
Docs/app/{RELIABILITY,DATA_SAFETY,ACCESSIBILITY,PERFORMANCE}.md (Tasks 7–10)
tool/hadith_refs.dart              writes Docs/release/hadith-check.md (Task 12)
```

---

# Part A: on the Windows PC

### Task 1: The 90-day novelty window (engine)

Spec §6.16: "The first 90 days are treated as the habit-forming window: new rungs and season content are timed to land around weeks 2–6 (novelty dip)."

**The ruling this task implements:**
- The new things a user is offered (step-up offers and "fresh start" cards) are held back in week 1.
- After week 1 they come at most one per 7 days until day 90. After that, the usual rules apply.
- Date-bound worship season cards (Ashura, the White Days, Ramadan and the like) are **never** held. Missing a dated Sunnah costs more than novelty pacing.
- The next rung still appears the moment one completes (§6.8). That is progress, not new content.

**Files:**
- Create: `packages/engine/lib/src/paths/novelty.dart`. Export it from `packages/engine/lib/mizan_engine.dart`.
- Modify:
  - `lib/data/repos/settings_repository.dart`: `firstDay()`, written by `setOnboardingDone`;
  - the step-up offer sites on Now and on the habit screen;
  - the `freshStart` card site.
- Test: `packages/engine/test/paths/novelty_test.dart`, `test/ui/habits/habits_test.dart`, `test/ui/now/now_screen_test.dart`.

**Interfaces:**
- Produces:
  - `const kNoveltyDays = 90, kNoveltyQuietDays = 7, kNoveltySpacingDays = 7;`
  - `bool noveltyAllows({required CivilDate firstDay, required CivilDate today, CivilDate? lastIntroduced})`.
  - `Future<CivilDate> SettingsRepository.firstDay()`: the stored onboarding day; else the earliest event's Mizan day; else today. Once a value is found it is stored, so it never moves.
  - `CivilDate? lastIntroducedOn(EffectiveEvents events, Map<String, CivilDate> stepUpDeclines)`: the latest Mizan day of a `stepUpAccepted` event or a decline. It lives in `lib/app/`, because the declines are app settings.

- [ ] **Step 1: Write the failing engine tests** in `novelty_test.dart`:
  - `noveltyAllows(firstDay: d, today: d.addDays(6))` is false.
  - At `d.addDays(7)` with `lastIntroduced: null`, it is true.
  - At `d.addDays(10)` with `lastIntroduced: d.addDays(7)`, it is false.
  - At `d.addDays(14)` with `lastIntroduced: d.addDays(7)`, it is true.
  - At `d.addDays(95)` with `lastIntroduced: d.addDays(94)`, it is true.
- [ ] **Step 2: Run** `cd packages/engine && dart test test/paths/novelty_test.dart`. Expected: FAIL (`noveltyAllows` is undefined).
- [ ] **Step 3: Implement** `noveltyAllows`.
- [ ] **Step 4: Write the failing app tests:**
  - `step-up waits out the first week`: a habit that is step-up eligible on day 5 shows no offer on Now or the habit screen. On day 8 it does.
  - `one new thing a week`: a step-up accepted on day 8 → a second eligible habit gets no offer until day 15.
  - `fresh start waits, dated seasons do not`:
    - a `freshStart` card due on day 3 is hidden, and shows on day 8;
    - an Ashura card on day 2 shows.
  - `firstDay falls back and sticks`:
    - with no stored day it returns the earliest event's day;
    - with no events it returns today;
    - a second call returns the same value.
- [ ] **Step 5: Run.** Expected: FAIL. **Step 6:** Implement `firstDay()` and `lastIntroducedOn`, and gate the step-up and fresh-start sites with `noveltyAllows`.
- [ ] **Step 7: Run** the full verification. Expected: PASS.
- [ ] **Step 8: Commit** `feat(engine): the 90-day novelty window`.

---

### Task 2: The headless runtime and background replan

**Files:**
- Create: `lib/app/headless.dart`, `lib/services/background_service.dart`.
- Modify:
  - `lib/main.dart`: `Workmanager().initialize(callbackDispatcher)`, and register the periodic task once.
  - `lib/app/bootstrap.dart`: `onResume` marks the tables updated.
  - `ios/Runner/Info.plist`: `BGTaskSchedulerPermittedIdentifiers` = [`mizan.replan`], and `UIBackgroundModes` gains `fetch` and `processing`. Task 14 verifies the iOS side.
  - `pubspec.yaml`.
- Test: `test/app/headless_test.dart`, `test/app/bootstrap_test.dart`.

**Interfaces:**
- Consumes: `boot()`, `MizanServices`, `notificationSchedulerProvider`, `databaseProvider` (plan 04).
- Produces:
  - `Future<T> runHeadless<T>(Future<T> Function(ProviderContainer c) body, {File? database, List<Override> overrides = const []})`. It boots with `boot()`, keeps no lifecycle listener, and disposes the container in `finally`.
  - `const kReplanTask = 'mizan.replan'; const kReplanEvery = Duration(hours: 3);` (tunable).
  - `@pragma('vm:entry-point') void callbackDispatcher()`.
  - `Future<bool> handleBackgroundTask(String task)`. It returns true when done, and false (retry later) when the boot fails. It never throws.

- [ ] **Step 1: Write the failing tests:**
  - `headless replan schedules the window`: a temp DB holds a critical dose tomorrow at 08:00, with a fake notification platform. `runHeadless((c) => c.read(notificationSchedulerProvider).runNow())` leaves that dose pending. A second `runHeadless` on the same file then works, so no handle was left open.
  - `replan after three days untouched`:
    - Schedule at day 0; the pending window ends by day 2.
    - Move the `FakeClock` to day 3 and run `handleBackgroundTask(kReplanTask)`.
    - The pending window now covers days 3–5, and nothing from day 2 or earlier is pending.
  - `background task survives a failed boot`: with a database path that cannot open, `handleBackgroundTask(kReplanTask)` returns false and throws nothing.
  - `resume re-reads writes from another connection`: an event is appended through a second `MizanDatabase` on the same file. `services.onResume()` → `eventsProvider` emits it.
- [ ] **Step 2: Run** `flutter test test/app/headless_test.dart test/app/bootstrap_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
  - `onResume` calls `database.markTablesUpdated` for the items, events and settings tables, then does the existing clock and location refresh.
  - Register the periodic task with `ExistingPeriodicWorkPolicy.keep` and no network constraint.
- [ ] **Step 4: Run** the full verification. Expected: PASS.
- [ ] **Step 5: Check on the emulator.**
  - Install a debug build.
  - Force the periodic work once (the WorkManager diagnostics broadcast, or `adb shell cmd jobscheduler run -f com.mizanapp.app <jobId>`).
  - Confirm the pending notifications were rewritten. Read them with `adb shell dumpsys notification` or `dumpsys alarm`.
  - Record the commands and their output in the report.
- [ ] **Step 6: Commit** `feat(app): headless runtime and background replan`.

---

### Task 3: The widget snapshot and publisher

**Snapshot JSON, version 1.** This is a contract that Tasks 5 and 13 read.

```json
{
  "v": 1,
  "rtl": false,
  "arabicDigits": false,
  "builtAt": 0,
  "validUntil": 0,
  "todayUntil": 0,
  "hijriUntil": 0,
  "palette": {"light": {"wall":0,"wallShade":0,"ink":0,"inkSoft":0,"accent":0,"onAccent":0},
              "dark":  {"wall":0,"wallShade":0,"ink":0,"inkSoft":0,"accent":0,"onAccent":0}},
  "strings": {"next":"","nothingDue":"","openApp":"","done":"","more":""},
  "next":  [{"from":0,"until":0,"title":"","when":"","kind":"prayer|axiom|intake|habit|task","action":null}],
  "today": [{"title":"","done":false,"action":null,"add":{"label":"","uri":""}}],
  "todayMore": 0,
  "prayer": {"name":"","at":0},
  "hijri": ""
}
```

- Times are epoch milliseconds. Colours are ARGB ints.
- `action` is a `mizan://widget/...` URI (Task 4), or `null`.
- `prayer` is `null` while prayers are hidden.

**Files:**
- Create: `lib/app/widget_snapshot.dart`, `lib/services/widget_service.dart`.
- Modify:
  - `lib/app/notification_scheduler.dart`: publish after each run;
  - `lib/app/providers.dart`: `widgetPlatformProvider`, `widgetPublisherProvider`;
  - `test/fakes.dart`: `FakeWidgetPlatform`;
  - `pubspec.yaml`.
- Test: `test/app/widget_snapshot_test.dart`, `test/services/widget_service_test.dart`.

**Interfaces:**
- Consumes:
  - `DayContextLoader`, `buildNowQueue`, `lookupAppLocalizations(Locale)`, `formatDigits`, `MizanTokens`;
  - the plan 04 `afterOn` anchor helper (`lib/app/l10n_ext.dart`), so a prayer-anchored item shows the time while prayers are hidden.
- Produces:
  - `WidgetSnapshot buildWidgetSnapshot({required tz.TZDateTime now, required DayContext today, required DayContext tomorrow, required AppLocalizations l, required bool arabicDigits, required MizanTokens tokens})`.
  - `Map<String, Object?> WidgetSnapshot.toJson()`.
  - `abstract interface class WidgetPlatform { Future<void> save(String json); Future<void> refresh(); }`, implemented by `HomeWidgetPlatform`. It calls `HomeWidget.setAppGroupId('group.com.mizanapp.app')`, saves the snapshot under the key `snapshot`, and updates the three widget providers.
  - `class WidgetPublisher { Future<void> publish(); }`.
  - The key `snapshot` and the app group id `group.com.mizanapp.app` are the contract for Tasks 5 and 13.

**Rules the builder pins:**
- **`next`:**
  - Holds up to 8 timed entries over today and tomorrow, sorted by `from`.
  - Prayers come first among entries whose windows overlap (red line 1): a prayer moves ahead of any earlier-starting entry that overlaps it, so at every instant the first entry covering it is a prayer when one covers it. The list is therefore not strictly sorted by `from` (ruling R8).
  - Anytime items never appear in `next`; they go only in `today` (red line 9).
- **`today`:**
  - Shows at most 5 rows from Today's list, with `todayMore` as the rest.
  - `add` comes from the item's first quick-add.
  - Critical intake rows have neither `action` nor `add`.
- **Critical intake:**
  - `action` is always `null`.
  - The title is generic (the ARB key used for lock-screen notifications) unless `showNameOnLockScreen` is set.
- **Prayers:** a prayer entry has `action: null`, and a tap opens the app.
- **While prayers are hidden** (Excused):
  - there are no prayer entries and `prayer` is `null`;
  - anchored items show a time, never a prayer name.
- **`validUntil`:** the last entry's `until`, but no later than `builtAt` + 24 h.

- [ ] **Step 1: Write the failing builder tests** in `widget_snapshot_test.dart`:
  - `prayer wins the overlap`: at 12:00 with Dhuhr open and a habit due at 11:55, the first entry covering 12:00 is Dhuhr.
  - `critical intake has no Done and no name`:
    - with `showNameOnLockScreen: false`, the title is the generic text and `action` is null;
    - with `true`, the title is the item's name and `action` is still null.
  - `anytime items stay in today`: an anytime habit is in `today` and absent from `next`.
  - `today is capped`: 7 open anytime items → 5 rows and `todayMore == 2`.
  - `excused names no prayer`: with an Excused period in force:
    - `prayer` is null and there are no `kind == 'prayer'` entries;
    - a habit anchored "after Asr" has a `when` with no prayer name, in en and ar, scanned with the plan 04 Excused regex.
  - `arabic and digits`: with locale `ar`, `rtl` is true and the strings are Arabic. With `arabicDigits` set, `when` contains no ASCII digits.
  - `palette comes from tokens`: `palette.light.ink` equals the light `MizanPalette.ink.toARGB32()`, and likewise for dark.
  - `validUntil`: it is at most `builtAt` + 24 h.
- [ ] **Step 2: Write the failing publisher tests** in `widget_service_test.dart`:
  - `every replan publishes`: a data change → a scheduler run → `FakeWidgetPlatform.saved` has 1 snapshot, and `refresh` was called.
  - `settings change republishes`: switching the language to `ar` gives a snapshot with Arabic strings. Starting Excused gives one with `prayer == null`. Each publish happens within the scheduler's debounce.
- [ ] **Step 3: Run** `flutter test test/app/widget_snapshot_test.dart test/services/widget_service_test.dart`. Expected: FAIL.
- [ ] **Step 4: Implement.** The publisher runs at the end of each `NotificationScheduler` loop, so the background replan (Task 2) publishes too. A publish failure is caught and never stops the notification run.
- [ ] **Step 5: Run** the full verification. Expected: PASS.
- [ ] **Step 6: Commit** `feat(app): widget snapshot and publisher`.

---

### Task 4: Widget actions (the headless callback)

**URI scheme** (the builder in Task 3 writes these):
- `mizan://widget/done?item=<id>&occ=<occurrenceKey>&day=<yyyy-mm-dd>`
- `mizan://widget/add?item=<id>&amount=<n>&day=<yyyy-mm-dd>`

**Files:**
- Create: `lib/services/widget_actions.dart`.
- Modify:
  - `lib/main.dart`: `HomeWidget.registerInteractivityCallback(widgetCallback)`;
  - `lib/app/widget_snapshot.dart`: emit the URIs.
- Test: `test/services/widget_actions_test.dart`.

**Interfaces:**
- Consumes: `runHeadless` (Task 2), `logActionsProvider`, `nowViewProvider` (or `DayContextLoader` + `buildNowQueue`), `widgetPublisherProvider` (Task 3).
- Produces:
  - `enum WidgetActionResult { logged, stale, refused, invalid }`.
  - `Future<WidgetActionResult> handleWidgetUri(ProviderContainer c, Uri? uri)`.
  - `@pragma('vm:entry-point') Future<void> widgetCallback(Uri? uri)`. It runs `handleWidgetUri` through `runHeadless`, then replans and publishes whatever the result.

- [ ] **Step 1: Write the failing tests** (temp DB, `FakeClock`, fake notification and widget platforms):
  - `done logs once`: a due habit's URI → `logged`. One `done` event exists, with that `occurrenceKey` and today's Mizan day. A republish follows.
  - `stale taps log nothing`. Each of these returns `stale` and adds no event:
    - the same URI a second time;
    - a URI whose `day` is yesterday, after Fajr has rolled the day;
    - a URI for a stopped (archived) item.
  - `critical and prayers are refused`:
    - a hand-built done URI for a critical intake → `refused`, no event;
    - one for a prayer ref → `refused`, no event.
  - `quick add`: the amount equals the item's first quick-add → one `amountAdded` event. An amount not among its quick-adds → `invalid`.
  - `malformed URIs`: a missing `item` or an unknown path → `invalid`, no event.
  - `the app sees a widget write`:
    - the app container is booted on the same file;
    - `widgetCallback` logs through `runHeadless`;
    - after `services.onResume()`, the app's `nowViewProvider` no longer shows that card.
- [ ] **Step 2: Run** `flutter test test/services/widget_actions_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
  - Validate against a fresh queue: the item must exist, not be archived, be due today, not be critical and not be a prayer.
  - Write only through `LogActions.log`.
- [ ] **Step 4: Run** the full verification. Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): widget actions`.

---

### Task 5: Android widgets

There are three RemoteViews widgets. **Next** is next item and its time, with Done. **Today** is up to 5 rows, with ticks and a quick-add. **Prayer** is the next prayer with a countdown. RemoteViews is used rather than Glance for its `Chronometer` countdown; spec §7.2 allows either.

**Files:**
- Create:
  - `android/app/src/main/kotlin/com/mizanapp/app/widgets/Snapshot.kt`;
  - `NextItemWidget.kt`, `TodayWidget.kt` and `PrayerWidget.kt` (each a `HomeWidgetProvider`);
  - `res/layout/widget_next.xml`, `widget_today.xml`, `widget_prayer.xml`;
  - `res/xml/widget_next_info.xml` and the matching info files;
  - picker names and descriptions in `res/values/strings.xml` and `res/values-ar/strings.xml`.
- Modify:
  - `AndroidManifest.xml`: the three receivers;
  - `android/app/build.gradle.kts`: JVM test dependencies, i.e. JUnit and a real JSON parser such as `org.json:json` for tests.
- Test: `android/app/src/test/kotlin/com/mizanapp/app/widgets/SnapshotTest.kt`.

**Interfaces:**
- Consumes: the snapshot v1 under the key `snapshot` (Task 3), and the `HomeWidgetBackgroundIntent` / `HomeWidgetLaunchIntent` from `home_widget`.
- Produces:
  - `Snapshot.parse(json: String?): Snapshot?`, which is null for a missing, empty or bad JSON string or an unknown `v` (the publisher saves `''` when there is no location: neutral state);
  - `fun Snapshot.current(nowMs: Long): Entry?` (ruling R8): the first entry **in list order** with `from <= now < until`; else the entry with the smallest `from > now`; else null. The list order already puts a covering prayer first;
  - `fun Snapshot.expired(nowMs: Long): Boolean`.

**Behaviour:**
- **Colours** come from `palette.light` or `palette.dark`, following the system night mode.
- **Layout direction** comes from `rtl`.
- **Neutral state:** with no snapshot, an expired one, or nothing due, the widget shows `strings.nothingDue` or `strings.openApp`, and a tap opens the app.
- **Day-bound fields (ruling R17):** `today` rows show only while now < `todayUntil` (the next Fajr), and `hijri` only while now < `hijriUntil` (the next Maghrib); both are boundaries for the redraw alarm. A snapshot without them falls back to `validUntil`.
- **Taps:**
  - Done and quick-add send their URI through `HomeWidgetBackgroundIntent`.
  - Any other tap opens the app.
  - A prayer or a critical entry has no Done button.
- **Prayer widget:** `Chronometer` counts down to `prayer.at` only when the device's default digits match `arabicDigits` and now < `prayer.at` at render; otherwise it shows the prayer's start time as text formatted in Dart (ruling R10). The redraw at `prayer.at` is exact and non-waking when exact alarms are already granted, else inexact. When `prayer` is null it shows `hijri` only.
- **Refresh:**
  - `updatePeriodMillis` is 30 min.
  - After each render, set one *inexact* `AlarmManager` alarm at the next `from` or `until` boundary to re-render. This needs no exact-alarm permission.

- [ ] **Step 1: Write the failing Kotlin tests** in `SnapshotTest.kt`:
  - `parses v1`.
  - `unknown version is null`.
  - `prayer wins the overlap`: a list `[Dhuhr 12:00–15:00, habit 11:30–12:30]` gives the habit at 11:45 and Dhuhr at 12:10.
  - `covering beats upcoming`: after Dhuhr is gone, at 13:05 a walk covering 13:05 is current, not Asr starting later.
  - `empty string is null`: `parse("")` is null.
  - `expired snapshot shows the neutral state` (`expired` after `validUntil`).
  - `critical entry has no action`.
  - `excused snapshot has no prayer`, so the prayer widget model gives the Hijri text only.
- [ ] **Step 2: Run** `cd android && ./gradlew :app:testDebugUnitTest`. Expected: FAIL.
- [ ] **Step 3: Implement** the parser, the three providers, the layouts and the boundary alarm.
- [ ] **Step 4: Run** the Kotlin tests and the full verification. Expected: PASS.
- [ ] **Step 5: Check on the emulator.**
  - Pin each widget (through the launcher, or through `AppWidgetManager.requestPinAppWidget` and confirming the system prompt with `adb`).
  - Screenshot each in en/ar × light/dark into `Docs/app/screens/widget-android-<name>-<lang>-<theme>.png`, and look at every one.
  - Tap Done on a habit, and confirm the day view shows it done.
  - Tap +250 ml on water, and confirm the amount.
  - Start Excused, and confirm no prayer name shows on any widget.
- [ ] **Step 6: Commit** `feat(android): home widgets`.

---

### Task 6: The adhan sound, behind a licence check (the "sounds" setting)

The old app's six adhan MP3s (tag `swift-final`, `MizanApp/Resources/Audio/`) have **no recorded source or licence**, so none ships until the owner clears it.

The task:
- builds a licence register and the mechanism;
- adds the "Adhan sound" setting;
- ships with the system default sound only.

Clearing a sound later is a data change: a register row plus the converted files.

**Files:**
- Create:
  - `Docs/release/adhan-audio.md`: the register, one table with columns `id | file | source URL | licence | cleared (yes/no) | cleared by | date`. The six old files are listed as **not cleared, source unknown**. It also holds the conversion commands: iOS `ffmpeg -i in.mp3 -t 30 -ac 1 -ar 22050 out.caf` (iOS notification sounds must be 30 s or less); Android, the same cut as `.ogg` into `res/raw/`.
  - `lib/services/adhan_sounds.dart`.
- Modify:
  - `NotificationPrefs` in the engine (`packages/engine/lib/src/notify/notification_plan.dart`): `adhanSound`, a `String`, default `'default'`, still reading old JSON;
  - `lib/services/flutter_notification_platform.dart`: a channel per sound;
  - `lib/ui/settings/notification_settings.dart`: the row;
  - the ARB files.
- Test: `packages/engine/test/notify/notification_prefs_test.dart`, `test/services/adhan_sounds_test.dart`, `test/ui/settings/settings_test.dart`.

**Interfaces:**
- Produces:
  - `final class AdhanSound { final String id; final String androidRaw; final String iosFile; }`.
  - `const List<AdhanSound> kAdhanSounds = [];`: cleared sounds only.
  - `adhanSoundsProvider`, which returns `kAdhanSounds` and can be overridden in tests.
  - Android channel ids: `adhan` for the default, and `adhan.<id>` for a chosen sound, because Android fixes a channel's sound at creation.

- [ ] **Step 1: Write the failing tests:**
  - `prefs keep the sound`: `adhanSound` round-trips through JSON, and old JSON without it reads `'default'`.
  - `every wired sound is cleared`: parse `Docs/release/adhan-audio.md`. Every id in `kAdhanSounds` has a row with `cleared = yes`, a source URL and a licence.
  - `channel per sound`:
    - `'default'` → channel `adhan` with the system sound;
    - `'makkah'` → channel `adhan.makkah` with `RawResourceAndroidNotificationSound('makkah')`;
    - on iOS, `sound: 'makkah.caf'`.
  - `the row needs a cleared sound`: with `kAdhanSounds` empty, the notification settings show no "Adhan sound" row. With a fake cleared list and an adhan prayer on, the row shows Default plus the list, and choosing one saves `adhanSound`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** the full verification. Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): adhan sound setting behind a licence register`.

---

### Task 7: Android reliability (battery guidance and device drills)

**Files:**
- Create: `lib/services/platform_service.dart`, `lib/ui/settings/reliability_screen.dart`, `Docs/app/RELIABILITY.md`.
- Modify:
  - `android/app/src/main/kotlin/com/mizanapp/app/MainActivity.kt`: the channel;
  - `lib/ui/settings/notification_settings.dart`: a "Reminders not arriving?" row, on Android only;
  - the ARB files;
  - `android/app/proguard-rules.pro`, if the release drill needs it.
- Test: `test/ui/settings/reliability_test.dart`.

**Interfaces:**
- Produces:
  - `MethodChannel('mizan/platform')` with:
    - `manufacturer` → `Build.MANUFACTURER`, lower-cased;
    - `openBatterySettings`, which opens `ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS`, falling back to `ACTION_APPLICATION_DETAILS_SETTINGS`. It returns false if both fail.
  - `class PlatformService { Future<String> manufacturer(); Future<bool> openBatterySettings(); }` with `platformServiceProvider`.
  - `ReliabilityScreen`.
- **Copy groups:**
  - `samsung`;
  - `xiaomi` (also redmi and poco);
  - `huawei` (also honor);
  - `oneplus` (also oppo and realme);
  - `vivo`;
  - `generic`.
  Each group gets short plain steps in en and ar, with no blame and no alarm.

- [ ] **Step 1: Write the failing tests:**
  - `row is Android only`: under `TargetPlatform.iOS` there is no row; under Android there is.
  - `steps follow the maker`: a fake manufacturer `'Redmi'` shows the xiaomi steps; `'Pixel'` shows generic.
  - `button opens battery settings`: tapping the button calls the fake `openBatterySettings` once. When it returns false, one quiet line says the user can find the setting under the app's info.
- [ ] **Step 2: Run.** Expected: FAIL. **Step 3:** Implement. **Step 4:** Run the full verification. Expected: PASS.
- [ ] **Step 5: Run the device drills on the emulator** and record each one's commands and result in `Docs/app/RELIABILITY.md`:
  1. **Reboot:**
     - Add a critical dose for 3 minutes ahead, then `adb reboot`.
     - The notification still posts on time.
     - Its lock-screen text has no item name: check with `adb shell dumpsys notification --noredact`.
  2. **Time zone:**
     - Change the emulator's zone (`adb shell service call alarm 3 s16 Asia/Dubai`, or the Settings app).
     - With a chosen city, the prayer instants don't change.
     - With device location, after `adb emu geo fix` and reopening the app, the times follow the new place, and the widgets and notifications are replanned.
  3. **Exact alarms denied:**
     - `adb shell appops set com.mizanapp.app SCHEDULE_EXACT_ALARM deny`.
     - The in-app notice shows (R31), and the inexact fallback still delivers the dose.
  4. **Release build (Review Focus 5):**
     - `flutter build apk --release`, signed with debug signing when no key exists, then install it.
     - Repeat drill 1, plus one widget Done.
     - If R8 breaks scheduled notifications or the boot receiver, add the needed keep rules to `proguard-rules.pro` and repeat.
  5. **No network:** `aapt2 dump permissions build/app/outputs/flutter-apk/app-release.apk` lists no `android.permission.INTERNET` (red line 11).
- [ ] **Step 6: Commit** `feat(android): reliability guidance and device drills`.

---

### Task 8: Data-safety drills

**Files:**
- Modify:
  - `test/services/backup_service_test.dart`;
  - `test/data/database_test.dart`, or a new `test/app/boot_recovery_test.dart`;
  - `lib/services/backup_service.dart` and `lib/data/db/database.dart`, only if a drill fails;
  - `AndroidManifest.xml`: `android:fullBackupContent="@xml/backup_rules"` and `android:dataExtractionRules="@xml/data_extraction_rules"`.
- Create: `android/app/src/main/res/xml/backup_rules.xml`, `data_extraction_rules.xml`, `Docs/app/DATA_SAFETY.md`.

**Backup rules:**
- Include the database in `files/`: `mizan.sqlite` and its `-wal`/`-shm`.
- Exclude `mizan.sqlite.import-tmp`, the pre-import copy, `*.bak-v*` and `cache/`.

- [ ] **Step 1: Write the failing crash-point tests.** Use the `BackupService` rename seam, then run `prepareDatabaseFile` (the next boot):
  - `crash before the swap`: a half-written import temp file exists → boot opens the old data and removes the temp file.
  - `crash between the renames`: the live file has been renamed to the pre-import copy, and the temp file was not moved → boot restores the pre-import copy, and the old data opens.
  - `crash after the swap`: the new file is live and the pre-import copy is left → the new data opens. The pre-import copy is removed only after the new file opens cleanly.
- [ ] **Step 2: Write the failing migration test:**
  - `failed migration keeps the data`: a test-only schema bump whose migration throws.
  - The `.bak-v1` copy exists, the live file is byte-identical to before, and boot shows `RecoveryScreen` with the share export.
  - Add a test seam such as `MizanDatabase.forTesting(schemaVersion:, migration:)` only if none exists.
- [ ] **Step 3: Run.** Expected: FAIL wherever behaviour is missing. **Step 4:** Fix only what fails.
- [ ] **Step 5: Run the backup drill on the emulator:**
  - `adb shell bmgr enable true`, then `adb shell bmgr backupnow com.mizanapp.app`;
  - uninstall, reinstall, then `adb shell bmgr restore com.mizanapp.app`;
  - the data is present.
  Record it in `Docs/app/DATA_SAFETY.md`, with the database size from Task 10's two-year dataset against Android's 25 MB Auto Backup limit.
- [ ] **Step 6: Run** the full verification, then **commit** `test(data): crash-point and backup drills`.

---

### Task 9: The accessibility pass

The tests guard any later redesign by Claude Design. Fixes go in `lib/design/` wherever possible.

**Files:**
- Create: `test/a11y/guidelines_test.dart`, `Docs/app/ACCESSIBILITY.md`.
- Modify: `lib/design/**` and screens only where a label or size is missing.

- [ ] **Step 1: Write the failing guideline tests.** For every screen in en and ar, light and dark, assert:
  - `androidTapTargetGuideline`;
  - `iOSTapTargetGuideline`;
  - `labeledTapTargetGuideline`;
  - `textContrastGuideline`.

  The screens:
  - Now (a dose card, a prayer card, the end card), Today's list open;
  - the day view and the editor's timing step;
  - the commitments list, the task list;
  - the habit library and a habit screen;
  - the state screen;
  - each onboarding page;
  - settings, notification settings, reliability and data;
  - muhasabah and stats.

  Reuse the screens' existing test helpers.
- [ ] **Step 2: Write the 2× text test:** `every screen at 2× Arabic, 360×640`. Each screen above renders with no overflow exception, and its primary action can be found and tapped.
- [ ] **Step 3: Write the reduce-motion test:** `reduce motion has no frames`. With `disableAnimations: true`, pushing a screen and logging a Now card each settle within one `pump()`.
- [ ] **Step 4: Run** `flutter test test/a11y`. Expected: FAIL for each real gap. **Step 5:** Fix in `lib/design/` first.
- [ ] **Step 6: Manual TalkBack pass on the emulator** (en and ar): Now, the day view, the editor and settings. Write the findings in `Docs/app/ACCESSIBILITY.md`, and fix the small ones.
- [ ] **Step 7: Run** the full verification, then **commit** `test(a11y): guideline suite and fixes`.

---

### Task 10: The performance pass

**Files:**
- Create:
  - `packages/engine/test/perf/perf_fixture.dart`;
  - `packages/engine/test/perf/now_queue_perf_test.dart` and `packages/engine/dart_test.yaml`, with the tag `perf`, skipped by default;
  - `Docs/app/PERFORMANCE.md`.
- Modify:
  - `lib/ui/review/stats_screen.dart` and `lib/ui/habits/habit_screen.dart`: recompute when data or the Mizan day changes, not on every minute tick (the plan 04 deferred minor);
  - `lib/app/day_context_loader.dart`, if the numbers call for it.

**The dataset:**
- 60 items: 10 habits, 5 intakes (2 critical, with 3 doses each), 20 tasks, 3 axioms, plus the paths in use;
- 2 years of events, about 40,000.

**Budgets** (median of 20 runs, measured with `dart test`):

| Operation | Budget |
|---|---|
| `buildNowQueue` | < 20 ms |
| `DayContextLoader.load` | < 30 ms |
| `consistencyFor` over all habits | < 100 ms |

- [ ] **Step 1: Write the perf tests** against those budgets. Then write a failing app test, `stats recompute only on change`: with a `FakeClock` ticking 5 minutes and no data change, the stats screen's consistency computation runs once.
- [ ] **Step 2: Run** `cd packages/engine && dart test -t perf --run-skipped` and `flutter test test/ui/review`. Expected: the perf tests report their numbers, and the stats test FAILS.
- [ ] **Step 3: Implement** the memoization: key it by the items/events version and the Mizan day. Fix the engine hot spots only if a budget fails.
- [ ] **Step 4: Measure cold start.**
  - `flutter build apk --profile`, then install.
  - Take 5 cold starts with `adb shell am force-stop com.mizanapp.app` and `adb shell am start -W -n com.mizanapp.app/.MainActivity`, and record the median `TotalTime`.
  - Flag it if it's over 2000 ms. This is reported, not a gate.
- [ ] **Step 5: Write `Docs/app/PERFORMANCE.md`** with every number, the database size for the dataset, and the commands.
- [ ] **Step 6: Run** the full verification, then **commit** `perf: engine benchmarks, stats memoization, cold start`.

---

### Task 11: Plan 04 carry-over fixes

These come from the deferred list in `2026-12-14-mizan-04-rulings.md`. Each gets a failing test first.

**Files:** the screens and engine files named in each line, and their tests.

- [ ] **Location screen** (`lib/ui/settings/location_screen.dart`):
  - A failed save keeps the screen open with one plain line.
  - The saved place shows at the top.
  - When the new place's suggested calculation method differs from the saved one, one quiet line offers it with one tap. It never switches by itself.
- [ ] **Onboarding Back** keeps the chosen place selected in the picker.
- [ ] **Recurring untimed task with a deadline:** a Done closes only that occurrence (engine `due` join, test-first in `packages/engine`).
- [ ] **Intake consistency wording:**
  - It reads in the intake's natural unit: "3 of the last 4 weeks" for a weekly intake.
  - The due-day rule moves into the engine as `intakeConsistency(Item, EffectiveEvents, DayClock, CivilDate today)`.
- [ ] **Wellbeing list:** the last 12 answers, with a date that shows the year when it isn't the current year.
- [ ] **Muhasabah:** replace the stand-in `NowCard` with a title helper that takes an `ItemRef`.
- [ ] **Recovery screen:** it follows the saved app language when the settings can still be read, and otherwise the device language.
- [ ] **Smoke test** (`integration_test/app_smoke_test.dart`): if it starts within 2 minutes of midnight, it waits until after midnight before adding the dose.
- [ ] **Retire the prototype** (owner may strike this line in review):
  - Remove `prototype/` from the workspace and the repo. Git keeps it under the tag `prototype-final`: create the tag before deleting.
  - Remove the prototype step from this plan's verification and from `Docs/superpowers/HANDOFF.md`.
- [ ] **Run** the full verification, then **commit** `fix: plan 04 carry-over`. If the prototype is retired, that is a separate `chore: retire the prototype (tag prototype-final)`.

---

### Task 12: Release prep

**Files:**
- Create:
  - `Docs/release/CHECKLIST.md`;
  - `tool/hadith_refs.dart` and its output `Docs/release/hadith-check.md`;
  - `ios/Runner/PrivacyInfo.xcprivacy`;
  - `android/key.properties.example`.
- Modify:
  - `AndroidManifest.xml`: `android:label="@string/app_name"`, with `app_name` set to "Mizan" in `values/` and «ميزان» in `values-ar/`;
  - `ios/Runner/Info.plist`: `CFBundleName` → `Mizan`;
  - `ios/Runner/ar.lproj/InfoPlist.strings`: `"CFBundleDisplayName" = "ميزان";`;
  - `android/app/build.gradle.kts`: a release `signingConfig` read from `android/key.properties` when it exists, otherwise debug signing with a build warning;
  - `.gitignore`: `android/key.properties` and `*.jks`;
  - the roadmap status.
- Test: `test/tool/hadith_refs_test.dart`.

**`PrivacyInfo.xcprivacy`:**
- `NSPrivacyTracking` is false; there are no tracking domains and no collected data types.
- `NSPrivacyAccessedAPITypes` covers UserDefaults (the app group, for widgets: reason `1C8F.1`), plus any other required-reason API the app's own code uses.
- Task 14 adds the file to the Runner target.

**`hadith_refs.dart`:**
- It scans `assets/content/**/*.json` and the ARB files for hadith references (collection + number) and hadith text.
- It writes one table: `file | key | reference | Arabic text | English text | verified source URL | verified by`. The last two columns are empty, for the reviewer.
- **Allowed verification sources:** binbaz.org.sa, binothaimeen.net, alifta.gov.sa, or the printed collection.

**`CHECKLIST.md` sections:**
1. **Store paperwork:**
   - App Store privacy label "Data Not Collected", and the Play Data safety form: no data collected or shared.
   - **Play exact alarms:** the app uses `SCHEDULE_EXACT_ALARM` with the user grant and an inexact fallback, **not** `USE_EXACT_ALARM`. Play limits that one to alarm-clock and calendar apps. Re-check the policy before submitting.
   - The Time Sensitive entitlement in the provisioning profile.
   - `PrivacyInfo.xcprivacy`.
   - The age rating, and the store listing in en and ar.
   - The icon and splash (Claude Design).
2. **Reviews:**
   - Scholar review of every `"x-review": "scholar"` content item and of the keys `stateHadith`, `stateHope`, `stateQuranNote`, `stateFourDays`, `stateExcusedNote`, `stateFastOptional` and the muhasabah copy.
   - The open questions in `Docs/fiqh/2026-12-14-decisions.md`.
   - Native-Arabic review of every `"x-review": "native-arabic"` key.
   - Every row of `hadith-check.md` verified.
   - The adhan register: a sound ships only once it is cleared.
3. **Builds:**
   - The Android release AAB, signed with the owner's keystore (never committed).
   - The iOS archive.
   - Version numbers.
4. **Device sign-off:** `Docs/app/REVIEW.md`, `RELIABILITY.md`, `DATA_SAFETY.md`, `ACCESSIBILITY.md` and `PERFORMANCE.md`, all current.
5. **Red-line read-through:** each screen and widget against spec §9.

- [ ] **Step 1: Write the failing tool test:** `hadith_refs lists every referenced item`. Every content item with a `references` field has one row, and the output is deterministic (sorted).
- [ ] **Step 2: Run.** Expected: FAIL. **Step 3:** Implement the tool and generate `hadith-check.md`. Write the checklist, the privacy manifest, the app names and the signing config.
- [ ] **Step 4: Run** `flutter build appbundle --release` with no `key.properties`. Expected: it succeeds with the debug-signing warning.
- [ ] **Step 5: Run** the full verification, update the roadmap (plan 06 Part A done; Part B waits for the Mac), then **commit** `chore(release): checklist, app names, signing, privacy manifest, hadith sheet`.

---

# Part B: on the owner's Mac (Xcode)

Run Part B in a Claude Code session on the Mac, after Part A is pushed. Pull `reboot` first.

### Task 13: iOS widgets

**Files:**
- Create `ios/MizanWidgets/`:
  - `MizanWidgets.swift` (the `WidgetBundle`);
  - `Snapshot.swift`;
  - `NextItemWidget.swift`, `TodayWidget.swift`, `PrayerWidget.swift`;
  - `WidgetIntents.swift`;
  - `Info.plist`, `MizanWidgets.entitlements`;
  - `en.lproj/Localizable.strings` and `ar.lproj/Localizable.strings` (picker names only).
- Add `ios/MizanWidgetsTests/SnapshotTests.swift`.
- Modify `ios/Runner/Runner.entitlements`: add the app group `group.com.mizanapp.app`.

**The extension:**
- Created in Xcode with File › New › Target › Widget Extension. Its deployment target is **iOS 17.0**, for interactive widgets; iOS 16 users get no widget.
- Families are `systemSmall` and `systemMedium` only. No `accessory*` families, so no Lock Screen widget (red line 4).
- The timeline uses snapshot entries: one timeline entry per `from`/`until` boundary, plus `todayUntil` and `hijriUntil` (ruling R17: no Today rows after Fajr, no Hijri date after Maghrib, until the next publish), with a policy of `.after(validUntil)`.

**Behaviour:**
- It matches Task 5.
- Done and quick-add are `AppIntent`s added to **both** the Runner and the extension targets. They call `home_widget`'s background worker with the URI, which reaches `widgetCallback`.
- The countdown is `Text(timerInterval:)`, with the environment locale's numbering set from `arabicDigits` (ruling R10); it never counts past `prayer.at` (a timeline entry at `prayer.at` drops it).
- Layout direction comes from `rtl`; colours come from the palette under the current colour scheme.

- [ ] **Step 1: Write the failing XCTests:** the Swift mirror of Task 5's `SnapshotTest` (parses v1; unknown version is nil; prayer wins the overlap; expired; critical has no action; Excused has no prayer). Run them in Xcode. Expected: FAIL.
- [ ] **Step 2: Implement.** Run the tests. Expected: PASS.
- [ ] **Step 3: Check on the iPhone simulator.**
  - Add each widget.
  - Screenshot each in en/ar × light/dark into `Docs/app/screens/widget-ios-<name>-<lang>-<theme>.png`.
  - Tap Done, then open the app: the item is done.
  - Start Excused: no widget names a prayer.
- [ ] **Step 4: Commit** `feat(ios): home widgets`.

### Task 14: The iOS platform pass

- [ ] **Background replan:**
  - Register `workmanager_apple` in `AppDelegate.swift`: register the periodic task `mizan.replan` (3 h) and the plugin registrant callback, as the package's iOS setup page says for the resolved version.
  - Then lift the Android-only guard on the periodic-task registration in `lib/main.dart` (ruling R18), so iOS registers `mizan.replan` too.
  - Simulate it in the Xcode debugger: `e -l objc -- (void)[[BGTaskScheduler sharedScheduler] _simulateLaunchForTaskWithIdentifier:@"mizan.replan"]`.
  - Confirm the pending notifications were rewritten.
- [ ] **Capabilities and files:**
  - Time Sensitive Notifications and App Groups are on, for both targets where needed.
  - Add `PrivacyInfo.xcprivacy` and `ar.lproj/InfoPlist.strings` to the Runner target, and confirm `CFBundleLocalizations` (the plan 04 carry).
  - Confirm whether file_picker needs `NSPhotoLibraryUsageDescription`, and add it in en and ar if so.
  - Add any cleared adhan `.caf` files to Runner (Task 6).
- [ ] **Backup:** confirm that `mizan.sqlite` in Application Support is not excluded from iCloud backup. Note it in `Docs/app/DATA_SAFETY.md`.
- [ ] **Builds and checks:**
  - `flutter build ios --no-codesign`.
  - `flutter test integration_test/app_smoke_test.dart -d <iPhone simulator>`.
  - A VoiceOver pass in en and ar on Now, the day view, the editor and settings, recorded in `Docs/app/ACCESSIBILITY.md`.
- [ ] **Commit** `chore(ios): background refresh, capabilities, privacy manifest, checks`.
- [ ] **Review:** a review of Part B, then `git push origin reboot --follow-tags`.

---

## After Part A

- The final whole-branch review of Tasks 1–12 runs on the most capable model, with one fix wave and a scoped re-review.
- Rulings go in `Docs/superpowers/plans/2026-12-15-mizan-06-rulings.md`.
- After the full verification, push.
- M1 is done when Part B passes and the owner runs their own day on the app (spec §8).
