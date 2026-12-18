# Plan 06 Part A: the executor's rulings and what carries forward

Plan 06 Part A (Tasks 1–12, Widgets, Platform Polish and Release Prep) was run on the Windows PC with subagent-driven development. Each task was reviewed, with a fix round where one was needed. After that, the whole branch was reviewed in two slices: the core and platform code, then the screens and docs. One fix wave followed, and a scoped check of that wave.

- **Commits:** `9d62453..HEAD` on `reboot`.
- **Tag:** `prototype-final` points at `b37aacf`. The prototype was retired right after it.
- **Test counts at close:** engine 478, plus 1 perf test skipped by default. App 762, plus 2 skipped (golden and perf). Kotlin `SnapshotTest` 13. The accessibility suite (91 tests) runs inside the app suite.
- **Analyze is clean.**
- **Device drills on the `mizan_pixel` emulator:**
  - widget Done and +250 ml;
  - reboot;
  - time zone;
  - exact alarms denied;
  - the R8 release build;
  - no INTERNET permission;
  - a backup and restore round trip;
  - TalkBack focus.

  The results are in `Docs/app/RELIABILITY.md`, `DATA_SAFETY.md`, `ACCESSIBILITY.md` and `PERFORMANCE.md`.

## For the owner to decide

1. **Cloud backup on Android 11 and earlier.** Ruling R14 allows a cloud backup on Android 12+ only when it is end-to-end encrypted. Android 11 and earlier use the older backup format, which has no such switch.
   - You can add `requireFlags="clientSideEncryption"`, but its effect on device-to-device transfer there is unverified.
   - Or you can accept that those phones back up without that guarantee.
   - The cost of R14 itself: a phone with no screen lock gets no cloud backup. Device transfer and the manual export still work.
   - This sits under red line 11. `Docs/release/CHECKLIST.md` lists it.
2. **Adhan recordings.** None of the six old files has a recorded source or licence, so none ships, and the app uses the phone's default sound (R6). To clear one, give its source and licence. The register is `Docs/release/adhan-audio.md`.
3. **The prototype is retired** (R5). If you want it back: `git checkout prototype-final -- prototype`.
4. **Cold start** is 2096 ms (median) on the emulator, a profile build. That is flagged for a check on a real phone; it is not a gate.

## Rulings (in the order made)

| # | Ruling | Why | If wrong |
|---|---|---|---|
| R1 | `handleBackgroundTask` and `widgetCallback` take optional test seams `{File? database, List<Override> overrides}`. Production calls them with none. | The plan's tests needed a bad database path and fakes, and the plan named no seam. | A rename. |
| R2 | Task 3 already writes the widget `action`/`add` URIs. Task 4 adds handling and validation. | Avoids a half-built snapshot between the two tasks. | Small Task 4 rework. |
| R3 | Task 8 left the two-year database size to Task 10. It is 8.45 MB, a 16.55 MB margin under 25 MB. | The plan put Task 10 after Task 8. | One doc line. |
| R4 | TalkBack focus and `uiautomator` trees were checked in English and Arabic. An audio walk on a real phone is owed. | An agent cannot listen. | You run a 10-minute pass. |
| R5 | The prototype is retired, with the tag made first. | You did not strike the line. | `git checkout prototype-final -- prototype`. |
| R6 | `kAdhanSounds = []`. | The recordings have no provenance. | Clear a sound in the register. |
| R7 | Onboarding stores the first day. Installs from before this change fall back once, to the earliest event or today, then store it. | The plan says "once found it is stored". | One extra rebuild on a legacy install's first launch. |
| R8 | The widget `next` list is sorted by start, but a prayer moves ahead of anything it overlaps. Native `current(now)` is the first entry in list order that covers `now`, else the next upcoming entry. An empty or unreadable snapshot means the neutral state. | A fixed list cannot be both start-sorted and prayer-first at every moment (red line 1). | A native rule tweak. |
| R9 | `taken` counts as done for "after <item> is done" anchors. | Intake doses log `taken`, so such anchors never started. | The engine helper `anchorDone`. |
| R10 | Snapshot `arabicDigits`. The prayer countdown shows only when the phone's digits match the app's choice and the prayer has not started; otherwise it shows the start time, formatted in Dart. The redraw at the adhan is exact only when exact alarms are already granted. | Spec §6.15 (countdown) and §7 (digits are a user setting). A count-up past the adhan sits too close to red line 5. | An extra field and an alarm branch. |
| R11 | The location refresh on resume never prompts: last-known position only, and it silently keeps the saved place. | On the emulator, Play services showed its Location Accuracy dialog unasked. Prompts belong on first need only. | A traveller's times follow the new place only after opening the location screen. |
| R12 / R12a | A headless run (background replan or widget tap) never recovers an import or creates a database. It skips when `.import-tmp` exists or the live file is missing. A `.pre-import` next to a live file is normal (P33). | Data safety (§7.9): a race with an app import. | A skipped background run. |
| R13 | Backup rules include `mizan.sqlite-journal`. | SQLite runs in rollback-journal mode; WAL is never used. | One include line. |
| R14 | `<cloud-backup disableIfNoEncryptionCapabilities="true">` on Android 12+. | Red line 11, read together with §7.9. | See "For the owner to decide", item 1. |
| R15 | The status line never names a prayer while Excused. The engine invariant is pinned, and the screen guards it too. | Red line 10. | None. |
| R16 | The first cold `consistencyFor` (about 200 ms, once per day-clock) is reported, not gated. | The budgets are medians of warm runs. | Precompute Hijri days when the clock is built. |
| R17 | Snapshot v1 gains `todayUntil` (next Fajr) and `hijriUntil` (next Maghrib). Native shows Today rows and the Hijri date only before them. | Nothing republishes at Fajr, so the Today widget showed yesterday's list. | Extra fields. |
| R18 | The periodic replan registers on Android only until Task 14 adds the iOS background-task handler. | An iOS device build would crash when the task fired. | iOS gets no background replan until Task 14, which it could not have without the handler anyway. |

