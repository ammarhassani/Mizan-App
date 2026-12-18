# Mizan internal product audit (as built, from its own documents)

**Date:** 2026-12-18
**For:** the product analyst answering `Docs/product/ANALYST_BRIEF.md` §1 ("keep the depth, layer it, or cut to a core").
**Scope:** internal documents, the current code on branch `reboot`, the screenshots in `Docs/app/screens/`, and git history. No web research. No file other than this one was changed.

**How to read this:**
- Sections A–E are **evidence**. Every claim cites a file and a section or line number.
- Section F is **judgment**, and is labelled as such.
- Counts of options come from the spec and, where the spec is silent, from the built screens. Code is cited only to make a count concrete.
- Tap counts in B are estimates from code and screenshots, not from a run on a device.

## Source aliases

| Alias | Full path |
|---|---|
| BRIEF | `c:\Users\WinDows\Desktop\Dev\Mizan-App\Docs\product\ANALYST_BRIEF.md` |
| SPEC | `c:\Users\WinDows\Desktop\Dev\Mizan-App\Docs\superpowers\specs\2026-12-14-mizan-reboot-design.md` |
| REPORT | `c:\Users\WinDows\Desktop\Dev\Mizan-App\reports\Habit app retention psychology.md` |
| PRD | `c:\Users\WinDows\Desktop\Dev\Mizan-App\Docs\Mizan Full PRD.md` |
| EH | `c:\Users\WinDows\Desktop\Dev\Mizan-App\Docs\plans\2026-01-21-event-horizon-design.md` (the points/XP design) |
| NOTES-PRS | `c:\Users\WinDows\Desktop\Dev\Mizan-App\research_notes\Habit app retention psychology\progress_reward_streaks.md` |
| HANDOFF | `c:\Users\WinDows\Desktop\Dev\Mizan-App\Docs\superpowers\HANDOFF.md` |
| ROADMAP | `c:\Users\WinDows\Desktop\Dev\Mizan-App\Docs\superpowers\plans\2026-12-14-mizan-00-roadmap.md` |
| P04 | `c:\Users\WinDows\Desktop\Dev\Mizan-App\Docs\superpowers\plans\2026-12-14-mizan-04-design-system-screens.md` |
| R04 / R05 / R06 | `...\Docs\superpowers\plans\2026-12-14-mizan-04-rulings.md`, `...-05-rulings.md`, `2026-12-15-mizan-06-rulings.md` |
| P06 | `c:\Users\WinDows\Desktop\Dev\Mizan-App\Docs\superpowers\plans\2026-12-15-mizan-06-widgets-platform-release.md` |
| APPREV | `c:\Users\WinDows\Desktop\Dev\Mizan-App\Docs\app\REVIEW.md` |
| PROTOREV | `c:\Users\WinDows\Desktop\Dev\Mizan-App\Docs\prototype\REVIEW.md` |
| CHECKLIST | `c:\Users\WinDows\Desktop\Dev\Mizan-App\Docs\release\CHECKLIST.md` |
| FIQH | `c:\Users\WinDows\Desktop\Dev\Mizan-App\Docs\fiqh\2026-12-14-decisions.md` |
| SCR | `c:\Users\WinDows\Desktop\Dev\Mizan-App\Docs\app\screens\` (file names given) |
| ARB | `c:\Users\WinDows\Desktop\Dev\Mizan-App\lib\l10n\app_en.arb` (cited by string key; 463 keys) |
| Code | paths relative to `c:\Users\WinDows\Desktop\Dev\Mizan-App\` |

## Baseline facts

- **Status:** built and tested on Android; iOS widgets and the iOS platform pass are still owed; no users besides the owner (BRIEF §4, lines 61–65; HANDOFF lines 5–8).
- **Tests:** engine 478, app 762 (R06 line 7).
- **Size:** about 6,300 lines of engine Dart (`packages/engine/lib`) and about 19,100 lines of app Dart (`lib/`, excluding generated l10n). 463 English UI strings (ARB).
- **Decisions needed to build it:** 147 table rows of executor rulings across six plans (R01 50, R02 26, R03 8, R04 29, R05 16, R06 18), plus 9 fiqh decisions (FIQH lines 10–20).
- **Content shipped:** 13 paths with 47 rungs and 175 steps (`assets/content/paths/*.json`); 21 season cards (weekly 7, monthly 3, annual 11; `assets/content/seasons/*.json`); presets: 22 intake, 20 habit, 15 task (`assets/content/presets/*.json`).
- **Inconsistencies in the brief, noted so the analyst is not misled:**
  - BRIEF line 21 calls §4 a "19-row" inventory; the table has 20 rows (BRIEF lines 71–90).
  - BRIEF line 72 says "Five kinds"; the spec has six kinds, four of them user-created (SPEC §6.1.1, lines 92–99).
  - BRIEF line 81 says "8 worship and 4 life starter paths"; the content has 9 worship paths (morning and evening adhkar are separate files) and 4 life paths.
  - BRIEF line 51 calls the PRD "an iOS planner with AI and points". The PRD has AI (PRD line 5, line 973) but **no points**. The points, XP and currency come from the separate Event Horizon design (EH lines 76–272). See D.
- **"Pardons":** the owner's word (BRIEF line 13) is undefined in the documents. BRIEF line 21 says to ask. Candidates in the build are the grace layers (SPEC §6.9) and the state periods (SPEC §6.9.1). This audit does not assume either.

---

# A. Per-feature catalogue (20 inventory rows)

Template per entry: **Sees/does** · **Options** · **Why (spec)** · **Serves** · **Dependencies** · **Complexity** · **Default visibility**.

### A1. Item model (SPEC §6.1, §6.1.1, §6.1.5)

- **Sees/does:**
  - The "+" on Now opens "What are you adding?" with three kinds: "Intake: medicine, supplements, water", "A habit I am growing" and "A task to get done" (`lib/ui/editor/item_editor.dart:512-520`; ARB `editorKindTitle`, `kindIntake`, `kindHabit`, `kindTask`).
  - The fourth user kind, the axiom (shown as "commitment"), is created elsewhere: onboarding page 5, or Settings → My commitments (P04 line 438).
  - Prayer and season cards are system kinds (SPEC lines 94, 99).
- **Options:**
  - 6 kinds in all (4 user-created, 2 system).
  - Each user kind has its own fields (see A9, A10, A15, A8). Every non-axiom item also gets "Can come up during [axiom]" toggles, one per axiom (`lib/ui/editor/kind_fields.dart:154-167`).
  - Presets speed up entry: 22 intake, 20 habit, 15 task.
- **Why (spec):**
  - "Everything in a life is described by three independent choices: what kind of thing it is, when it happens, and how often it repeats." (SPEC §6.1, line 88)
  - "A life is more than habits ... all live in one model, each behaving the way that kind of thing should." (SPEC §1, line 17)
  - Goal 3: "One consolidated item model for the whole life" (SPEC §3, line 34).
- **Serves:**
  - The kind split is how red line 4 (no game elements on critical intake) and red line 3 (worship) are enforced per kind (SPEC §6.1.5, lines 141–146).
- **Dependencies:**
  - Everything: Now queue, day view, notifications, stats, widgets.
  - BRIEF §5 line 96: the item model and the prayer engine are "expensive to change, because everything sits on them".
- **Complexity:** **High.** The user must choose a kind before anything else, and the kind decides which rules apply. Those rules are mostly invisible until later (for example, only habits get streaks).
- **Default visibility:** The kind choice is on every "+". Axioms are visible only if configured.

### A2. Timing (SPEC §6.1.2)

- **Sees/does:** Editor step "Does this have a time?", then "When?" (SCR `editor-timing-en-light.png`). The screenshot shows 5 choices before the wheels: At a time / Between two times / After an event, then A clock time / Around an event.
- **Options:**
  - Yes/No (`lib/ui/editor/timing_step.dart:17-27`).
  - **No time:** 3 periods: today, week, month (`timing_step.dart:42-47`).
  - **A time:** 3 modes: fixed, window, after an event (`timing_step.dart:132-145`). Each time point is either a clock time (hour and minute wheels) or "Around an event" (`timing_step.dart:250-259`).
  - **Events offered:** 11 fixed anchors (5 prayer starts, 5 prayer ends, sunrise), plus 2 per axiom, plus 1 per other item for "After" (`timing_step.dart:310-338`). For habits, only the prayers the user keeps are offered.
  - **Offset wheel:** 73 positions, −3 h to +3 h in 5-minute steps (`timing_step.dart:281-289`).
  - **Duration wheel:** 97 positions, none to 8 h (`timing_step.dart:159-169`).
  - **"After an event":** an optional end time (`timing_step.dart:199-220`).
  - "Add another time" allows any number of timings per item (`timing_step.dart:78-81`).
  - A worship habit timed inside a disliked time gets a note and a suggested time instead (`timing_step.dart:87-107`).
- **Why (spec):**
  - "The first question when creating an item is 'Does this have a time?' — the owner's flag." (line 105)
  - Anchors: "Prayer anchors are the default suggestion for habits (the report: event cues build automaticity)" (line 114). Evidence for this: REPORT lines 13 and 19 (Stawarz 2015; if-then d = .27–.66).
- **Serves:**
  - Red line 1, because prayer is the anchor spine.
  - The report's finding that cues should be prayers the user already keeps (REPORT line 21; SPEC §6.7 line 233).
- **Dependencies:**
  - The prayer engine (anchors) and axioms (anchors).
  - Occurrence expansion, the Now order, the day view, notifications and widgets.
  - Called out as expensive to change (BRIEF line 96).
- **Complexity:** **High.**
  - Two nested binary choices, then wheels, on every timed item.
  - The anchor model (window ends at "Dhuhr −10 min", or "after Gym is logged") is a new concept for most users.
- **Default visibility:**
  - Every item added through "+" passes through it (editor steps 3–4, `item_editor.dart:390`).
  - Defaults: intake and tasks have no time; habits default to "after the first kept prayer" (`item_editor.dart:56-74`).

### A3. Repeat (SPEC §6.1.3)

- **Sees/does:** Editor step "How often?" (ARB `repeatTitle`).
- **Options:** 8 modes (`lib/ui/editor/repeat_step.dart:64-74`):
  - Once.
  - Every day.
  - On chosen days (7 toggles).
  - A number of times (1–7 per week or 1–31 per month).
  - Every few days (2–60).
  - Monthly on a date (31).
  - Monthly on a Hijri date (30).
  - On days another item happens (shown only when other items exist).

  It also has a start-date wheel (731 days) and an end (none, or a date wheel) (`repeat_step.dart:172-199`).
- **Why (spec):**
  - "Same options for every kind" (line 118).
  - The linked repeat exists for "protein shake on gym days" (SPEC §6.6 line 227).
  - The Hijri date exists for Ayyam al-Beed (SPEC §6.8 line 249).
- **Serves:** Goal 3 (one model). The Hijri date supports goal 4, year-round content (SPEC line 35).
- **Dependencies:**
  - Occurrence expansion, which feeds the Now queue, stats and consistency windows.
  - Rolling consistency counts "eligible" units, so repeat rules shape what a miss is (SPEC §6.9, line 258).
- **Complexity:** **Medium–high.** It is 8 modes; the linked and Hijri modes need concepts that exist nowhere else in the app.
- **Default visibility:** Every add passes through it. Default is every day (tasks: once) (`item_editor.dart:72, 160`).

### A4. Priority ladder (SPEC §6.1.4)

- **Sees/does:** Nothing directly. The user sees its effects:
  - the order of cards on Now;
  - deferral during an axiom;
  - the 3-task pick cap ("Three for today", ARB `threeForToday`).
- **Options:**
  - 0 user settings. It is a fixed 8-level order, with ties broken by deadline (lines 124–133).
  - Indirect controls: "Can come up during [axiom]" per item (A1), and the pick cap of 3, which is a constant (`packages/engine/lib/src/config.dart:5`).
- **Why (spec):** "Nothing overflows ... One fixed order decides the Now queue, conflicts in the day view, and which notifications win the iOS 64-notification budget" (lines 120–122). It has four bounding rules (lines 133–137).
- **Serves:** Red line 1 ("Prayer — always top", line 124) and red line 9 (the queue ends; anytime items never get their own card, line 134).
- **Dependencies:**
  - The Now queue and the day view.
  - The notification scheduler's rolling window (SPEC §7.6, line 413).
  - The widget "next" rule (R06 R8, line 43).
- **Complexity:** **Low for the user** (invisible); high in the engine.
- **Default visibility:** Always in effect, never configured.

### A5. Now screen (SPEC §6.2)

- **Sees/does:** One thing at a time on the wall (SCR `now-dose`, `now-dhuhr`, `now-end`, `list-open`).
  - **Prayer card:** "Open until 14:47" and one Prayed button. A swipe up works only when the screen does not scroll (R04 R11, line 34). There is no Skip or Snooze (PROTOREV answer 12, line 66).
  - **Critical dose:** Taken / Skipped / Not sure, plus "Last taken yesterday 20:02". After 30 minutes it turns into the passive "Did you take the 08:00 dose?" with Taken / Not taken / Not sure (SCR `now-dhuhr`; P04 line 267).
  - **Habit, intake, task and season cards:** Done, plus "Skip today" and "Snooze" links (`lib/ui/now/cards/card_input.dart:145-180`). Snooze is fixed at 15 min (`config.dart:6`). Partial amounts can be logged (P04 line 272).
  - **Today's list:** collapsed, it is one line ("Today's list, 4 left"). Open, it groups Intake, Habits and Tasks with ticks, "+250 ml / +500 ml", "Add a task for today", "Show less" and "Not now" (SCR `list-open-en-light.png`).
  - **End card:** "Done until Dhuhr, 11:48" (SCR `now-end`). Every 28 days it may carry "Is Mizan helping you or pressuring you?" (P04 line 330; R04 R16, line 39).
  - **Also on the wall:**
    - the welcome-back card "New day. Bismillah." (ARB `welcomeBack`);
    - make-up cards ("Make up last night's {name}");
    - grouped "After Dhuhr" cards (P04 line 276);
    - the status line ("Work until 16:00 / Paused for Dhuhr");
    - the "Then:" line, the momentum line, and "See the whole day".
  - **Chrome:** "+" and the menu mark (SCR `now-dhuhr`). The menu has 7 destinations: Whole day, Tasks, Habits, My state, Muhasabah, Stats, Settings (`lib/ui/menu_screen.dart:25-37`).
- **Options:** No settings of its own. Per card, the user sees 1–3 actions plus 1–3 links.
- **Why (spec):**
  - Goal 1: "A 'Now' screen that always answers 'what do I do now?', one card at a time, one gesture to log, and never overflows." (SPEC §3, line 32)
  - Owner's intent: "always tells them what to do now and what comes next" (SPEC §1, line 13).
  - Evidence: single-tap prompts held 67.6% compliance (REPORT line 9); a finite queue that ends (REPORT lines 3, 7, 11).
- **Serves:** Red lines 1, 4, 6 and 9.
- **Dependencies:**
  - Ladder (A4), item model (A1), prayer (A7), axioms (A8), grace (A12) and seasons (A14).
  - Widgets mirror it (A18).
- **Complexity:** **Low** per screen. Each card shows one main action.
- **Default visibility:** Yes; it is the home screen (P04 line 214).

### A6. Day view (SPEC §6.3)

- **Sees/does:**
  - A sun-curve band with prayer ticks.
  - A list grouped by prayer periods, with work split by prayer ("Work until Dhuhr", then "Work until Asr"), and Previous day / Next day (SCR `day-en-light.png`).
- **Options:**
  - Long-press to move an item: "Just today" or "From now on" (P04 lines 352–354).
  - Edit, stop and undo from the day view (commit `613edd7`).
  - "I prayed it" for a past prayer, which logs a made-up prayer (P04 line 356).
  - "Pick a new time" for a missed one-off timed task (P04 line 355).
- **Why (spec):** "A vertical timeline of the whole Mizan day (Fajr → Fajr), reachable from every card. Prayers are the spine." (lines 180–181)
- **Serves:** Red line 1 (prayer as spine; axioms "cut" by prayer) and red line 6 (reschedule helper, never a penalty).
- **Dependencies:**
  - The Mizan-day boundary (SPEC §6.1.6), axiom blocks and prayer breaks, and the occurrence engine.
  - It is the only place to log a made-up past prayer or move an item.
- **Complexity:** **Medium.** It is read-mostly; the move and made-up actions are hidden behind long-press and per-row links.
- **Default visibility:** One tap from every Now card ("See the whole day").

### A7. Prayer (SPEC §6.4, §6.1.6)

- **Sees/does:**
  - The prayer card leads Now while its window is open.
  - After Asr's chosen end or Isha's midnight, the card reads "Pray it now", with no time and no "late" (PROTOREV line 97; FIQH D1, D9).
  - On Fridays it shows Jumu'ah. While travelling it notes "2 rak'ahs". While staying, a "Prayed Asr with it" link appears (P04 line 263).
  - While Excused, no prayer is named anywhere (R06 R15, line 50; SCR `widget-android-prayer-excused-ar-light.png` shows only the Hijri date).
- **Options:**
  - **Onboarding:** 22 calculation methods, the suggested one first (`lib/ui/onboarding/onboarding_flow.dart:173-190`; `packages/engine/lib/src/prayer/prayer_settings.dart:6-29`), and which of the 5 prayers you keep.
  - **Prayer settings** (`lib/ui/settings/prayer_settings.dart:53-188`):
    - method (22);
    - Asr (2);
    - high-latitude rule (4; `prayer_settings.dart` engine lines 38–43);
    - per-prayer adjustment (5 prayers × earlier/later, ±30 min; R04 line 88);
    - Jumu'ah shown as Dhuhr (toggle);
    - combine on the road (toggle);
    - stay rule: Ibn Baz 4 days or no limit (2);
    - anchors only, with no logging (toggle);
    - Quran while Excused (toggle);
    - week start (3).
  - **Elsewhere:**
    - Hijri offset (5; Settings root, SCR `settings-en-light.png`);
    - location;
    - adhan per prayer (5 toggles), with a sound choice hidden because no sound is cleared (R06 R6, line 41);
    - travel modes (2) in My state.
- **Why (spec):**
  - Goal 2: "Prayer as the top level of the day, calculated offline, correct per fiqh (windows, not points). Nothing ranks above prayer." (SPEC §3, line 33)
  - "A prayer is never hidden by, merged into, or ranked below anything else." (line 196)
- **Serves:**
  - Red line 1.
  - Red line 5 ("no late label", line 199; no headline streak, line 205).
  - Red line 10 (Excused).
  - The Saudi-scholars rule (BRIEF line 117; FIQH lines 3–20).
- **Dependencies:**
  - Everything: anchors (A2), the Mizan day boundary at Fajr (SPEC line 149), the Hijri changeover at Maghrib (line 150), axiom breaks (A8), seasons (A14), states (A12), widgets (A18), and muhasabah consistency (A16).
  - BRIEF line 96 names the prayer engine as one of the two expensive things to change.
- **Complexity:**
  - **Low** on Now: one button.
  - **High** in settings: 10 control groups, several needing fiqh knowledge (high-latitude rule, stay rule, Hanafi Asr).
- **Default visibility:**
  - Cards: yes. Logging is on by default and private (SPEC line 200).
  - **Adhan notifications are off for every prayer by default** (`packages/engine/lib/src/notify/notification_plan.dart:92,98`), and onboarding never asks (onboarding_flow.dart lines 40–47; R04 R30, line 51).

### A8. Axioms, shown to users as "commitments" (SPEC §6.5)

- **Sees/does:**
  - The status line ("Work until 16:00", "Paused for Dhuhr").
  - Work blocks split by prayer in the day view.
  - Settings → My commitments.
  - A long-press on the banner opens exceptions (P04 line 438).
- **Options:**
  - **Editor**, all on one screen (`lib/ui/axioms/axiom_editor.dart:228-332`):
    - name;
    - 7 weekday toggles;
    - one or more blocks, each with a "from" and an "until" that is a clock time or an event plus an offset;
    - travel buffer before and after (2 wheels, 0–120 min);
    - break length per prayer (5 wheels, 0–60 min);
    - an optional fixed break time per prayer (5 clocks).

    That is roughly 20+ controls for one axiom.
  - **Exceptions:** Off today; Different hours today; an exception period of up to 120 days, with "Undo period" (P04 lines 432–435; `lib/ui/axioms/axiom_exceptions.dart:27`).
  - **Per other item:** "Can come up during" (A1). An axiom start reminder, off by default (`notification_plan.dart:94`).
- **Why (spec):**
  - "Assumed to happen. No daily tick. The user records exceptions only." (line 211)
  - "Prayer cuts axioms." (line 212)
  - "Axioms are anchors: 'after work', 'before uni'." (line 213)
  - Owner's day includes work (SPEC line 26).
- **Serves:**
  - Red line 1 (prayer breaks cut work).
  - Anti-goal "A Now screen flooded" (SPEC line 51), through deferral during axioms (line 214).
- **Dependencies:**
  - Anchors (A2).
  - Now deferral and the "allowed during" list.
  - Day view drawing.
  - Sick state scope (SPEC line 275).
  - Axiom stats (A16).
  - Engine rule R01 R75: a habit "after work" is not due on a non-work day (`2026-12-14-mizan-01-rulings.md` line 29).
- **Complexity:** **Medium–high.** It is the densest single editor in the app.
- **Default visibility:** Only when configured. Onboarding page 5 is skippable (`onboarding_flow.dart:209-228`).

### A9. Intake (SPEC §6.6)

- **Sees/does:**
  - Anytime intake shows as ticks and quick-adds on Today's list (SCR `list-open`).
  - Timed intake gets its own card.
  - Critical intake gets the explicit three-button card and one follow-up (SCR `now-dose`).
- **Options:**
  - Amount type: 3 (tick, count, measure).
  - Unit (free text, or fixed by the preset), target, and quick-adds as a typed list (`kind_fields.dart:186-230`).
  - The Critical toggle, and "Show the name on the lock screen" (only when critical; off by default) (`kind_fields.dart:37-53`).
  - Timing and repeat as for every item.
  - 22 presets. The medicine presets default to Critical on (P04 line 398; `assets/content/presets/intake.json`, `medicine`, `"critical": true`).
  - "Make this a habit" appears only when editing a non-critical intake (`item_editor.dart:562-572`; R04 R23, line 18).
- **Why (spec):**
  - "Anything you take or consume" (line 96).
  - The owner takes medicine, supplements and water (SPEC line 26).
  - Critical rules come from the evidence that gamified doses risk false records (REPORT lines 107–109).
- **Serves:** Red line 4 (no game elements, no dose advice, names off the lock screen) and the Apple 1.4.1 / 4.5.4 constraints (SPEC line 65).
- **Dependencies:**
  - Ladder levels 2 and 6.
  - Individual notifications and exact alarms (A17).
  - Today's list (A5), the widgets' +250 ml (and no Done for critical) (A18), and stats (A16).
- **Complexity:** **Medium.** The critical rules are fixed and simple to use; configuring a measure item (unit, target, quick-adds) asks for typed numbers.
- **Default visibility:** Only when added.

### A10. Habits (SPEC §6.7)

- **Sees/does:**
  - Habit cards with a path step ("Juz 12, step 3 of 5"; P04 line 271).
  - A habit screen with "21 of the last 28", reserves left, current and longest run, rung and step, and modes (`lib/ui/habits/habit_screen.dart`; ARB `consistencyLine`, `reservesLeft`, `runNow`, `runLongest`).
- **Options:**
  - Class: Worship or Life (2).
  - Floor ("Start with"): 2–3 sizes for a preset, a typed number for a custom habit.
  - Modes: 3 (normal, "Just mark done, no numbers", paused) (ARB `habitModeTitle`, `modeNoNumbers`, `modePaused`).
  - Night wird toggle for worship habits (`kind_fields.dart:143-152`).
  - A step-up offer ("Ready for {floor}?": Yes, from today / Not now; declining hides it 14 days; P04 line 494).
  - A graduation offer (≥24 of the last 28 eligible days after ≥42 days; `config.dart:8-9`).
  - "Make this a habit" promotion.
  - Anchors limited to the prayers the user keeps (P04 line 405).
- **Why (spec):**
  - "Something you are growing ... The only kind with milestone paths, streaks, grace and reward moments" (line 97).
  - Graduation is "the north-star signal that the app is working" (line 236).
  - Evidence: if-then plans (REPORT line 19); small floors (REPORT line 56); graduation from Buyalskaya's predictability (REPORT line 17).
- **Serves:**
  - Red lines 2 and 3 (no points; worship gets "Alhamdulillah" only).
  - Red line 4 (game elements on habits only).
  - Red line 8 (step-ups never automatic).
- **Dependencies:**
  - Paths (A11), grace (A12), rewards (A13) and stats (A16).
  - Digests step down for graduated habits (SPEC line 322).
  - The muhasabah "next small step" (P04 line 657).
- **Complexity:** **Medium–high.** It brings floors, class, modes, step-ups, graduation and anchors.
- **Default visibility:** Only when configured (onboarding 1–3, Menu → Habits, or "+").

### A11. Paths (SPEC §6.8)

- **Sees/does:**
  - Menu → Habits → a library grouped Worship and Life, plus "Your own habit" (P04 line 482).
  - An enrol screen with a floor, a timing, an if-then sentence ("After Fajr, I will read 1 page"), and the head start "You've already done {done} of {of}" (ARB `headStart`).
  - Progress on the habit screen and in stats: "One juz, step 3 of 4", "At 1 page a day, about 6 days to go" (SCR `stats-en-light.png`).
- **Options:**
  - 13 paths: adhkar evening and morning, Ayyam al-Beed, Duha, Monday/Thursday fasts, Qiyam, Quran wird, rawatib, tasbih, gym, reading, sleep, walking.
  - Each path has 2–3 floors, 3–5 rungs and 6–20 steps; 47 rungs and 175 steps in all (`assets/content/paths/*.json`).
  - Enrol choices: path, floor and anchor.
  - Later: step-up, graduation and the Eid taper re-enrolment (P04 line 496).
  - Pacing: the 90-day novelty window holds step-ups and fresh starts for week 1, then allows at most one new thing per 7 days (P06 Task 1, lines 129–133).
- **Why (spec):**
  - "Content must last all year, not three objectives finished in a week. Hand-authored milestone paths plus the Hijri calendar provide that." (SPEC §1, line 19)
  - Goal 4 (line 35).
  - Rung sizing from goal-gradient research (line 241; REPORT lines 89–91).
- **Serves:**
  - Red line 8: Sunnah ceilings, never auto-escalate (line 246).
  - Red line 2: per-habit ladders replace XP (REPORT line 29).
- **Dependencies:**
  - Habits (A10).
  - Rewards (facts such as "Step 3 of 4"; A13).
  - Now card subtitles (A5) and stats (A16).
  - Seasons: the Ramadan khatma plan is sized to the floor, and the Eid taper (A14).
  - Content packs and fiqh review (CHECKLIST lines 22–25).
- **Complexity:** **High** in concepts: path, rung, step, floor, step-up, ceiling, head start, graduation. Low in taps (see B7).
- **Default visibility:** Only when the user enrols.

### A12. Streaks and grace (SPEC §6.9, §6.9.1)

- **Sees/does:**
  - **Automatic, no setup:**
    - rolling consistency "N of the last 28";
    - current and longest run (hidden in Calm mode);
    - "1 reserve left this Hijri month" (ARB `reservesLeft`);
    - "Make up last night's Qiyam" on Now (P04 line 274);
    - "New day. Bismillah." and "Welcome back. Alhamdulillah." (ARB `welcomeBack`, `welcomeBackWorship`).
  - **Manual:** Menu → My state, with Excused, Sick, and Travelling (On the road / Staying in a city) (`lib/ui/state/state_screen.dart:269-316`).
- **Options:**
  - **State screen:**
    - a planned-end wheel (no end, or up to 120 days);
    - 3 state toggles (Travelling is 2 mode toggles);
    - per state, "What this covers" lists every eligible item as a toggle (`state_screen.dart:211-247`);
    - for Excused, the Quran toggle (`state_screen.dart:251-265`).
  - **Related settings:** the stay rule (2) and combining (toggle) (A7).
  - **Not user-settable:** reserves = 2 per habit, refilling at each Hijri month (`config.dart:2`), and the make-up window.
- **Why (spec):**
  - "For a user who is 'not productive yet,' the largest retention risk is the first lapse." (REPORT line 3)
  - Grace layers are "core retention features, not ethical extras" (REPORT line 3).
  - Evidence: broken streaks lower persistence, 66.23% vs 57.86% (REPORT line 64). Reserves gave up to 40% more days on goal (REPORT line 68). Rewarding the return gave +27% visits (REPORT line 68).
  - The spec itself flags the four layers as "a synthesis, not a tested design" (SPEC line 262; REPORT line 76).
- **Serves:**
  - Red line 6 (no streak-loss threats).
  - Red line 7 (grace never sold).
  - Red line 10 (no reason asked, never in summaries).
  - Users' "must survive lapses" (SPEC line 25).
- **Dependencies:**
  - Consistency windows skip covered days (SPEC line 258).
  - Prayers are hidden while Excused, and travel reshapes windows (A7).
  - Fast cards are suppressed (A14).
  - Recaps show "days kept" only (R04 R32, line 19).
  - Widgets name no prayer while Excused (A18).
  - Digests respect coverage (R01 R66–R71, line 89).
- **Complexity:**
  - **Low** for reserves, make-up and welcome back (automatic).
  - **Medium–high** for state periods: scope editing, travel modes, the 4-day rule message (ARB `stateFourDays`), and the Quran note.
- **Default visibility:** The automatic layers show on habits only. States only via the menu.

### A13. Rewards (SPEC §6.10)

- **Sees/does:**
  - **Worship habit:** "Alhamdulillah" for at most 900 ms.
  - **Life habit:** one true fact (for example "Longest run: {run}", "{rung} done"; ARB `factBestRun`, `factRungDone`).
  - **Intake, tasks and prayers:** a plain tick.
  - The fact also stays as one quiet line above the next card (P04 lines 322–327).
- **Options:** Calm mode (hides runs, celebrations and the fact line) and haptics on/off (Settings root; `lib/ui/settings/settings_screen.dart:207-234`).
- **Why (spec):**
  - "Every completion is credited the same way, every time. What varies is a true fact" (line 282).
  - Evidence: expected rewards undermine motivation, d ≈ −0.40, while informational feedback helps, d ≈ +0.33 (REPORT line 44).
- **Serves:** Red lines 2 and 3.
- **Dependencies:** Paths and streak data, and the fact templates (`assets/content/copy/facts.json`).
- **Complexity:** **Low.**
- **Default visibility:** Yes, on habit completion.

### A14. Seasons (SPEC §6.11)

- **Sees/does:** Cards appear on their own.
  - **Weekly:** Kahf on Friday, Jumu'ah, Friday salawat, Monday and Thursday fasts, and their suhoor cards.
  - **Monthly:** Ayyam al-Beed, the new moon, and a monthly recap.
  - **Annual:** Ramadan fast, taraweeh, the Ramadan khatma plan, the last ten nights, the Eid taper, Eid al-Fitr, the six days of Shawwal, the ten days of Dhul Hijjah, Arafah, Eid al-Adha, and Ashura (`assets/content/seasons/*.json`).
  - Lapsed users see "A fresh start" (ARB `freshStart`).
- **Options:**
  - Per card: Done / Skip today / Snooze.
  - "Keep your N pages a day" on the khatma card (P04 line 289).
  - The Eid taper's "pick one habit" (P04 line 496).
  - The Hijri offset (5).
  - **No setting turns season cards off.** None appears in `settings_screen.dart`, `prayer_settings.dart` or `notification_settings.dart`.
- **Why (spec):**
  - Goal 4, year-round content (line 35).
  - "Season tracks are free, finishable with normal effort, never expire forever, re-run every year" (line 295).
  - Evidence: loops and arcs, and the Hijri calendar as non-manufactured renewal (REPORT line 93). Ramadan doubles Muslim Pro use (REPORT line 97).
- **Serves:**
  - Red line 3 (no reward for worship).
  - Red line 8 (ceilings).
  - Red line 9 ("replace, not stack", line 299).
  - Red line 10 (no fast prompts while Excused, line 301).
  - The fiqh guards (line 300; FIQH D4–D7).
- **Dependencies:**
  - The Hijri engine and offset.
  - Prayer anchors (suhoor and iftar; ROADMAP line 35).
  - Habits (a season fast and an enrolled habit merge into one card; R05 line 44).
  - States and the novelty window (A11).
  - Recaps in stats (A16).
- **Complexity:** **Low for the user**; high for content and scholar review (CHECKLIST line 22).
- **Default visibility:** Yes. It is the only feature that adds cards with no setup at all.

### A15. Tasks (SPEC §6.12)

- **Sees/does:**
  - Menu → Tasks has three sections: For today (at most 3), Still open (no red, never "overdue"), and Coming up (P04 line 455).
  - On Today's list: "Add a task for today" (SCR `list-open`).
- **Options:**
  - Notes, place, a deadline (none, or a date wheel of 731 days), and a reminder for timed tasks (6 choices: none, 15 min, 30 min, 1 h, 2 h, 1 day) (`kind_fields.dart:86-139`).
  - Timing and repeat as every item. 15 presets.
- **Why (spec):**
  - "Something to get done" (line 98).
  - "Untimed tasks don't enter the day on their own. They wait in the task list; the user picks up to 3 for today" (line 135).
  - Owner's appointments and errands (SPEC line 26).
- **Serves:** Red line 6 ("never 'overdue' in red", line 307) and red line 9 (picks bound the queue).
- **Dependencies:**
  - Ladder level 3 (timed tasks) and Today's list.
  - Lead-time notifications, the day view reschedule helper, and task stats.
- **Complexity:** **Medium.** The pick model is a second step the user must know about (see B4).
- **Default visibility:** Only when added. The task list sits behind the menu.

### A16. Muhasabah and stats (SPEC §6.13)

- **Sees/does:**
  - **Muhasabah** (SCR `muhasabah-en-light.png`): Umar's quote; "Blessings to thank for" (done items); "To return to" (open items, including unprayed prayers); "Your prayers in their time — Only you see this", with per-prayer "N of the last 28 days"; and "One small step for tomorrow" (ARB `muhasabahNextStep`).
  - **Stats** (SCR `stats-en-light.png`):
    - per habit: consistency, a 28-cell heatmap, longest run, path step, pace, and monthly days kept;
    - intake amounts and a neutral critical log;
    - axiom hours;
    - tasks done, kept and rescheduled;
    - season recaps;
    - wellbeing answers (P04 lines 660–667).
  - **Data:** export JSON, export CSV, import (replaces all), delete all (two confirms) (`lib/ui/settings/data_screen.dart:230-246`).
- **Options:**
  - A muhasabah reminder after Isha (off by default; `notification_plan.dart:96`).
  - No stats options.
  - Data: 4 actions.
- **Why (spec):**
  - Goal 6: "Rich, honest data: full history, stats for every kind, muhasabah review, export." (line 37)
  - Users include "data enthusiasts" (line 25).
  - Stats are a "second layer, not the home screen" (line 314).
  - Evidence: monitoring helps, d ≈ 0.40, but tracking costs enjoyment (Etkin) and "tracking too many things is a classic pitfall" (REPORT line 113).
- **Serves:**
  - Red line 3 (no totals, no "accepted").
  - Red line 5 (prayer consistency only here).
  - Red line 10 (Excused days never shown).
  - Red line 11 (local export).
- **Dependencies:** The event log (all kinds) and Excused hiding (R04 R32).
- **Complexity:** **Low** to use (read-only), but long screens.
- **Default visibility:** Menu only.

### A17. Notifications (SPEC §6.14)

- **Sees/does:**
  - Digests after chosen prayers, listing what is due.
  - Individual critical-dose alerts.
  - Task lead-time alerts.
  - Adhan, if switched on.
- **Options:** Settings → Notifications (`lib/ui/settings/notification_settings.dart:133-221`):
  - adhan: 5 toggles (default all off);
  - digests: 5 toggles, at most 3 (default after Fajr, Dhuhr and Maghrib; `notification_plan.dart:99-103`);
  - axiom start reminder (off by default);
  - "Allow exact alarms" (Android, when needed);
  - the reliability guide (Android): 6 maker-specific instruction sets (`lib/ui/settings/reliability_screen.dart:16-21`).

  Elsewhere:
  - the muhasabah reminder (Settings root);
  - Calm mode;
  - per-task lead time (A15).
- **Why (spec):**
  - "Everything else ... goes into at most three digests a day, delivered after chosen prayers" (line 322).
  - Permission is asked "when it's first needed" (line 325).
  - Evidence: batching three times a day improved wellbeing (REPORT line 103), and reminders can hinder habit formation (REPORT line 13).
- **Serves:**
  - Red line 6 (no streak-risk copy).
  - Red line 4 (names off the lock screen; digests never name critical intake, R05 R18, line 26).
  - Apple 5.1.2(i) (SPEC line 65).
- **Dependencies:**
  - The ladder (iOS 64-pending budget; SPEC line 413).
  - Item kinds, states (coverage) and graduation (step-down).
  - The background replan (R06 R18).
- **Complexity:** **Medium.**
- **Default visibility:** Digests and critical alerts work without configuration. Adhan must be switched on per prayer.

### A18. Widgets (SPEC §6.15)

- **Sees/does:** 3 Android widgets.
  - **Next:** the next item and its time; Done for habits and tasks, never critical. A prayer goes first when it overlaps (R06 R8). SCR `widget-android-next-en-light.png` shows "Next Jumu'ah 11:50".
  - **Today:** rows with Done and "+250 ml" (SCR `widget-android-today-en-light.png`).
  - **Prayer:** the next prayer's countdown and the Hijri date. While Excused, only the Hijri date (SCR `widget-android-prayer-*`).
- **Options:** 0 widget settings.
- **Why (spec):**
  - "No teasers, no persistent dashboard." (line 330)
  - Evidence: 60–70% of tracker sessions are 5-second glances (REPORT line 111).
- **Serves:**
  - Red line 1 (prayer first, R8).
  - Red line 4 (no Done on critical; no lock-screen widget on iOS, P06 line 704).
  - Red line 10.
- **Dependencies:**
  - A snapshot of the Now queue.
  - The headless runtime.
  - The snapshot contract (R8, R10, R17; R06 lines 43–52).
- **Complexity:** **Low.**
- **Default visibility:** Only if the user adds one. **iOS widgets are not built yet** (E).

### A19. Onboarding (SPEC §6.16)

- **Sees/does:** 8 pages (`onboarding_flow.dart:29-38`):
  1. Language.
  2. "Where are you?" (SCR `onboarding-location-en-light.png`).
  3. "How prayer times are calculated".
  4. "Which prayers do you already pray regularly?"
  5. "Do you work, study or go to school?" (skippable).
  6. "Pick one to three habits" (skippable).
  7. "Anything else to add?" (skippable).
  8. "Before you start": honest copy and "Everything stays on this phone".
- **Options:**
  - language (2);
  - location (GPS, or a city search in Arabic or Latin);
  - method (22);
  - kept prayers (5, multi-select);
  - commitments (the full axiom editor, A8);
  - habits (13 paths plus "Your own habit", each opening the enrol screen);
  - extras (Intake / Task, each opening the full 6-page editor).
- **Why (spec):**
  - Onboarding offers "1–3 self-chosen habits", "anchors the user already keeps", the smallest floor, honest "2 to 5 months" copy, and no permission wall (REPORT line 121).
  - "The first 90 days are treated as the habit-forming window" (SPEC line 342).
- **Serves:** Red line 6 (honest copy, no "21 days") and red line 11 (privacy line).
- **Dependencies:**
  - Kept prayers decide habit anchor offers (A2, A10).
  - Location and method feed the prayer engine (A7).
  - The first day starts the novelty window (R06 R7).
  - A critical dose added here triggers the notification prompt at the end (R04 R30).
- **Complexity:** **Medium** at minimum (8 pages, 4 real decisions); **high** if the optional pages are used (they open the full editors).
- **Default visibility:** First run.

### A20. Settings (SPEC §6.17)

- **Sees/does:**
  - The Settings root (SCR `settings-en-light.png`) has 5 sub-pages: Prayer settings, Location, Notifications, My commitments, Your data.
  - It has 8 inline controls: Language (2), Numbers (2), Hijri adjustment (5), Theme (3), Calm mode, muhasabah reminder, haptics, and the "helps or pressures me" question (`settings_screen.dart:116-234`).
- **Options:**
  - About 40 distinct controls across Settings, excluding per-axiom fields:
    - root 8;
    - prayer 10 groups plus 5 adjust rows;
    - location 2;
    - notifications ~12;
    - data 4.
  - "Review your prayer settings" appears if the stored settings are corrupt (P04 line 599).
- **Why (spec):**
  - Calm mode "anticipates the proposed EU Digital Fairness Act's right to switch off compulsive features" (line 347).
  - The wellbeing check exists because "a local-only app cannot run A/B tests on itself" (REPORT line 140).
  - Prayer settings exist because "Calculation method, the Asr method, the high-latitude rule and per-prayer offsets must all be user settings" (REPORT line 60).
- **Serves:** Red lines 6 and 11; the fiqh rule.
- **Dependencies:** Each setting feeds its feature; prayer settings feed everything (A7).
- **Complexity:** **Medium–high** in total, but all of it is two or more taps from Now.
- **Default visibility:** Menu → Settings.

### A-summary

| # | Feature | User-facing options (approx.) | Complexity | Visible by default? |
|---|---|---|---|---|
| A1 | Item model | 6 kinds (4 user); per-kind fields; 57 presets | High | Kind choice on every add |
| A2 | Timing | 2 × (3 periods \| 3 modes × clock/event × 11+ anchors × 73 offsets) + duration 97 + multi-time | High | Every add |
| A3 | Repeat | 8 modes + sub-wheels + start/end | Med–high | Every add |
| A4 | Priority ladder | 0 (fixed) | Low (user) | Always on, invisible |
| A5 | Now | 0 settings; 1–3 actions per card | Low | Home |
| A6 | Day view | move, edit, made-up, reschedule | Medium | 1 tap |
| A7 | Prayer | 22 methods + ~10 setting groups + 5 adhan toggles | Low on Now / High in settings | Cards yes; adhan **off** |
| A8 | Axioms | ~20+ controls per axiom + 3 exception types | Med–high | Configured only |
| A9 | Intake | 3 amount types, unit, target, quick-adds, Critical, lock-screen | Medium | Configured only |
| A10 | Habits | class 2, floor, modes 3, night wird, step-up, graduate | Med–high | Configured only |
| A11 | Paths | 13 paths, 47 rungs, 175 steps, floors 2–3 | High (concepts) | Configured only |
| A12 | Streaks & grace | 3 states (+2 travel modes), scope toggles, planned end | Low (auto) / Med–high (states) | Auto on habits; states via menu |
| A13 | Rewards | Calm mode, haptics | Low | Yes |
| A14 | Seasons | 21 cards; no off switch | Low (user) | Yes, automatic |
| A15 | Tasks | notes, place, deadline, reminder 6, pick 3 | Medium | Configured only |
| A16 | Muhasabah & stats | read-only; 4 data actions | Low | Menu |
| A17 | Notifications | ~12 controls; digests default 3 | Medium | Partly |
| A18 | Widgets | 3 widgets, 0 settings | Low | User adds |
| A19 | Onboarding | 8 pages; optional pages open full editors | Medium / High | First run |
| A20 | Settings | ~40 controls | Med–high | Menu |

---

# B. Friction audit

**Conventions:**
- A *tap* is a touch on a control, including Next and Save.
- Wheel turns, typing and OS dialogs are counted separately.
- *Screens* means full pages pushed or stepped through.
- *Concept gates* are terms or ideas the user must understand to choose correctly.

### B1. First-run onboarding

Source: `onboarding_flow.dart:153-321`; SPEC §6.16; SCR `onboarding-location-en-light.png`.

| Page | Minimum path | Taps | Concept gate |
|---|---|---|---|
| 1 Language | default preselected → Next | 1 | — |
| 2 Location | type city, tap result, Next (or "Use my location" + OS dialog + Next) | 2 + typing (or 3) | — |
| 3 Method | suggested first → Next | 1 | "calculation method" (22 options) |
| 4 Kept prayers | tap 0–5 → Next | 1–6 | Honesty about one's own prayer; hint: "New habits are suggested after these prayers" (ARB `keptPrayersHint`) |
| 5 Commitments | Skip | 1 | "commitment" (axiom) |
| 6 Habits | Skip | 1 | "habit size" / floor, path |
| 7 Extras | Skip | 1 | Intake vs task |
| 8 Honest | Begin | 1 | — |

- **Minimum:** 8 screens, about 9–14 taps plus typing. Four decisions are real: language, place, method confirmation, and kept prayers.
- **What the minimum yields:** a working prayer Now screen. Adhan stays off (A7), and no habit, intake or task exists.
- **Owner-like setup (estimate):** 8 onboarding pages, plus 1 axiom editor screen (Work), plus 2 enrol screens (Quran, Gym), plus two 6-page editor runs (Metformin, water). That is about 23 screens and roughly 40–50 taps, wheel turns and typed fields.

### B2. Adding a medicine with a dose time (from Now)

Source: `item_editor.dart:390, 512-606`; `timing_step.dart`; `repeat_step.dart`; `kind_fields.dart`; SCR `editor-timing-en-light.png`.

| Step (screen) | Action | Taps |
|---|---|---|
| Now | "+" | 1 |
| 1 Kind | "Intake: medicine, supplements, water" + Next | 2 |
| 2 Name | pick preset "Medicine" (jumps on) — or type "Metformin" + Next | 1 (or typing + 1) |
| 3 "Does this have a time?" | "Yes, it has a time" + Next | 2 |
| 4 "When?" | "At a time" and "A clock time" preselected; turn hour wheel to 08; for a second dose "Add another time" + wheels | 1 Next + 1–4 wheel turns (+1) |
| 5 "How often?" | "Every day" preselected → Next | 1 |
| 6 Details | amount type; Critical (**on only for the preset; a typed name starts with Critical off**); lock-screen name (off) → Save | 1–2 |
| System | notification permission (first critical item); on Android an "Allow exact alarms" notice may follow (R04 R31, line 52) | 1–2 |

- **Total:** 6 editor screens; about 10–13 taps, 1–4 wheel turns, optional typing, and 1–2 system dialogs.
- **Concept gates:**
  - "Intake".
  - "Does this have a time?"
  - "At a time / Between two times / After an event".
  - "A clock time / Around an event".
  - "Critical" (hint: "Medicine rules: its own reminder and clear answers", ARB `criticalHint`).
- **Trap (evidence):** picking the preset names the item "Medicine". Typing the real name instead starts a blank intake, whose Critical default is off (`item_editor.dart:59-74, 124-145`; `preset_picker.dart:25-35`).

### B3. Adding a daily habit

| Route | Screens | Taps | Concept gates |
|---|---|---|---|
| **A. From the library:** Menu → Habits → tap one of 13 paths → enrol (smallest floor and first kept-prayer anchor preselected) → Save | 4 (Now, Menu, Library, Enrol) | 4–6 | path, "Start with" (floor), if-then "After Fajr, I will …" |
| **B. Custom via "+":** kind "A habit I am growing" → name/preset (20) → "Does this have a time?" (defaults Yes, "After" first kept prayer) → When? → How often? → details: "What kind of habit?" Worship/Life, amount type, unit, "Start with", night wird (worship), "Can come up during" → Save | 7 | 9–11 + typing | habit class, floor, anchor, night wird |

Sources: P04 lines 481–496; `kind_fields.dart:54-85, 143-152`; `item_editor.dart:56-74`.

### B4. Adding a one-off task (an errand)

| Step | Action | Taps |
|---|---|---|
| Now | "+" | 1 |
| 1 Kind | "A task to get done" + Next | 2 |
| 2 Name | type + Next | typing + 1 |
| 3 Time? | "No, any time" preselected → Next | 1 |
| 4 "When is it due?" | "Any time today / this week / this month" (today preselected) → Next | 1 |
| 5 "How often?" | "Once" preselected, date wheel today → Next | 1 |
| 6 Details | notes, place, "Done by a date" (none) → Save | 1 |
| **Then, to see it today** | Today's list → "Add a task for today" → choose it (or Menu → Tasks → pick) | 2–3 |

- **Total:** about 10–11 taps across 6 editor screens plus the pick.
- **Evidence for the extra pick step:**
  - The engine skips untimed task occurrences ("R50: tasks without a time join only as picks or on their deadline", `packages/engine/lib/src/now/now_queue.dart:205-206`).
  - Picks are capped at 3 (`now_queue.dart:299-340`; SPEC line 135).
  - So the period chosen in step 4 does not put a task on today's list. Only a pick or a deadline does.
- **Concept gates:** "Does this have a time?", the pick-3 rule, and deadline versus period.
- **A timed appointment instead:** step 3 is "Yes", step 4 is a clock time with an optional duration, and step 6 adds the reminder (6 choices). Saving triggers the notification prompt on first need.

### B5. Logging a prayer

- **During its window:** the prayer is the top card on Now. "Prayed" is 1 tap, or a swipe when the screen does not scroll (SCR `now-dhuhr-en-light.png`; R04 R11). There is no navigation, no decision and no concept gate.
- **Combining while staying:** "Prayed Asr with it" (1 tap; P04 line 263).
- **A past prayer (made up):** "See the whole day" → Previous day (×n) → "I prayed it": 2 + n taps (P04 line 356).
- **"Use prayers as anchors only":** the same gesture logs "acknowledged" (P04 line 262).

### B6. Marking yourself Excused, Sick or Travelling

- **Path:** Now → menu mark → "My state" → (optional planned-end wheel) → tap "Excused", "Sick", "On the road" or "Staying in a city". That is 3 taps on 3 screens (`state_screen.dart:269-316`; P04 line 527).
- **No reason is asked** (red line 10).
- **Optional:**
  - scope editing under "What this covers" (one toggle per item; a removal takes effect "from tomorrow", R04 R27);
  - the Excused Quran toggle.
- **Ending:** the same path, then tap again.
- **Concept gates:**
  - "My state".
  - On the road versus Staying, which changes combining and Jumu'ah (FIQH D2).
  - The 4-day rule line, "Staying more than four days: pray in full, without combining." (P04 line 521).
  - Scope.
- **Spec versus build:** the spec places the switch "from the Now screen's overflow or settings ... One tap" (SPEC line 270). The build puts it behind Menu → My state.

### B7. Starting a path

- **Path:** Menu → Habits → path → enrol → Save. Minimum 4 taps on 4 screens (route A of B3).
- **Decisions:** which path (13), floor (2–3), anchor (kept prayers, or any time).
- **Later prompts:**
  - step-up ("Ready for {floor}?": Yes, from today / Not now);
  - "Graduate", with the explanation "Kept steadily for weeks. Graduated, its cards stop and it stays on Today's list." (ARB `graduateWhy`).
- **Concept gates:** path, rung, step, floor, step-up and graduation.

### B8. Reviewing the day (muhasabah)

- **Path:** Menu → Muhasabah. 2 taps, read-only, 0 decisions (SCR `muhasabah-en-light.png`).
- **Optional reminder after Isha:** off by default (`notification_plan.dart:96`); switched on in the Settings root.
- **Concept gate:** the word "Muhasabah" is untranslated in the English UI (ARB `menuMuhasabah`).

### B9. (Extra, relevant to "prayer at the top") Turning on the adhan

- **Path:** Menu → Settings → Notifications → toggle each of 5 prayers → OS permission → on Android, "Allow exact alarms". That is about 9–10 taps on 3 screens (`notification_settings.dart:155-165, 140-153`).
- **Defaults:** off for every prayer (`notification_plan.dart:92,98`). Not offered in onboarding (R04 R30).

---

# C. Vocabulary load

**Note:** many spec terms are translated into plain words in the UI. The table separates what the user actually reads from what stays internal.

| Term (spec) | What the UI says | Where the user first meets it | Needed to proceed? |
|---|---|---|---|
| Axiom | "commitment", "A fixed commitment", "My commitments" (ARB `axiomTitle`, `menuCommitments`) | Onboarding page 5 "Do you work, study or go to school?" | No (skippable) |
| Intake | "Intake: medicine, supplements, water"; section "Intake" on Today's list | Onboarding page 7, or the "+" kind step | Yes, to add medicine or water |
| Critical | "Critical" + "Medicine rules: its own reminder and clear answers" | Editor details step for intake | Yes, for correct medicine behaviour |
| Anchor | Mostly "Around an event", "After an event", "After Fajr"; literally "anchors" in "Use prayers as anchors only — don't log them" and "Prayer times still anchor your items" (ARB `anchorsOnly`, `stateExcusedNote`) | Editor "When?" step | Yes, for any non-clock timing |
| Timing modes | "Does this have a time?", "At a time", "Between two times", "After an event", "A clock time", "Around an event" | Editor steps 3–4 | Yes, on every add |
| Repeat modes | "On days another item happens", "Monthly, on a Hijri date", "A number of times", "Every few days" | Editor step 5 | Yes (default works) |
| Today's list | "Today's list, 4 left" | Now, from the first day | No, but it is central |
| Pick (3 for today) | "Add a task for today", "Three for today", "For today / Still open / Coming up" | Today's list or the task list | Yes, for untimed tasks to appear (B4) |
| Floor | "Start with", "Each starts at its smallest size" (ARB `floorTitle`, `habitsHint`) | Onboarding page 6, the enrol screen | Yes (preselected) |
| Habit class | "What kind of habit?" Worship / Life | Custom habit details | Yes, for custom habits |
| Path | "Start a path", "Every rung of this path is reached" | Menu → Habits | Yes, to enrol |
| Rung / step | "{rung}, step {step} of {of}", "{rung} done" | Habit card subtitle, facts | No (read-only) |
| Step-up | "Ready for {floor}?" | Habit screen or Now offer, after week 1 | Decision prompt |
| Graduation | "Graduate", "Graduated: it lives on Today's list" | Habit screen offer (after ≥42 days) | Decision prompt |
| Reserve | "1 reserve left this Hijri month", "Reserves refill with the next Hijri month" | Habit screen | No (automatic) |
| Run / consistency | "Current run", "Longest run", "{done} of the last {span}" | Habit screen, stats | No |
| Night wird | "Night wird", "It can be made up the next morning, until Dhuhr" | Custom worship-habit details | Optional, but it decides make-up eligibility |
| Make-up | "Make up last night's {name}"; "I prayed it" | Now (the morning after); day view | No |
| State periods | "My state", "Excused", "Sick", "Travelling", "On the road", "Staying in a city", "What this covers", "Planned end, if any" | Menu → My state | Yes, to use grace for travel, illness or Excused |
| Digest | "Digests, after", "Up to three a day, each listing what's due next." | Settings → Notifications | No (default on) |
| Muhasabah | "Muhasabah" (untranslated in English) | Menu | No |
| Calm mode | "Calm mode" + explanatory note | Settings root | No |
| Wellbeing check | "Is Mizan helping you or pressuring you?" | End card, after ≥14 days (R04 R16) | Optional |
| Prayer fiqh terms | "chosen end" (Hanafi note), "2 rak'ahs", "Pray it now", Jumu'ah/Dhuhr, high-latitude rules, stay rule (Ibn Baz 4 days / no limit) | Prayer settings, prayer cards while travelling | Only to change defaults |
| Season / fresh start | The word "season" never appears in the UI (0 ARB strings); cards carry their own titles; "A fresh start" | Now, on the dates | No |
| Internal only | priority ladder, occurrence, eligible day, novelty window, Mizan day, coverage | Never shown | No |

**Count (evidence):** about 20 product-specific terms or term groups reach the screen. About 8 of them gate a choice the user must make to add or configure something: intake, Critical, the timing modes, anchors/events, the repeat modes, pick, floor and habit class. Path is a ninth for enrolment, and state is a tenth for grace.

---

# D. The old PRD and the earlier attempt

### D1. What the PRD tried (PRD, 2026-01-13)

- **Product:** an iOS daily planner where "prayer times are anchors — fixed, immovable blocks that automatically organize your day" (PRD line 78). Built with "Vibe Coding with Claude Code + DeepSeek API" (line 5).
- **Value proposition:**
  - prayer-first planning;
  - "No Guilt, Just Structure: Doesn't track if you prayed" (line 82);
  - AI smart rescheduling (line 83);
  - "Beautiful & Modern" (line 84).
- **Principles:**
  - "Simplicity: One thing done exceptionally well (daily planning)" (line 101).
  - Explicitly **not** "A prayer tracking app (no guilt metrics)" and **not** "A habit tracker" (lines 111–116).
- **Features (lines 159–179):**
  - prayer blocks from the Aladhan API with a 30-day cache (lines 224–231, 965);
  - a drag-and-drop timeline from Fajr to midnight on a 15-minute grid with collision detection (lines 268–277);
  - an inbox with 6 categories and durations (lines 307–316);
  - notifications 10 min before, at, and 5 min after each prayer, with permission asked in onboarding (lines 362–363);
  - nawafil scheduling as a Pro feature (lines 375–631);
  - Jumu'ah, Ramadan mode and Eid (Eid with "festive confetti animation throughout the day", line 578);
  - 5 themes (line 729).
- **Monetisation:**
  - Pro at $4.99 a month, $29.99 a year, or $69.99 lifetime (lines 1199–1203).
  - Pro gated recurring tasks, widgets, nawafil, calendar sync and adhan choices (lines 1188–1197).
  - The target was 5–10% conversion (line 90).
- **Success metrics:** "Session length: > 5 minutes", DAU/MAU above 30%, more than 10 tasks a week (lines 1558–1562).

### D2. What the points version added (EH, 2026-01-21)

EH turned the app into a "cinematic, gamified cosmic experience" (EH line 5). It added:
- "Mass" XP: +150 for a prayer in its window, +25 for a daily login (lines 87–95);
- multipliers, including a ×1.5 "Perfect Day";
- combos ("Gravitational Chaining", lines 111–122);
- a streak with a paid "Gravity Anchor" save (lines 134–136);
- 100 "Orbit" levels with cosmetic unlocks (lines 138–156);
- achievements, including prayer achievements and "Speed of Light: Complete 5 tasks in 5 minutes" (lines 158–195);
- 3 daily missions refreshing at Fajr (lines 197–219);
- random "Mystery bonus Mass" at the new moon (line 243);
- a purchasable "Dark Matter" currency (lines 246–272).

### D3. Evidence of failure, and its limits

- **Git (main):**
  - 21 commits from 2026-01-13 to 2026-01-21.
  - They include `725ac8f Beta Version - Testflight (MVP Complete)`, `feaa834 Prod Ready`, `5bf5358 Mizan AI V2 complete` and `b1ebd96 Enhanced AI Capabilities`.
  - So the PRD app, with an AI chat (EH line 50 lists "Mizan AI Chat" as an existing Pro feature), reached TestFlight.
- **Git (`origin/feature/event-horizon`):**
  - 48 commits on 2026-01-21/22, including "add ProgressionService for Mass/Orbit/Velocity/Combo", "add AchievementService", "add MissionService".
  - **Never merged.**
  - No commits on any branch between 2026-01-22 and the reboot (2026-12).
- **Stated diagnosis:**
  - SPEC line 19: content must last "all year, not three objectives finished in a week".
  - SPEC line 80: "the old app's 40k-line sprawl".
  - SPEC line 53 anti-goal: "Points, XP, coins ... — the failed `event-horizon` model".
  - REPORT line 25: each of the four mechanics "breaks a specific, documented rule ... **No usage logs from that attempt survive, so this diagnosis is inferred from the literature rather than measured.**"
  - NOTES-PRS line 259: "The previous attempt was all arcs ... so it was consumed in a week" (inference).
- **Limits:** there are no usage numbers, reviews or retention figures for either version. "Failed" is the owner's and the documents' label (BRIEF line 51). The mechanism is inferred.

### D4. Kept, changed and dropped by the reboot

| Idea | PRD/EH | Reboot | Source |
|---|---|---|---|
| Prayer as the day's structure | Core (PRD 78) | **Kept and deepened:** windows, not blocks; Now leads with prayer | SPEC §6.4 |
| "Doesn't track if you prayed" | Core (PRD 82) | **Reversed:** prayer logging is on by default and private; a setting turns it off | SPEC line 200 |
| "Not a habit tracker" | PRD 115 | **Reversed:** habits, paths and grace are central | SPEC §6.7–6.9 |
| "Simplicity: one thing done well" | PRD 101 | **Reversed in scope:** one model for the whole life | SPEC line 17 |
| Drag-and-drop timeline, 15-min grid, collision blocking | P0 (PRD 268–277) | **Changed:** read-mostly day view with long-press move; conflicts shown, not blocked | SPEC §6.3, line 306 |
| Inbox + categories | P0 (PRD 281–316) | **Changed:** task list + pick 3; no categories | SPEC §6.12 |
| Prayer API + cache | PRD 965 | **Changed:** offline `adhan_dart` | SPEC §5 |
| Prayer notifications before/at/after | PRD 363 | **Changed:** adhan per prayer, off by default; no pre/post alerts | SPEC §6.14; `notification_plan.dart:92` |
| Permission in onboarding | PRD 1415 | **Dropped:** first need only | SPEC line 325 |
| Nawafil (Pro) | PRD 375 | **Kept, free:** as habits/paths (rawatib, Duha, Qiyam) | SPEC line 206, §6.8 |
| Jumu'ah, Ramadan, Eid | PRD 497–579 | **Kept and expanded** into 21 season cards with fiqh guards; Eid confetti dropped | SPEC §6.11 |
| Travel mode, qasr | PRD 1643–1653 | **Kept:** Travelling state with two modes | SPEC §6.9.1; FIQH D2–D3 |
| Mosque vs home, Qibla, Siri | PRD 1655–1690 | **Dropped** (not in the spec) | — |
| Widgets (Pro) | PRD 175 | **Kept, free:** 3 widgets | SPEC §6.15 |
| 5 themes | PRD 729 | **Dropped** | SPEC line 359 |
| AI rescheduling, AI chat | PRD 83, 973; git `5bf5358` | **Dropped** | SPEC line 21 |
| Pro / paywall | PRD 1168–1298 | **Deferred**; grace and worship never paid | SPEC line 45, red line 7 |
| Calendar sync, cloud sync | PRD 171, 179 | **Deferred** to M3; cloud sync dropped (local only) | SPEC lines 43, 46 |
| Week view | PRD 176 | **Not built** | — |
| XP, currency, combos, achievements, missions | EH 76–272 | **Banned** (red line 2) | SPEC §9 |
| Session length > 5 min as success | PRD 1560 | **Inverted:** short sessions and graduation are the win | REPORT line 15; SPEC line 236 |

---

# E. Known gaps and owed items (from handoff, plan and release docs)

**Platform**
- **iOS widgets (P06 Task 13) are not built.** Planned for iOS 17+, small and medium only, with no lock-screen widget (P06 lines 689–720; HANDOFF line 8).
- **The iOS platform pass (P06 Task 14) is not done** (P06 lines 722–740). It covers:
  - the background replan (iOS gets none until then; R06 R18, line 53);
  - Time Sensitive and App Groups capabilities;
  - `PrivacyInfo.xcprivacy`;
  - the `ar.lproj/InfoPlist.strings` check;
  - the iCloud backup check;
  - the simulator smoke test;
  - a VoiceOver pass.
- iOS has never run the real app. APPREV lines 40–42 list the hand-edited Xcode files and a possible `NSPhotoLibraryUsageDescription`.

**Device sign-off still owed** (R06 lines 75–79; CHECKLIST line 43)
- a TalkBack audio walk and VoiceOver;
- battery steps on Samsung, Xiaomi, Huawei, OnePlus and vivo phones;
- a re-run of the device-location drill;
- cold start on a real phone (2096 ms median on the emulator; R06 line 30).

**Owner decisions open**
- Cloud backup on Android 7–11 (R06 lines 23–27; CHECKLIST line 9).
- Adhan recordings: none has a licence, so the system sound ships (R06 R6; CHECKLIST line 26).

**Reviews before any public release** (SPEC §8 line 450; CHECKLIST lines 20–26)
- scholar review of all `x-review: scholar` content and of the state and muhasabah copy;
- native-Arabic review;
- verification of the hadith wording;
- the open fiqh question on how long the disliked time before Dhuhr lasts (FIQH lines 26–28; R05 line 29).

**Known product bugs and parked items**
- N2: the muhasabah thanks a Friday make-up as "Jumu'ah" (R06 lines 57–60).
- The Day screen never says Jumu'ah, while Now and the widget do (R06 line 60).
- Deferred copy and wording bugs:
  - "1 of the last 1 month" for a monthly intake (R06 line 110);
  - "1 visits" pluralisation (R05 line 52);
  - a new user's "of the last N" reads below 28 until history exists (R04 line 64; visible in SCR `stats-en-light.png`, "6 of the last 13 days").
- The adhan sound row shows a raw id (R06 line 111).

**Design debt handed to Claude Design**
- Widget buttons are 40 and 36 dp, under 48.
- The sun band's ticks are 19–22 dp.
- The open Today's list needs a scroll to reach "Show less" on a 375×812 screen (R06 lines 80–83).
- From R04 lines 80–84: Arabic sign placement, dark-mode selection borders, plain-link line actions, and no iOS edge-swipe back.
- The whole visual layer is a placeholder: "they are not polished: the visual design goes to Claude Design next, and it may change completely" (APPREV line 3; R04 R20, line 12).

**Milestones not started**
- M2: Watch and Live Activities.
- M3: integrations.
- Later: Pro, partner check-ins (SPEC §8 lines 451–453).
- Location-based travel suggestion is "later" (SPEC line 278).

**Process note**
- The owner asked Claude to answer the prototype review itself ("Every answer below is Claude's and can be overruled", PROTOREV line 5).
- So the first owner-run reaction to the built depth is the one quoted in BRIEF line 13.

---

# F. Observations (JUDGMENT, not evidence)

Everything in this section is the auditor's judgment, built on the evidence above. It is not a recommendation; the verdict belongs to the analyst's deliverable.

### F1. Depth that directly serves the core promise ("what do I do now?", prayer at the top, survives lapses)

- **Now + priority ladder + end card (A4, A5).** This is the product's clearest idea. It has almost no user-facing options, and its complexity sits in the engine where users never see it. Taking it to one action per screen is already done.
- **Prayer windows, made-up prayers and the neutral "Pray it now" (A7 on Now).** These deliver "prayer at the top" with one button. The fiqh depth is invisible unless the user opens Prayer settings.
- **Critical intake (A9, critical part).** These are fixed rules, low effort and high stakes, and well grounded (REPORT lines 107–109). It is part of the owner's daily use (SPEC line 26).
- **Automatic grace: welcome back, reserves, make-up (A12, layers 2–4).** These are the strongest evidence-backed lapse features (REPORT lines 64–68), and they need no setup. Their cost is engineering and rulings, not user effort.
- **Today's list (A5).** It is the mechanism that keeps anytime items from flooding Now (red line 9). The concept must be learned, but it is learned by seeing it.
- **Widgets (A18).** Zero settings, and they extend "what now" to the home screen.

### F2. Depth that leaks into the default path (where most friction is)

- **The 6-page item editor (A1–A3) is the single biggest source of friction.**
  - Every item, from water to a one-off errand to a medicine, passes through kind → name → "Does this have a time?" → timing → repeat → details (B2, B4).
  - The full timing model is a few taps from the start: 3 modes, clock or event, 11+ anchors, 73 offsets, multiple times. So is the full repeat model (8 modes).
  - The owner's own "Does this have a time?" question (SPEC line 105) is a good first gate. The pages after it expose engine-level generality that most items never use.
  - The brief warns that this model is the most expensive thing to change (BRIEF line 96). The UI presenting it, though, is separable from the model.
- **Onboarding's optional pages open the full editors** (A19 → A8 and the item editor). The minimum is light (8 pages, about 9 taps). The "set up my real day" path is about 23 screens.

### F3. Hidden-behaviour traps (depth that surprises)

- **An untimed task does not appear today** unless picked or given a deadline, even when "Any time today" was chosen (B4; `now_queue.dart:205-206`). The editor asks a question whose answer has no effect for tasks.
- **A medicine typed by name starts with Critical off;** only the preset turns it on (B2). The safety-relevant switch depends on which entry path was used.
- **Adhan is off by default and never offered in onboarding** (B9). For an app whose thesis is "prayer at the top", the first day has no prayer alert unless the user finds Settings → Notifications.
- **Season cards (21) arrive with no setup and no off switch** (A14). That fits the year-round content goal, but it is the one place where the app adds cards the user never asked for. The "replace, not stack" rule mitigates it (SPEC line 299).

### F4. Depth that mainly serves edge cases or a minority

- **Axiom fine-tuning:** travel buffers, per-prayer break lengths, fixed break times, multi-block days, exception periods, and "Can come up during" on every item (A8, A1). This is valuable to a shift worker or the owner; for most users "Work, Sun–Thu, 7–4" is enough.
- **Repeat modes beyond daily, weekdays, X per week and once:** "every few days", "monthly on a date", "monthly on a Hijri date" and "on days another item happens" (A3). The Hijri and linked modes exist mainly for presets and the owner's "protein shake on gym days".
- **Prayer settings beyond method and Asr:**
  - 4 high-latitude rules;
  - 5 per-prayer minute offsets;
  - the stay rule (Ibn Baz / Ibn Uthaymeen);
  - week start;
  - anchors-only mode;
  - Quran while Excused (A7).
  These are correct and required by the fiqh rules, and they are already tucked into a sub-page.
- **State scope editing and the two travel modes** (A12). They are correct per FIQH D2–D3, but scope toggles per item and "from tomorrow" semantics are expert-level.
- **Path machinery beyond "pick a path, start small":** step-ups, graduation, head start, the novelty window, pace lines, and rung/step framing (A11). It is grounded in research but adds about 6 concepts; most of it appears only weeks in.
- **Stats breadth:** axiom hours, appointment-kept counts, season recaps, wellbeing history (A16). These are for "data enthusiasts" (SPEC line 25), and are already a second layer.

### F5. Where the build already manages depth well (relevant to "layer vs cut")

- **Progressive disclosure already exists in structure.** Now shows 1–3 actions. Seven destinations sit behind one menu (`menu_screen.dart:25-37`). Stats and muhasabah are second-layer. Prayer fiqh lives in a sub-page. Grace is mostly automatic. Paths delay offers by 7+ days (P06 Task 1).
- **The pattern is "visible on Now is simple; configuration is deep".** The exception is the item editor, which is the main door into the product and exposes the configuration depth at the door.
- **Calm mode and "Just mark done, no numbers"** already let a user turn off the gamified layer per app and per habit.

### F6. Cost and evidence notes the analyst may weigh

- **The owner's own day uses almost every kind and mode.** Work (axiom), Metformin (critical intake), water and creatine (intake), a doctor (timed task), errands (picks), Quran, gym and Qiyam (habits on paths) all appear in the sample screens (APPREV line 46; SCR `day-en-light`, `list-open-en-light`). Depth that looks like an edge case for a new user is user zero's ordinary day. The question is less "is it used" than "must every user meet it".
- **The grace system is research-grounded, but the four-layer combination is untested** (SPEC line 262; REPORT lines 76, 140). The step-up rule, reserve count and graduation thresholds are flagged as untested defaults (SPEC lines 236, 476). There are no users to measure them on (BRIEF line 64).
- **The amount of rule-making is a complexity signal.** 147 ruling rows and 9 fiqh decisions were needed to pin down interactions between kinds, timing, grace, states, seasons and prayer. Much of it concerns state periods × prayers × seasons × stats (R04 R15, R17, R27, R32; R06 R15; R05 R10, R17). Each feature kept multiplies these interactions.
- **The earlier attempt's documented failure mode** was reward mechanics and exhausted arcs (D3), not depth of planning features. The PRD's stated principle, "One thing done exceptionally well" (PRD line 101), is the opposite pole from the reboot's "one model for the whole life" (SPEC line 17). Neither pole has usage data behind it.

### F7. A tiering the analyst could test (judgment)

| Tier | Features | Why here |
|---|---|---|
| **Core, simple on screen** | Now + ladder + end card; prayer cards and windows; critical dose card; Today's list; automatic grace (welcome back, reserves, make-up); widgets | They carry the promise; their complexity is internal |
| **Valuable depth, needs a gentler door** | Item editor (kind/timing/repeat), habits + paths (pick → start small), tasks + picks, axioms (basic hours), notifications (adhan on day 1), onboarding | Real value, but they currently expose the full model at entry |
| **Edge-case or expert depth** | Advanced repeat modes, anchor offsets and multi-time, axiom buffers/breaks/exception periods, prayer fine-tuning, state scope editing, step-up/graduation mechanics, extended stats | Correct and grounded, but used by few, or only after weeks |
| **Automatic content** | Seasons (21 cards), fresh-start, monthly recap | Zero setup; risk is noise, not friction; no off switch today |
