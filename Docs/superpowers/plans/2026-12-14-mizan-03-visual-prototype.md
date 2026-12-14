# Mizan 03 — Visual Prototype Implementation Plan (owner gate)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. For every UI step also use the `frontend-design:frontend-design` skill.

**Goal:** A clickable prototype the owner runs on a phone or simulator to decide the look and feel — sky-following ambient color, the Now card loop, Today's list, the critical-intake card, the day view with prayer breaks cutting work — before real screens are built in plan 04.

**Architecture:** A separate Flutter app in `prototype/` (workspace member, never shipped) driven by the real engine with an in-memory fixture day and a **time scrubber**, so dragging through the day shows how the sky, the queue and the banner change. A **design-knobs panel** lets the owner tune font, density, corner radius, motion speed and sky intensity live; the chosen values are exported as JSON and become the design tokens of plan 04.

**Tech Stack:** Flutter 3.47.x, `mizan_engine` (workspace), `flutter_riverpod ^3.5.0`, `google_fonts` (latest; prototype only).

**Spec:** `Docs/superpowers/specs/2026-12-14-mizan-reboot-design.md` (§6.2, §6.3, §6.5, §6.6, §6.18). **Depends on:** plan 01 complete. Plan 02 not required.

## Global Constraints

- Lives entirely in `prototype/`; the shipping app must not import it.
- Uses the real engine (`buildNowQueue`, `axiomDayFor`, `computePrayerDay`) on an in-memory fixture — no database.
- Both languages and both directions: Arabic RTL and English LTR, switchable live.
- Light and dark, plus the sky ambient (spec §6.18 proposed signature).
- Respect reduce-motion: when the OS setting is on, swaps replace animations.
- No hardcoded colors outside one `prototype/lib/tokens.dart` file — the knobs panel edits those tokens.
- Red lines from spec §9 apply to the copy shown (no XP, no guilt copy, "Alhamdulillah" quiet moment for worship, no game elements on critical intake).
- Commit after every task; message ends with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. **Arabic text overflow** — long Arabic item names (30+ characters) and Arabic digits must not clip on a 375-pt-wide phone (Task 3 pins with a long-name fixture item).
2. **Scrubbing past midnight** — moving the scrubber from 23:50 to 00:30 must keep the same Mizan day (Isha still open), not jump to tomorrow (Task 2 pins this).
3. **Large text** — at the OS's largest accessibility text size, the Now card's primary action stays reachable without scrolling (Task 3 pins with a widget test at `textScaler: TextScaler.linear(2.0)`).
4. **Swipe vs. tap confusion** — a critical-intake card must not respond to the swipe gesture at all (Task 3 pins this).
5. **Dark mode at Dhuhr** — the sky ambient must keep text contrast ≥ 4.5:1 in both themes at every prayer period (Task 2 pins with a contrast check over the palette).

---

## File Structure

```
prototype/
  pubspec.yaml                 # name: mizan_prototype, resolution: workspace
  lib/main.dart                # app, locale + theme switches
  lib/tokens.dart              # every color/size/duration; editable via knobs
  lib/fixture.dart             # owner-like day built from engine types
  lib/sky.dart                 # prayer-period palette + interpolation
  lib/now_screen.dart          # card loop, banner, Today's list, end card
  lib/cards/*.dart             # prayer, habit, intake, critical, task, season, welcome
  lib/day_view.dart            # timeline with axiom blocks cut by prayer breaks
  lib/knobs_panel.dart         # live tuning + export JSON
  lib/scrubber.dart            # time scrubber bound to a FakeClock
  test/*.dart
Docs/prototype/REVIEW.md       # what to look at + questions for the owner
Docs/prototype/screens/*.png   # captured states
```
Add `prototype` to the root `pubspec.yaml` `workspace:` list.

---

### Task 1: Prototype scaffold, fixture and scrubber

**Files:**
- Create: `prototype/` via `flutter create --org com.mizanapp --project-name mizan_prototype --platforms ios,android prototype`, then `lib/{main,tokens,fixture,scrubber}.dart`
- Test: `prototype/test/fixture_test.dart`