## Parked at the close (next session, first)

- **N2: the muhasabah thanks a Friday make-up as "Jumu'ah".**
  - At `lib/ui/review/muhasabah_screen.dart:43-46,87`, the blessings list names Friday's Dhuhr "Jumu'ah" using the evening's state, whatever kind of log it was. A missed Jumu'ah prayed later as Dhuhr (a make-up), or a Dhuhr prayed on the road, is then thanked as Jumu'ah.
  - Fix: name Jumu'ah only for a Friday Dhuhr log of kind `done`, with `onTheRoad` taken at the log's time. Cite the Ibn Baz or Permanent Committee fatwa in the ruling.
  - Related, pre-existing: the Day screen never says Jumu'ah, while Now and the widget do.
- **N3: two doc wordings.**
  - `Docs/release/CHECKLIST.md:8` can be read as "cloud backup only on Android 12+".
  - `DATA_SAFETY.md` says both "Android 6 to 11" and "7 to 11".

## Carry forward to Part B (the Mac)

- **Task 13 (WidgetKit):**
  - Mirror the Kotlin `Snapshot` exactly, including R8 `current()`, R10 `arabicDigits`, and R17 `todayUntil` and `hijriUntil`, with the fallback to `validUntil` when they are missing.
  - Set the countdown's locale numbering from `arabicDigits`.
  - The contract text is in the plan's Task 3.
- **Task 14:**
  - Register the iOS background task in `AppDelegate`, then lift the Android-only guard in `lib/main.dart` (R18).
  - Add `PrivacyInfo.xcprivacy` (UserDefaults `1C8F.1`, file timestamp `C617.1`; drop `C617.1` if Xcode's privacy report disagrees) and `ar.lproj/InfoPlist.strings` to the Runner target.
  - Confirm `mizan.sqlite` is included in iCloud backup.
- **Owed device checks** (`Docs/release/CHECKLIST.md` §4):
  - the TalkBack audio walk and VoiceOver;
  - the battery steps on real Samsung, Xiaomi, Huawei, OnePlus and vivo phones;
  - re-running the device-location half of RELIABILITY drill 2 (after R11);
  - the cold start on a real phone.
- **Claude Design** (R19/R20):
  - widget buttons are 40 and 36 dp, under 48;
  - the sun band's prayer ticks are 19–22 dp;
  - the open Today list needs a scroll to reach "Show less" on a 375×812 screen.

## Deferred minors (low impact)

- **Widgets:**
  - A card's `from` is its start even when it first shows later (snooze end, commitment deferral).
  - The builder restates the engine's named or generic rule.
  - With no snapshot, the last palette and direction stay.
  - Colours are fixed at draw time on API 24–30.
  - `onDisabled` does not cancel the boundary alarm (it heals itself).
  - The zero-digit check reads the app's locale, not the launcher's.
- **Tests:**
  - No test pins the widget-tap chain or `invalidate(eventsProvider)`.
  - Republish after stale, refused or invalid taps is checked through a helper.
  - The debounce assert waits in real time.
  - The contrast group depends on test order.
  - The 2× text test lays out only what is built.
  - The legacy `firstDay` fallback has no dedicated test.
  - The two 50,000-event timing tests can flake under load. Tag them `perf` if they do.
- **Code:**
  - The widget tap handler copies part of the snapshot's occurrence logic.
  - The schema version has two sources.
  - `late final` in bootstrap.
  - `NotificationPrefs.toString` omits `adhanSound`.
  - Every `adhan.*` channel shares one name.
  - The habit screen computes units it does not use.
  - The perf fixture is optimistic: no Excused periods, no undo, one revision per item.
- **Copy:** a monthly intake reads "1 of the last 1 month".
- **Adhan:** the settings row shows a sound's raw id. Give it a display name before the first sound ships (`Docs/release/adhan-audio.md`, step 4).
- **Import:** an app import that runs while a headless write is mid-journal, followed by a crash, could replay that write's hot journal onto the imported file. The window is milliseconds. The ceiling and the upgrade path are named in `backup_service.dart`.
