# Plan 04: the executor's rulings and what carries forward

Plan 04 (Design system and screens) was run with subagent-driven development. Each of its 16 tasks was reviewed, with fix rounds where needed. Then came the final review of the whole branch, split in two because of its size (the core, and the screens). It was followed by one fix wave and a short check of those fixes.

- Commits: 35b6ea8..HEAD on `reboot`.
- Test counts at close: engine 469; app 590, plus 1 skipped; prototype 123, plus 1 skipped; goldens 40, run on request.
- Analyze is clean.
- The Android smoke test passes on the emulator.

**Owner direction during the run:**
- R19: every screen after Task 5 is functional and on-system.
- R20: Claude Design may overhaul the design completely.
- Screens use only the pieces in `lib/design/`.
- `Docs/app/screens/` holds the screen inventory for that handoff.

## Confirmed by the owner (2026-12-15)

- **R23: "Make this a habit" is not offered on a critical intake.** Spec §6.7 says "any intake". Red line 4 (no game elements on critical intake) was put first.
- **R32: monthly and Ramadan recaps show only the days kept, without "of N".** A month's shortened total would give away hidden Excused days. A month with none kept gets no line.

## Rulings

| # | Ruling | Cost if wrong |
|---|---|---|
| R1 | Task 1 took plan 05's leftovers: gym floors [1,2,4], the finish test held to ≤120 days, and the make-up-by-tag amendment. | None |
| R2 | Links to screens not built yet started as placeholder routes. Each later task replaced its placeholder, and none are left. | A placeholder left showing |
| R3 | Plan 05's carries went into the dispatches of Tasks 7, 10, 13 and 15. | — |
| R4 | A Dawud-pattern fast (every other day) is exempt from the lone-Friday guard, because it does not single Friday out. | One guard branch |
| R5 | A habit with 2 or more timings counts for the day only when every due timing is done. Presets gained per-floor maps (`toItem(floor:)`), e.g. tasbih at floor N gets N anchors. Rawatib: floor 2 is Fajr, 6 adds before Dhuhr, 12 is all. | A preset schema addition |
| R6 | Under reduce motion, screen pushes are instant. Motion is zero, as CLAUDE.md says. | — |
| R7 | `uses-material-design: false`, so no Material icon font is bundled. | — |
| R8 | If the database never opens, recovery offers "Export the raw file". After the final review it goes to the share sheet. | — |
| R9 | Arabic numbers use the Arabic decimal mark «٫». | — |
| R10 | On the khatma card, "Keep your N pages" holds the chosen pace for the rest of Ramadan. | One payload key |
| R11 | The prayer swipe works only when the wall cannot scroll. Otherwise the slab is the action, so a prayer is never logged by accident. | No swipe on crowded screens |
| R12 | A dose answered Skipped or Not sure counts as answered on Today's list. | — |
| R13 | "Welcome back" appears only after a due day was really missed. A habit's rest day is not a gap. | — |
| R14 | Information cards (new moon, monthly recap, fresh start) get a plain tick. Worship cards get «الحمد لله». | — |
| R15 | A quick-add that reaches the target gets the completion moment. | — |
| R16 | The wellbeing question needs at least 14 days of history. "Not now" waits 28 days, and stats ignore it. | — |
| R17 | Days covered by a state period never count as missed. | — |
| R18 | The counted-day rule also covers non-critical timed intake with a target. | — |
| R19, R20 | Owner decisions: screens are functional and on-system, and the design may be overhauled. | — |
| R21, R22 | "I prayed it" on a past day marks that day's prayer only, and is offered only from the first day with events. | — |
| R23 | No "Make this a habit" on critical intake. **Confirmed by the owner.** | One link |
| R24 | A commitment's exception period is undone as one group, by its period id. | — |
| R25 | Still-open tasks can be marked Done directly. | — |
| R26 | The Eid taper keeps the enrolment floor, so progress never moves backwards. | — |
| R27 | Removing something from a state's scope takes effect from tomorrow. | — |
| R28, R29 | A travel stay is judged from arrival (`since`). Switching from on the road to staying is the arrival. | — |
| R30 | Onboarding asks for no permission. If a critical dose was added, the notification prompt comes once, as onboarding finishes. | — |
| R31 | On Android, exact alarms are asked for at first need, with a notice and "Allow exact alarms". System settings are never opened unasked. | — |
| R32 | Recaps show only the days kept, not "of N". **Confirmed by the owner.** | A wording change |
| Task 16 | Task 16 committed but did not push. The push followed the final review. | — |
| Final review | Split into two slice reviews because of the diff's size (5.5 MB). | A cross-slice issue missed |
| Final review | The fix wave included undo, screen-reader "done" and the Isha label fix. | A larger wave |
| Fix wave | While Excused, Now names no prayer and leaves out the "Then" line. | — |
| Residual round | One more small round after the single fix wave, because the check found prayer names still showing through prayer-anchored habits while Excused. A red line outranks the one-wave rule. Those habits now show the time. | One extra round |
| Accepted | The enrol and onboarding anchor pickers still name prayers while Excused. They are setup, not a view of the day. | — |
| Fix wave | Stop archives from today, or from the latest revision's day if that is later. Past days keep the item. | — |
| Fix wave | Changing the location keeps the calculation method. It can be changed in prayer settings. | Wrong method after a move abroad |
| Fix wave | A recurring untimed task comes back on its next due day. | — |
| Fix wave | The habit fact line shows only in the language it was written in. | — |
| Accepted | A new user's "of the last N" can read below 28 while history is short. | Hide the count until 28 units exist |

## Carry forward

**Owner, on the Mac (see `Docs/app/REVIEW.md`):**
- `flutter build ios --no-codesign`, and the smoke test on an iPhone simulator;
- the Xcode check of `ar.lproj/InfoPlist.strings` and `CFBundleLocalizations`;
- whether file_picker needs `NSPhotoLibraryUsageDescription`.

**Scholar review before release:**
- the keys `stateHadith`, `stateHope`, `stateQuranNote`, `stateFourDays`, `stateExcusedNote` and `stateFastOptional`;
- the Arabic muhasabah copy, including Umar's quote;
- the open fiqh questions in `Docs/fiqh/2026-12-14-decisions.md`.

**Native Arabic review:** all new Arabic copy.

**For Claude Design:**
- In Arabic, signed numbers show the sign on the right.
- In dark mode, a chosen option is marked mainly by its border.
- Day-view line actions show as plain links.
- The 2× back mark can scroll away, and ClayRoute has no iOS edge-swipe.

**Deferred minors (low impact):**
- **City CSV:** gaps in the Arabic city names.
- **Settings limits:** no system-settings link; week start only Sat, Sun or Mon; adjustments within ±30.
- **Stats:**
  - recomputed every minute;
  - weekly-intake wording;
  - the muhasabah's stand-in card;
  - no bound on the wellbeing list.
- **Recovery screen:** follows the device language.
- **Recurring untimed tasks:** one with a deadline still closes on its first Done.
- **Onboarding Back:** shows an empty place search, though the choice is kept.
- **Location screen:**
  - it closes even when the save failed;
  - it doesn't show the place saved now;
  - it could suggest the new place's calculation method.
- **Smoke test:** an edge case in the minute before midnight.
- **Prototype:** assumes the next prayer is always named.

**Plan 06** (widgets, platform polish, release prep) waits for the owner.