**Interfaces:**
- Consumes: engine `DayContext`, `buildNowQueue`, `DayClock`, `Item`, `ItemHistory`, `LogEvent`.
- Produces:
  - `DayContext fixtureContext(tz.TZDateTime now, List<LogEvent> events)` — Riyadh, Umm al-Qura, Mizan day 2026-12-14, items: Work (axiom, Mon–Thu 07:00–16:00), Metformin 500 mg (critical intake, fixed 08:00 and 20:00), Vitamin D (intake, window 08:00–11:00), Creatine (intake, anytime tick), Water (intake, measure 3 L, quick-adds 250/500 ml), Protein shake (intake, after Gym done), Gym (habit life, after work), Quran wird (habit worship, after Asr, path `quran_wird`), Qiyam (habit worship, after Isha, tag `night`), Doctor (task, fixed 16:30, 45 min, lead 1 h), Renew passport (task, untimed, picked), and one long-Arabic-name intake `مكمل فيتامينات متعدد للصباح مع الإفطار` (Review Focus 1).
  - `class ScrubberState { tz.TZDateTime now; List<LogEvent> events; }` with actions `log(...)`, `setTime(...)`, `reset()`; a bottom-sheet scrubber spanning the Mizan day (Fajr → next Fajr).

- [ ] **Step 1: Write failing tests** — fixture items all pass `Item.validate()`; `buildNowQueue` at 12:00 returns the Dhuhr card; scrubbing to 00:30 on 2026-12-15 keeps `mizanDay == 2026-12-14` and shows Isha (Review Focus 2).
- [ ] **Step 2: Run** `cd prototype && flutter test` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(prototype): fixture day and time scrubber on the real engine`

---

### Task 2: Sky ambient and theme tokens

**Files:**
- Create: `prototype/lib/sky.dart`; fill `prototype/lib/tokens.dart`
- Test: `prototype/test/sky_test.dart`

**Interfaces:**
- Produces:
  - `enum SkyPeriod { preDawn, sunrise, day, afternoon, dusk, night }` — preDawn `[fajr, sunrise)`, sunrise `[sunrise, sunrise+45m)`, day `[sunrise+45m, asr)`, afternoon `[asr, maghrib−30m)`, dusk `[maghrib−30m, isha)`, night `[isha, nextFajr)`.
  - `SkyColors skyAt(tz.TZDateTime t, PrayerDay day, {required Brightness brightness, required double intensity})` — two gradient stops + a text-safe surface color, interpolated over the last 20 minutes before each boundary.
  - `class MizanTokens` (all colors, radii, spacing scale, type scale, motion durations) with `toJson()`/`fromJson()` — the knobs panel edits an instance.
- Direction for the palette (designer's call within this): pre-dawn deep indigo, sunrise soft rose-gold, day clear pale sky, afternoon warm amber, dusk violet-orange, night near-black navy; dark theme deepens every stop.

- [ ] **Step 1: Write failing tests** — period boundaries for Riyadh 2026-12-14; interpolation is continuous across a boundary (adjacent minutes differ by < 10% per channel); text on the surface color has contrast ≥ 4.5:1 for every period × brightness × intensity ∈ {0, 0.5, 1} (Review Focus 5).
- [ ] **Step 2: Run** `flutter test test/sky_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(prototype): prayer-period sky ambient and tokens`

---

### Task 3: Now screen — card loop, banner, Today's list, end and welcome cards

**Files:**
- Create: `prototype/lib/now_screen.dart`, `prototype/lib/cards/{prayer_card,habit_card,intake_card,critical_card,task_card,season_card,welcome_card,end_card,todays_list_card}.dart`
- Test: `prototype/test/now_screen_test.dart`

**Interfaces:**
- Consumes: `NowQueue`, `ScrubberState.log`, `MizanTokens`, `skyAt`.
- Behavior (spec §6.2, §6.6, §6.10):
  - One full-screen card at a time over the sky ambient; swipe up = done (prayer, habit, season, non-critical timed intake, timed task); **Skip today**, **Snooze** and **See whole day** always visible beside the swipe; skip uses a different gesture from done (a button).
  - Critical card: explicit Taken / Skipped / Not sure buttons, last logged time, no swipe handler at all (Review Focus 4).
  - Reward moment ≤ 1 s, one consistent haptic (`HapticFeedback.mediumImpact`) per completion; worship habits show "الحمد لله / Alhamdulillah" plus the engine's `rewardFactFor` text; life habits show the fact only; other kinds show a plain check.
  - Axiom banner at the top ("At work until 16:00" / "Work · paused for Dhuhr").
  - Today's list card last: sections Intake / Habits / Tasks, inline ticks, water progress with quick-add chips, collapsed summary "2 of 6 left".
  - End card: "Done until Maghrib · 17:06" plus open Today's list count; nothing behind it.
  - Welcome card when `welcomeBack`: "New day. Bismillah." — no backlog, no miss count.

- [ ] **Step 1: Write failing widget tests** — at 08:05 the critical card ignores a fling up (event log unchanged) and responds to Taken; a fling up on the Dhuhr card at 12:00 appends `done` and shows the next card; the end card appears after the last card; Today's list quick-add 250 ml raises water to 0.25/3 L; at `TextScaler.linear(2.0)` the primary action of each card type is hit-testable without scrolling (Review Focus 3); the long Arabic name renders without overflow errors in RTL at 375×812 (Review Focus 1).
- [ ] **Step 2: Run** `flutter test test/now_screen_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement** (use `frontend-design:frontend-design`; motion: card lift-and-fly on done, gentle settle on the next card; reduce-motion → cross-fade).
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(prototype): now card loop with today's list and critical card`

