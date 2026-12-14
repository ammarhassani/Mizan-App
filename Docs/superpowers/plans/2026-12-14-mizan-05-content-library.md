# Mizan 05 — Content Library Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** All of Mizan's bundled content, in Arabic and English, sourced and validated. It covers:
- the starter path library;
- every season card;
- the intake, habit and task presets;
- notification wording rotations, fact templates and the custom-path copy.

**Architecture:**
- **Data:** content is JSON under `assets/content/{paths,seasons,presets,copy}/`, parsed by strict engine parsers. The engine stays file-free, and the app's `ContentBundle` loads the files.
- **Validation:** one engine test validates every file: both languages, the review markers, Sunnah ceilings, and references.
- **Sources:** a sources ledger in `Docs/fiqh/` records the allowed-scholar basis of every worship item, and a test ties each worship reference to it.

**Tech Stack:** Dart (`mizan_engine`), JSON content, Flutter `ContentBundle` (`lib/app/day_context_loader.dart`).

**Spec:** `Docs/superpowers/specs/2026-12-14-mizan-reboot-design.md` (§6.8, §6.11, §6.19, §7.5).

**Read with:**
- `Docs/fiqh/2026-12-14-decisions.md` (D1–D9);
- `Docs/fiqh/2026-12-14-season-content-check.md`;
- the plan 01 rulings R30–R40 and R89 (the path and season schemas).

**Depends on:** plan 01 (engine and parsers). Run this plan **before plan 04**, whose editor, reward moment and notifications read this content.

## Global Constraints