---

### Task 4: Day view

**Files:**
- Create: `prototype/lib/day_view.dart`
- Test: `prototype/test/day_view_test.dart`

**Interfaces:**
- Consumes: `axiomDayFor`, `expandOccurrences`, `PrayerDay`.
- Behavior (spec §6.3): vertical Fajr → Fajr timeline; prayers are the spine; Work is drawn as blocks that **part** for each prayer break (animated when the scrubber crosses a break); timed items at their times; windows as spans; anytime items in a Today's list tray; the current time as a moving line; tapping an item shows its timing in words ("After Asr · until Maghrib").

- [ ] **Step 1: Write failing widget tests** — Work renders as three segments with Dhuhr and Asr breaks between them; the current-time line sits between the right rows at 15:30; the tray lists creatine, water and the picked task.
- [ ] **Step 2: Run** `flutter test test/day_view_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement** (use `frontend-design:frontend-design`).
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(prototype): day view with prayer breaks cutting work`

---

### Task 5: Design knobs panel, locale and theme switches

**Files:**
- Create: `prototype/lib/knobs_panel.dart`; modify `prototype/lib/main.dart`
- Test: `prototype/test/knobs_test.dart`

**Interfaces:**
- Produces: a panel (long-press the top banner, or a debug FAB) with:
  - Arabic font: IBM Plex Sans Arabic / Readex Pro / Noto Naskh Arabic; Latin font follows (IBM Plex Sans / Readex Pro / Noto Serif).
  - Density (compact / regular / airy), corner radius (8–32), motion speed (0.5×–1.5×), sky intensity (0–1), card style (solid / glass / outline).
  - Locale AR/EN, digits Arabic/Western, theme light/dark/system.
  - **Export** button: writes the current `MizanTokens.toJson()` plus the knob selections to the share sheet and to `Docs/prototype/chosen-tokens.json` when run from desktop.

- [ ] **Step 1: Write failing tests** — tokens JSON round trip; switching locale flips `Directionality` to RTL; changing radius updates the card's `BorderRadius`.
- [ ] **Step 2: Run** `flutter test test/knobs_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(prototype): live design knobs with token export`

---

### Task 6: Capture and hand to the owner — STOP

**Files:**
- Create: `Docs/prototype/REVIEW.md`, `Docs/prototype/screens/*.png`

- [ ] **Step 1: Run on simulators** — `cd prototype && flutter run -d "iPhone 17"` (or the newest available iPhone simulator) and on an Android emulator. Expected: launches; scrubber, cards, day view and knobs all work.
- [ ] **Step 2: Capture** with `xcrun simctl io booted screenshot Docs/prototype/screens/<name>.png` (and `adb exec-out screencap -p > ...` for Android) these states, in Arabic and English: `0805-critical`, `1200-dhuhr-break`, `1605-after-work`, `2300-night-qiyam`, `end-card`, `welcome-back`, `day-view-1530`, each in light and dark.
- [ ] **Step 3: Write `Docs/prototype/REVIEW.md`** — how to run the prototype (`cd prototype && flutter run`), what to try (drag the scrubber through a whole day; log a few items; open the knobs), and these questions for the owner:
  1. Does the sky-following ambient feel right, too strong, or should it be subtler?
  2. Which Arabic font, density, radius, card style and motion speed? (Export your knobs.)
  3. Does the one-card loop feel like "what do I do now", or do you want the next card peeking?
  4. Is the Today's list card in the right place and size?
  5. Does the day view read clearly with work parted by prayer breaks?
  6. Anything that feels off in Arabic?
- [ ] **Step 4: Commit** `docs(prototype): review guide and captured states`
- [ ] **Step 5: STOP.** Do not start plan 04. Report to the owner: where `REVIEW.md` and the screenshots are, and that plan 04 (screens and design system) will be written from their answers and exported tokens.