- **Fiqh sources (owner's rule):** every ruling, grading and worship wording is sourced only from:
  - Sheikh Ibn Baz (binbaz.org.sa);
  - Sheikh Ibn Uthaymeen (binothaimeen.net, or `old.binothaimeen.net` for full pages);
  - the Permanent Committee / Council of Senior Scholars (alifta.gov.sa).

  Hadith *numbers* may be checked on sunnah.com, naming the edition. If the allowed sources say nothing on a practice, it is left out. The gap is never filled from elsewhere.
- **Worship ceilings:** content never exceeds the Sunnah ceilings:
  - no khatma under 3 days (Abu Dawud 1394);
  - no fasting beyond Dawud's alternate days (Bukhari 1131, 1977);
  - no perpetual fasting;
  - no voluntary prayer suggested in a disliked time (Bukhari 586, Muslim 831; `PrayerDay.dislikedTimes`).
- **No promises:** content never states a reward in the app's own voice, promises acceptance, or counts hasanat. Virtues are quoted, with the Prophet's ﷺ own hopeful wording where one exists (red line 3).
- **Review markers:** every entry has `title` (and `body` when present) in both `en` and `ar`, plus a top-level or per-card `"x-review"` list:
  - worship content: `["scholar", "native-arabic"]`;
  - everything else: `["native-arabic"]`.
- **No shame copy:** no shame, guilt, lateness or loss copy in any language: no "late", "overdue", "missed out", "don't break", "streak at risk" (red line 6).
- **Season files stay in sync:** `assets/content/seasons/*.json` stays byte-identical to `prototype/assets/content/seasons/*.json`, which the existing content test enforces.
- **Commits:** commit after every task. The message ends with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Stage only the task's files.

## Review Focus

1. **A worship card on a forbidden day.** No path, season or preset content can produce a fast prompt on Eid, the days of Tashriq, or a lone Friday, or a voluntary-prayer suggestion inside a disliked time. Task 2 builds a year-check helper. Task 4 (seasons) and Task 5 (habit presets, including `fast`-tagged habits) run it over Hijri years 1448–1449 in Riyadh.
2. **An Arabic string missing or still marked English.** Every title and body has non-empty `ar` and `en`, and the Arabic is written in Arabic script. Task 1's validator pins this by requiring at least one Arabic-letter code point in every `ar` value.
3. **A reference with no allowed-scholar basis.** Every reference in worship content appears in the sources ledger with a URL. Task 1's validator pins this.
4. **A preset that fails `Item.validate()`.** Every preset builds a valid `Item` for its kind (for example, a measure without a unit). Task 5 pins this.
5. **A copy rotation that breaks placeholders.** Every variant of a template has exactly the template's placeholders, in both languages. Task 6 pins this.

---

## File Structure

```
packages/engine/lib/src/content/presets.dart      # PresetPack, IntakePreset, HabitPreset, TaskPreset
packages/engine/lib/src/content/copy_pack.dart    # CopyPack: rotations, facts, custom-path copy, season extras
packages/engine/lib/src/seasons/khatma_plan.dart  # Ramadan khatma plan sized to the floor
assets/content/paths/*.json      # one path per file (filename == id)
assets/content/seasons/*.json    # weekly / monthly / annual card arrays
assets/content/presets/{intake,habits,tasks}.json
assets/content/copy/{notifications,facts,paths,seasons}.json
Docs/fiqh/content-sources.md     # ledger: every worship reference → allowed-scholar source
lib/app/day_context_loader.dart  # ContentBundle gains presets + copy
```

---

### Task 1: Preset and copy schemas, loader, and the content validator

**Files:**
- Create: `packages/engine/lib/src/content/{presets,copy_pack}.dart`, `Docs/fiqh/content-sources.md` (with a header and the existing seed rows)
- Modify:
  - `packages/engine/lib/mizan_engine.dart`, `test/api_surface_test.dart`, `test/content/content_files_test.dart`
  - `lib/app/day_context_loader.dart` (`ContentBundle.presets`, `ContentBundle.copy`)
- Test: `packages/engine/test/content/presets_test.dart`, `copy_pack_test.dart`, and the extended `content_files_test.dart`; `test/app/content_bundle_test.dart`

**Interfaces:**
- **Produces:**
  - `class IntakePreset { String id; Map<String,String> title; AmountType amountType; String? unit; double? target; List<double> quickAdds; bool critical; AnytimePeriod? period; List<Timing>? timings; Set<String> tags; }`
  - `class HabitPreset { String id; Map<String,String> title; HabitClass habitClass; String unit; List<double> floors; AnchorRef? suggestedAnchor; String? pathId; Set<String> tags; }`
  - `class TaskPreset { String id; Map<String,String> title; bool timed; Duration? duration; Duration? reminderLead; }`
  - `class PresetPack { List<IntakePreset> intake; List<HabitPreset> habits; List<TaskPreset> tasks; static PresetPack fromJson(Map<String,Object?> intake, Map<String,Object?> habits, Map<String,Object?> tasks); List<String> validate(); Item toItem(String presetId, {required String id, required CivilDate startDate}); }`
  - `class CopyPack { Map<String, List<Map<String,String>>> rotations; Map<String, Map<String,String>> facts; Map<String,String> customRung; Map<String,String> customStep; Map<String,String> scholarsDiffer; Map<String,String> freshStart; static CopyPack fromJson(Map<String, Map<String,Object?>> files); List<String> validate(); Map<String,String> rotation(String templateId, CivilDate day); }`
    - `rotations` maps a notification `templateId` to its variants, each `{en, ar}`.
    - `rotation(templateId, day)` picks variant `(day.daysSince(2000-01-01)) % n`: deterministic, changing daily, and timing never varies (spec §6.14).
  - `ContentBundle { SeasonPack seasons; Map<String,PathDef> paths; PresetPack presets; CopyPack copy; }`
  - Parsers are strict, like the path and season parsers. Unknown keys throw a `FormatException`, and `x-review` is allowed and dropped.

- [ ] **Step 1: Write the failing tests.**
  - **Round trip:** a minimal intake, habit and task preset each parse. `toItem` gives an `Item` whose `validate()` is empty.
  - **Strictness:** an unknown key throws.
  - **Rotation:** `CopyPack.rotation('digest', d)` and the same `d` give the same variant. Consecutive days with 3 variants cycle through all 3.
  - **Validator** (extend `content_files_test.dart`), for every file in `assets/content/**`:
    - every `title` and `body` has non-empty `en` and `ar`, and each `ar` contains at least one Arabic letter (U+0600–U+06FF);
    - every entry or file carries an `x-review` list including `native-arabic`;
    - worship content (path `habitClass` `worshipVoluntary`; every season card; presets tagged `prayer`, `fast` or `quran`) also includes `scholar`;
    - every reference string in worship content appears in a row of `Docs/fiqh/content-sources.md` that holds an `https://` URL to binbaz.org.sa, binothaimeen.net or alifta.gov.sa;
    - no `en` or `ar` text matches the shame list (`late`, `overdue`, `missed out`, `don't break`, `at risk`, `متأخر`, `فاتك`, `لا تقطع`, …).
  - **Loader:** `ContentBundle.load` reads presets and copy, and `content_bundle_test.dart` asserts that they load.
- [ ] **Step 2: Run** `cd packages/engine && dart test`, and `flutter test test/app/content_bundle_test.dart`. Expected: FAIL.
- [ ] **Step 3: Implement.**
  - Seed `content-sources.md` with the existing seed references and the URLs already found in `Docs/fiqh/2026-12-14-season-content-check.md` and `2026-12-14-rulings-check.md`.
  - Add `["scholar","native-arabic"]` or `["native-arabic"]` to the existing path and season files. Keep the prototype seasons byte-identical.
- [ ] **Step 4: Run** both. Expected: PASS.
- [ ] **Step 5: Commit** `feat(content): preset and copy packs, strict validator, sources ledger`

---

### Task 2: Worship path library

**Files:**
- Create: `assets/content/paths/{qiyam,rawatib,duha,adhkar_morning,adhkar_evening,tasbih_after_prayer,fast_mon_thu,ayyam_al_beed_path}.json`
- Modify: `assets/content/paths/quran_wird.json` (x-review only), `Docs/fiqh/content-sources.md`
- Test: `packages/engine/test/content/worship_paths_test.dart`

**Interfaces:**
- **Consumes:** `PathDef` schema (plan 01 R30–R34), `PathCeilings`, `PrayerDay.dislikedTimes`.
- **Produces:** 8 new worship paths. For each one the spec fixes, plus the sourcing work:

| id | Unit and rungs | Reference | Ceiling |
|---|---|---|---|
| `qiyam` | rak'ahs/verses: 2 rak'ahs → 10 verses → 100 verses → 1,000 verses | Abu Dawud 1398 | — |
| `rawatib` | rak'ahs per day, building toward 12 | Muslim 728 | max 12 a day |
| `duha` | rak'ahs, from 2 | Muslim 720 | — |
| `adhkar_morning`, `adhkar_evening` | sessions | — | — |
| `tasbih_after_prayer` | prayers followed by 33/33/34 | Muslim 597 | — |
| `fast_mon_thu` | fasts per month | Tirmidhi 747 | `maxUnitsPer: 1`, `perDays: 2` (never past Dawud's alternate days) |
| `ayyam_al_beed_path` | fasts per Hijri month (3) | Tirmidhi 761 | — |

The adhkar references come from the allowed sources.

Every path has 2–3 floors with the smallest first, quarter steps or the rule-fixed steps, and en/ar titles for the path, every rung and every step.

- [ ] **Step 1: Write the failing tests.**
  - **Valid paths:** each new file parses, `validate()` is empty, and the filename equals the id.
  - **Fast ceiling:** `fast_mon_thu` cannot be set past alternate days (`PathCeilings.allows` is false for a daily floor).
  - **Rawatib ceiling:** `rawatib` floors never exceed 12.
  - **Year-check helper:** create `test/content/year_check.dart`, which walks every day of Hijri years 1448–1449 in Riyadh (Umm al-Qura) for a list of items. It asserts:
    - no occurrence of a voluntary-prayer item starts inside `PrayerDay.dislikedTimes`;
    - no occurrence of a `fast`-tagged item falls on a day where `fastForbidden` is true.

    Tasks 4 and 5 use it.
- [ ] **Step 2: Run** `dart test test/content`. Expected: FAIL.
- [ ] **Step 3: Write the content.**
  - Find each reference and its ruling in the allowed sources. Record one ledger row per reference: reference, the practice, scholar, URL, and the key Arabic sentence.
  - Use the old Swift app's nawafil timing as a starting point for rak'ah counts and the Duha window: `git show swift-final:MizanApp/Resources/Configuration/NawafilConfig.json`. Keep only what the allowed sources support.
- [ ] **Step 4: Run.** Expected: PASS.
- [ ] **Step 5: Commit** `feat(content): worship path library with sources`

---

### Task 3: Life paths and the custom-path copy

**Files:**
- Create: `assets/content/paths/{walking_steps,reading_pages,sleep_bedtime}.json`, `assets/content/copy/paths.json`
- Test: `packages/engine/test/content/life_paths_test.dart`

**Interfaces:**
- **Consumes:** `generateCustomPath` (empty titles), `CopyPack.customRung` and `customStep`.
- **Produces:**
  - Life paths:
    - `walking_steps`: unit `steps`, daily, frequency rungs;
    - `reading_pages`: unit `pages`, cumulative;
    - `sleep_bedtime`: unit `nights`, "in bed by the chosen time after Isha", frequency.
  - Custom-path copy templates `{rung, step}` in en/ar with placeholders `{target}`, `{unit}`, `{period}`.

- [ ] **Step 1: Write the failing tests.**
  - **Valid paths:** each life path validates, and `habitClass` is `life`.
  - **Custom-path copy:** formatting a `generateCustomPath(... cadence: NaturalUnit.week)` path's rungs with `customRung` gives non-empty en and ar titles, with no leftover `{`.
  - **Copy scan:** no shame words in the copy.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Write** the content.
- [ ] **Step 4: Run.** Expected: PASS.
- [ ] **Step 5: Commit** `feat(content): life paths and custom-path copy`

---

### Task 4: The complete season calendar

**Files:**
- Modify: `assets/content/seasons/{weekly,monthly,annual}.json` and the prototype copies, `Docs/fiqh/content-sources.md`
- Create: `packages/engine/lib/src/seasons/khatma_plan.dart`, `assets/content/copy/seasons.json`
- Test: `packages/engine/test/seasons/khatma_plan_test.dart`, `test/content/season_calendar_test.dart`

**Interfaces:**
- **Consumes:** `SeasonCardDef` schema (`untilMaghrib`, `night`, `isFast`, `scholarsDiffer`, `maxCompletionsInWindow`, `body`); guards `fastForbidden` and `shabanGuarded`; decisions D4–D7.
- **Produces:**
  - New cards:
    - weekly: `jumuah` (Friday, from Fajr until Maghrib, not a fast), `salawat_friday`;
    - monthly: `monthly_recap` (Hijri day 1, informational);
    - annual: `taraweeh` (Ramadan nights), `ramadan_khatma`, `eid` (1 Shawwal and 10 Dhul Hijjah, not fasts).
  - The existing cards stay as D6/D7 corrected them.
  - `CopyPack.scholarsDiffer` and `CopyPack.freshStart` (`{en, ar}`).
  - `KhatmaPlan({required double pagesPerDay, required bool stretch})` and `KhatmaPlan khatmaPlan({required int pagesRead, required int daysLeft, required double floor})`:
    - `pagesPerDay = ceil((604 − pagesRead) / daysLeft)`, at most 201 (the quran_wird ceiling);
    - `stretch = pagesPerDay > 4 × floor`. The card then also offers "Keep your {floor} pages a day", sizing the plan to the user's floor without pressure.

- [ ] **Step 1: Write the failing tests.**
  - **`khatmaPlan`:**
    - `(0, 30, 20)` gives 21 pages and `stretch` false;
    - `(0, 30, 2)` gives 21 and `stretch` true;
    - `(600, 2, 1)` gives 2;
    - it never exceeds 201.
  - **Calendar** (Review Focus 1): for every day of Hijri years 1448 and 1449 in Riyadh, `seasonCardsFor` produces:
    - no fast card when `fastForbidden`;
    - no lone-Friday fast;
    - Kahf only from Friday Fajr to Friday Maghrib;
    - from 16 Sha'ban, the Monday/Thursday fasts only for a user with the history (D5);
    - one fast card per day at most;
    - the `jumuah` card only on Fridays;
    - `taraweeh` only on Ramadan nights;
    - `eid` exactly on 1 Shawwal and 10 Dhul Hijjah.
  - **Fresh start:** `freshStart` copy exists in en/ar.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Write the content and `khatmaPlan`.** Source every new card in the ledger. Copy the season files to `prototype/assets/content/seasons/` byte for byte.
- [ ] **Step 4: Run** `dart test` and `cd prototype && flutter test` (the prototype reads the same seasons). Expected: PASS.
- [ ] **Step 5: Commit** `feat(content): complete season calendar and Ramadan khatma plan`

---

### Task 5: Presets — intake, habits, tasks, Ramadan anchors

**Files:**
- Create: `assets/content/presets/{intake,habits,tasks}.json`
- Test: `packages/engine/test/content/presets_files_test.dart`

**Interfaces:**
- **Consumes:** Task 1's `PresetPack`.
- **Produces:**
  - **Intake:**
    - water: measure, ml, target 3000, quick-adds 250/500;
    - at least 15 common supplements: creatine, vitamin D (IU), omega-3, magnesium, protein shake, iron, zinc, vitamin C, B12, multivitamin, collagen, probiotic, calcium, folic acid, electrolytes. Each has its unit and `critical: false`;
    - a generic medicine with `critical: true`, plus medicine units (`pill`, `ml`, `mg`, `drop`, `puff`, `injection`).
  - **Habits:**
    - one preset per path, with `pathId`;
    - nawafil presets with timings anchored to prayers (Duha `sunrise+15m → Dhuhr−10m`; the rawatib around their prayers);
    - suhoor (`AnchorOffsetRef(PrayerStartAnchor(fajr), −30 min)`) and iftar (`PrayerStartAnchor(maghrib)`), tagged `fast`.
  - **Tasks:** at least 12 common errands and appointment types (doctor, dentist, bank, passport renewal, car service, groceries, bills, …), with sensible `timed`, duration and reminder lead.

- [ ] **Step 1: Write the failing tests.**
  - **Valid items** (Review Focus 4): every preset's `toItem(...)` validates. Every measure intake has a unit, and only intake presets may be `critical`.
  - **Medicine default:** the generic medicine is critical and the supplements are not.
  - **Year check** (Review Focus 1): the nawafil and fasting habit presets, built with `toItem`, pass Task 2's year check.
    - A `fast_mon_thu` habit (weekdays Mon/Thu) must produce no occurrence on an Eid or Tashriq day that falls on a Monday or Thursday.
    - It must produce none from 16 Sha'ban for a user without that fasting history (D5).
  - **Arabic:** every preset title has Arabic.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Write the content.** If the year check shows that the engine applies `fastForbidden` and `shabanGuarded` to season cards but not to `fast`-tagged habits, add the guard to `isDueOn` in `packages/engine/lib/src/schedule/repeat_eval.dart`, test-first.
- [ ] **Step 4: Run.** Expected: PASS.
- [ ] **Step 5: Commit** `feat(content): intake, habit and task presets`

---

### Task 6: Notification rotations and fact templates

**Files:**
- Create: `assets/content/copy/{notifications,facts}.json`
- Test: `packages/engine/test/content/copy_files_test.dart`

**Interfaces:**
- **Consumes:**
  - the notification `templateId`s from `notification_plan.dart`: `reminder.named`, `reminder.generic`, `task.upcoming`, `adhan`, `digest`, `axiom.start`, plus `muhasabah` (plan 04 Task 1);
  - the fact `templateId`s from `reward_facts.dart`: `rungDone`, `stepReached`, `bestRun`, `countSinceRamadan`, `countSinceMonth`.
- **Produces:**
  - At least 3 variants per notification template, in en and ar, with placeholders:
    - `{name}` (`reminder.named`, `task.upcoming`, `axiom.start`);
    - `{prayer}` (`adhan`);
    - `{count}` and `{names}` (`digest`).
  - One en/ar text per fact, with `{rung}`, `{step}`, `{of}`, `{run}` and `{n}`.
  - Worship facts credit Allah's enabling, with no self-praise (spec §6.10).

- [ ] **Step 1: Write the failing tests.**
  - **Coverage:** every engine `templateId` has a rotation or fact entry.
  - **Placeholders** (Review Focus 5): every variant's placeholder set equals its template's, in both languages.
  - **Lock-screen privacy:** `reminder.generic` variants never contain `{name}` (red line 4).
  - **Copy scan:** no shame words and no promise words ("accepted", "تقبل", "hasanat", "حسنات").
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Write** the content. Use the old app's notification templates as a tone reference only: `git show swift-final:MizanApp/Resources/Configuration/NotificationConfig.json`.
- [ ] **Step 4: Run** `dart test`, then the full verification:
  - `cd packages/engine && dart analyze && dart test`
  - `flutter analyze && flutter test`
  - `cd prototype && flutter test`

  Expected: all PASS.
- [ ] **Step 5: Commit** `feat(content): notification rotations and fact templates`, then push with `git push origin reboot --follow-tags`.
