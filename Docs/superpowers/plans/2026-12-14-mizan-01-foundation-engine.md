# Mizan 01 — Foundation & Engine Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the Swift app with a Flutter workspace and build `mizan_engine`, the pure-Dart engine that turns item definitions + an append-only event log into prayer windows, the Now queue, grace, path progress, seasons, stats and a notification plan.

**Architecture:** Dart pub workspace at the repo root: the Flutter app (`/`, package `mizan`), the engine (`packages/engine`, package `mizan_engine`, no Flutter imports) and later a prototype (`prototype/`). The engine is deterministic: every function takes a clock instant, settings, item histories and events as inputs. Content (paths, seasons) is JSON under `assets/content/`, parsed and validated by the engine.

**Tech Stack:** Flutter 3.47.x / Dart 3.13.x, `adhan_dart ^2.0.2`, `hijri ^3.0.1`, `timezone ^0.11.2`, `test`, `lints`.

**Spec:** `Docs/superpowers/specs/2026-12-14-mizan-reboot-design.md` (read §6–§7 before starting; section numbers below refer to it).

## Global Constraints

- Engine (`packages/engine`) must never import `package:flutter/*`. `dart test` in `packages/engine` must pass on its own.
- Engine is deterministic: no `DateTime.now()`, no randomness, no I/O except content parsing from strings passed in.
- All instants inside the engine are `tz.TZDateTime` in the user's IANA zone; events store UTC `DateTime` plus zone name.
- A **Mizan day** runs Fajr → next Fajr, labelled with the Gregorian date it starts (§6.1.6). Hijri date changes at Maghrib.
- Nothing ranks above prayer (§6.1.4, red line 1).
- Game elements (paths, streaks, reserves, reward facts) exist for `ItemKind.habit` only (§6.1.5, red line 4).
- Tunable defaults (one `const` each in `packages/engine/lib/src/config.dart`): reserves per Hijri month `2`; critical follow-up `30 min`; prayer break `20 min`; task picks per day `3`; snooze `15 min`; consistency window `28` units; graduation `24 of 28` after `42` days; step-up `24 of 28` after `14` days on the floor; season replace threshold `5` cards; notification budget `64`; notification horizon `48 h`; digest delay after prayer start `20 min`; fixed-time grace for non-critical items `2 h`; head-start lookback `28` days.
- iOS/Android bundle id stays `com.mizanapp.app` (the old app's identifier).
- Commit after every task with a conventional message ending in the line `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. **Post-midnight events** — Isha logged at 00:30 or a dose at 01:00 must land on the previous Mizan day, including on the date DST changes in New York (Task 6 pins this).
2. **Item edited mid-history** — changing a habit from daily to Mon/Thu must not turn past daily completions into misses or past misses into eligible units (Task 7 / Task 10 pin this).
3. **Undo of an undo / undo of a state start** — the effective event view must be correct when an `undo` targets an event that itself was an `undo`, and when a `stateStarted` is undone (Task 4 pins this).
4. **Excused period spanning Ramadan and Eid** — fast cards hidden while excused, no fast card on 1 Shawwal regardless, prayer anchors still produce "after Asr" habit cards (Task 12 / Task 13 pin this).
5. **Empty and extreme days** — no items at all (queue = end card with next prayer), and a high-latitude location (Oslo, 59.91 N, mid-June) where Isha/Fajr need the high-latitude rule (Task 5 pins this).

---

## File Structure

```
pubspec.yaml                         # Flutter app `mizan` + workspace root
analysis_options.yaml
CLAUDE.md                            # rewritten for Flutter (Task 1)
README.md                            # rewritten (Task 1)
Docs/legacy-config/*.json            # knowledge carried from the Swift app
assets/audio/adhan/*.mp3             # moved from the Swift app (license check pending)
assets/content/paths/*.json          # Task 11 seeds
assets/content/seasons/*.json        # Task 12 seeds
packages/engine/
  pubspec.yaml                       # mizan_engine, resolution: workspace
  lib/mizan_engine.dart              # exports
  lib/src/config.dart                # tunable constants
  lib/src/core/civil_date.dart       # CivilDate
  lib/src/core/hijri.dart            # HijriDate, hijriOf, civilOf
  lib/src/core/time_window.dart      # TimeWindow
  lib/src/core/location.dart         # GeoLocation, tz init
  lib/src/prayer/prayer_settings.dart
  lib/src/prayer/prayer_day.dart     # computePrayerDay
  lib/src/calendar/day_clock.dart    # DayClock (mizan day, hijri at instant)
  lib/src/model/anchor.dart          # AnchorRef, TimeRef
  lib/src/model/timing.dart          # Timing
  lib/src/model/repeat.dart          # RepeatRule
  lib/src/model/item.dart            # Item, ItemHistory, enums
  lib/src/model/event.dart           # LogEvent, EventKind, ItemRef, EffectiveEvents
  lib/src/schedule/repeat_eval.dart  # isDueOn
  lib/src/schedule/occurrences.dart  # Occurrence, expandOccurrences
  lib/src/schedule/axioms.dart       # AxiomSegment, axiomSegmentsFor
  lib/src/grace/state_periods.dart   # StatePeriod, coverage
  lib/src/grace/consistency.dart     # Consistency, consistencyFor
  lib/src/paths/path_def.dart        # PathDef + validation
  lib/src/paths/path_progress.dart   # pathProgress, stepUp/graduation
  lib/src/seasons/season_def.dart    # SeasonPack + validation + fiqh guards
  lib/src/seasons/season_cards.dart  # seasonCardsFor, freshStart
  lib/src/now/day_context.dart       # DayContext
  lib/src/now/now_queue.dart         # buildNowQueue
  lib/src/insight/reward_facts.dart  # rewardFactFor
  lib/src/insight/stats.dart         # per-kind stats
  lib/src/notify/notification_plan.dart
  test/...                           # one test file per src file, same name + _test
```

---

### Task 1: Repository reset and workspace scaffold

**Files:**
- Delete (on branch `reboot`): `MizanApp/`, `MizanAppTests/`, `MizanAppUITests/`, `MizanWidgets/`, `Mizan.xcodeproj/`, `Info.plist`, `fix_errors.sh`, `fix_remaining.sh`, `.DS_Store`
- Move: `MizanApp/Resources/Configuration/{PrayerConfig,NawafilConfig,LocalizationConfig,NotificationConfig}.json` → `Docs/legacy-config/`
- Move: `MizanApp/Resources/Audio/*.mp3` → `assets/audio/adhan/`
- Create: root Flutter app via `flutter create`, `packages/engine/`, `CLAUDE.md` (rewrite), `README.md` (rewrite)

**Interfaces:**
- Produces: workspace where `flutter test` (root) and `dart test` (in `packages/engine`) both run.

- [ ] **Step 1: Tag the Swift app and branch**

```bash
git checkout main
git tag swift-final
git checkout -b reboot   # if `reboot` already exists (it carries these docs), use: git checkout reboot
```
Expected: `git tag` lists `swift-final`; current branch `reboot`.

- [ ] **Step 2: Carry knowledge, remove Swift sources**

```bash
mkdir -p Docs/legacy-config assets/audio/adhan
git mv MizanApp/Resources/Configuration/PrayerConfig.json MizanApp/Resources/Configuration/NawafilConfig.json MizanApp/Resources/Configuration/LocalizationConfig.json MizanApp/Resources/Configuration/NotificationConfig.json Docs/legacy-config/
git mv MizanApp/Resources/Audio/*.mp3 assets/audio/adhan/
git rm -r -q MizanApp MizanAppTests MizanAppUITests MizanWidgets Mizan.xcodeproj Info.plist fix_errors.sh fix_remaining.sh
git rm -q --cached .DS_Store 2>/dev/null; rm -f .DS_Store
```
Expected: `git status` shows only deletions/renames; `ls` shows `Docs`, `assets`, `CLAUDE.md`, `README.md`, `research_notes`, `reports`.

- [ ] **Step 3: Create the Flutter app and engine package**

```bash
flutter create --org com.mizanapp --project-name mizan --platforms ios,android .
dart create -t package packages/engine --force
```
Then:
- Root `pubspec.yaml`: add `workspace: [packages/engine]`; `environment: sdk: ^3.13.0`.
- `packages/engine/pubspec.yaml`: `name: mizan_engine`, `resolution: workspace`, `environment: sdk: ^3.13.0`, dependencies `adhan_dart: ^2.0.2`, `hijri: ^3.0.1`, `timezone: ^0.11.2`; dev `test: any`, `lints: any`. Delete the template's example files.
- Root `pubspec.yaml` dependencies: add `mizan_engine:` (workspace resolves it).
- iOS `PRODUCT_BUNDLE_IDENTIFIER` (Runner, all configs) → `com.mizanapp.app`; Android `applicationId` and `namespace` → `com.mizanapp.app` (move `MainActivity.kt` to the matching package path).
- Append to `.gitignore`: `.dart_tool/`, `.flutter-plugins-dependencies`, `ios/Pods/`, `ios/.symlinks/`, `android/.gradle/`, `android/local.properties`, `*.iml`, `.idea/`.

- [ ] **Step 4: Rewrite `CLAUDE.md` and `README.md`**

`CLAUDE.md` (Flutter guidelines; the design-system section is filled in by plan 04): engine purity rule; no hardcoded colors — only theme tokens (`Theme.of(context).extension<MizanTokens>()`, defined in plan 04); RTL: use `EdgeInsetsDirectional`/`AlignmentDirectional`, never left/right; all user-facing strings via `AppLocalizations`; the 11 red lines from spec §9 copied verbatim; "Spec: Docs/superpowers/specs/2026-12-14-mizan-reboot-design.md". `README.md`: one paragraph on what Mizan is, build commands (`flutter run`, `dart test` in `packages/engine`), and a pointer to `Docs/superpowers/HANDOFF.md`.

- [ ] **Step 5: Verify**

Run: `flutter pub get && flutter analyze && flutter test && (cd packages/engine && dart test)`
Expected: analyze reports no issues; the template widget test and the engine template test pass (replace the engine template test with `test('placeholder', () => expect(1, 1));` if `dart create` produced none).

- [ ] **Step 6: Commit**

```bash
git add -A
git commit -m "chore: replace Swift app with Flutter workspace and engine package"
```

---

### Task 2: Core value types — CivilDate, HijriDate, TimeWindow, GeoLocation

**Files:**
- Create: `packages/engine/lib/src/core/{civil_date,hijri,time_window,location}.dart`, `packages/engine/lib/src/config.dart`, `packages/engine/lib/mizan_engine.dart`
- Test: `packages/engine/test/core/{civil_date,hijri,time_window}_test.dart`

**Interfaces:**
- Produces:
  - `final class CivilDate implements Comparable<CivilDate>` — `const CivilDate(int year, int month, int day)`, `CivilDate addDays(int n)`, `int daysUntil(CivilDate other)`, `int get weekday` (`DateTime.monday`..`sunday`), `String toIso()` (`yyyy-MM-dd`), `static CivilDate parse(String iso)`, `static CivilDate of(DateTime local)`, value equality.
  - `final class HijriDate` — `const HijriDate(int year, int month, int day)`, `toIso()`, `parse`, value equality, `bool get isRamadan`.
  - `HijriDate hijriOf(CivilDate d, {int offsetDays = 0})` — Umm al-Qura via `HijriCalendar.fromDate(DateTime(d.addDays(offsetDays)...))`.
  - `CivilDate civilOf(HijriDate h, {int offsetDays = 0})` — inverse (`HijriCalendar().hijriToGregorian`, then `addDays(-offsetDays)`).
  - `final class TimeWindow { final tz.TZDateTime start, end; bool contains(tz.TZDateTime t); Duration get length; }` — half-open `[start, end)`; asserts `!end.isBefore(start)`.
  - `final class GeoLocation { final double lat, lng; final String tzName; tz.Location get zone; }` with `toJson`/`fromJson` and `void initEngineTimeZones()` (calls `initializeTimeZones()` from `package:timezone/data/latest_all.dart`; idempotent).
  - `config.dart`: every tunable constant listed in Global Constraints, named `kReservesPerHijriMonth`, `kCriticalFollowUp`, `kPrayerBreak`, `kTaskPicksPerDay`, `kSnooze`, `kConsistencyWindow`, `kGraduationDone`, `kGraduationMinDays`, `kStepUpDone`, `kStepUpMinDaysOnFloor`, `kSeasonReplaceThreshold`, `kNotificationBudget`, `kNotificationHorizon`, `kDigestDelay`, `kFixedGrace`, `kHeadStartLookbackDays`.

- [ ] **Step 1: Write failing tests**

```dart
test('addDays crosses month and leap year', () {
  expect(const CivilDate(2028, 2, 28).addDays(1), const CivilDate(2028, 2, 29));
  expect(const CivilDate(2026, 12, 31).addDays(1), const CivilDate(2027, 1, 1));
});
test('weekday', () => expect(const CivilDate(2026, 12, 18).weekday, DateTime.friday));
test('iso round trip', () => expect(CivilDate.parse('2026-12-14'), const CivilDate(2026, 12, 14)));
// Reference: Aladhan gToH (calendarMethod=UAQ)
test('hijriOf Umm al-Qura', () {
  expect(hijriOf(const CivilDate(2026, 12, 14)), const HijriDate(1448, 7, 5));
  expect(hijriOf(const CivilDate(2027, 2, 8)), const HijriDate(1448, 9, 1));
  expect(hijriOf(const CivilDate(2027, 3, 9)), const HijriDate(1448, 10, 1));
  expect(hijriOf(const CivilDate(2027, 5, 19)), const HijriDate(1448, 12, 13));
});
test('offset shifts hijri', () => expect(hijriOf(const CivilDate(2027, 2, 7), offsetDays: 1), const HijriDate(1448, 9, 1)));
test('civilOf inverts hijriOf', () => expect(civilOf(const HijriDate(1448, 9, 1)), const CivilDate(2027, 2, 8)));
test('TimeWindow is half-open', () { /* start contained, end not */ });
```

- [ ] **Step 2: Run** `cd packages/engine && dart test test/core` — Expected: FAIL (symbols undefined).
- [ ] **Step 3: Implement** the types above; export them from `lib/mizan_engine.dart`.
- [ ] **Step 4: Run** `dart test test/core` — Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): core date, hijri and window types`

---

### Task 3: Item model — anchors, timing, repeat, item, history (with JSON)

**Files:**
- Create: `packages/engine/lib/src/model/{anchor,timing,repeat,item}.dart`
- Test: `packages/engine/test/model/item_test.dart`

**Interfaces:**
- Consumes: `CivilDate`, `PrayerId` (define `enum PrayerId { fajr, dhuhr, asr, maghrib, isha }` here in `anchor.dart`).
- Produces (every class has `Map<String, Object?> toJson()` and `static X fromJson(Map<String, Object?>)` using a `'type'` discriminator; value equality):
  - `sealed class AnchorRef`: `PrayerStartAnchor(PrayerId prayer)`, `PrayerEndAnchor(PrayerId prayer)`, `SunriseAnchor()`, `AxiomStartAnchor(String axiomId)`, `AxiomEndAnchor(String axiomId)`, `ItemDoneAnchor(String itemId)`.
  - `sealed class TimeRef`: `ClockRef(int hour, int minute)`, `AnchorOffsetRef(AnchorRef anchor, Duration offset)`.
  - `enum AnytimePeriod { day, week, month }`; `sealed class Timing`: `AnytimeTiming(AnytimePeriod period)`, `FixedTiming(TimeRef at, {Duration? duration})`, `WindowTiming(TimeRef start, TimeRef end)`, `AfterEventTiming(AnchorRef anchor, {Duration offset = Duration.zero, TimeRef? deadline})`.
  - `enum RepeatPeriod { week, month }`; `sealed class RepeatRule`: `OnceRepeat(CivilDate date)`, `DailyRepeat()`, `WeekdaysRepeat(Set<int> weekdays)`, `TimesPerRepeat(int count, RepeatPeriod period)`, `EveryNDaysRepeat(int n)`, `MonthlyGregorianRepeat(int day)`, `MonthlyHijriRepeat(Set<int> days)`, `LinkedRepeat(String itemId)`.
  - `enum ItemKind { axiom, intake, habit, task }`, `enum HabitClass { worshipVoluntary, life }`, `enum AmountType { tick, count, measure }`, `enum ItemMode { normal, noNumbers, paused, graduated }`.
  - `final class Item` with fields: `String id, ItemKind kind, String name, String? icon, List<Timing> timings, RepeatRule repeat, CivilDate startDate, CivilDate? endDate, AmountType amountType, String? unit, double? target, List<double> quickAdds, bool critical, HabitClass? habitClass, CivilDate? deadline, Duration? reminderLead, Set<String> allowedDuring, Set<String> tags, ItemMode mode, bool archived, bool showNameOnLockScreen, Map<String, Object?> details`; `Item copyWith(...)`; `List<String> validate()`.
  - Known tags (constants in `item.dart`): `kTagPrayer = 'prayer'`, `kTagFast = 'fast'`, `kTagQuran = 'quran'`, `kTagNight = 'night'`.
  - `final class ItemRevision { final CivilDate effectiveFrom; final Item item; }`; `final class ItemHistory { final String id; final List<ItemRevision> revisions; Item? at(CivilDate day); Item get latest; }` — `at` returns the revision with the greatest `effectiveFrom <= day`, or null before the first.

`Item.validate()` returns one message per broken rule (empty list = valid):
1. `timings` non-empty; if any is `AnytimeTiming` it is the only one.
2. `critical` only when `kind == intake`.
3. `habitClass != null` iff `kind == habit`.
4. `kind == axiom` ⇒ every timing is `WindowTiming` or `FixedTiming` with `duration`.
5. `ItemDoneAnchor` appears only as `AfterEventTiming.anchor`, and never references the item's own id.
6. `amountType == measure` ⇒ `unit != null`; `target` if set is `> 0`.
7. `OnceRepeat.date >= startDate`; `EveryNDaysRepeat.n >= 1`; `TimesPerRepeat.count >= 1`; `WeekdaysRepeat` non-empty; monthly days in `1..31` (Gregorian) / `1..30` (Hijri).

- [ ] **Step 1: Write failing tests** — JSON round trip for every sealed variant (`expect(Timing.fromJson(t.toJson()), t)` over a list of all variants); `Item.validate()` returns exactly one message for each rule above (one test per rule, each with a minimal invalid item); `ItemHistory.at` picks the right revision on, before and after an `effectiveFrom` boundary.
- [ ] **Step 2: Run** `dart test test/model/item_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement** the types.
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): item model with timing, repeat and history`

---

### Task 4: Event model and effective view

**Files:**
- Create: `packages/engine/lib/src/model/event.dart`
- Test: `packages/engine/test/model/event_test.dart`

**Interfaces:**
- Consumes: `CivilDate`, `HijriDate`, `PrayerId`.
- Produces:
  - `enum RefType { item, prayer, season, none }`; `final class ItemRef { final RefType type; final String id; String get key; static ItemRef parse(String key); }` — keys `item:<id>`, `prayer:<fajr..isha>`, `season:<cardId>`, `none:`.
  - `enum EventKind { done, partial, amountAdded, skipped, snoozed, acknowledged, madeUp, taken, doseSkipped, notSure, axiomOff, axiomHoursChanged, taskPicked, taskUnpicked, graduated, stepUpAccepted, stateStarted, stateEnded, wellbeingCheck, undo }`.
  - `final class LogEvent { String id; DateTime occurredAtUtc; CivilDate mizanDay; HijriDate hijri; String tzName; ItemRef ref; String? occurrenceKey; EventKind kind; double? amount; Map<String, Object?> payload; }` with JSON.
  - `String occurrenceKey(ItemRef ref, CivilDate mizanDay, int index)` → `'${ref.key}|${mizanDay.toIso()}|$index'`.
  - `final class EffectiveEvents { EffectiveEvents(List<LogEvent> all); List<LogEvent> get events; Iterable<LogEvent> forRef(ItemRef ref); Iterable<LogEvent> onDay(CivilDate d); Iterable<LogEvent> forOccurrence(String key); }` — drops every `undo` event and every event cancelled by an effective `undo` (`payload['eventId']`). An `undo` whose target is itself an `undo` restores the original. Resolution order is by `occurredAtUtc`, then `id`.

- [ ] **Step 1: Write failing tests** — `ItemRef` key round trip for all types; JSON round trip of `LogEvent`; effective view: (a) undo removes target, (b) undo of undo restores target, (c) undo of a `stateStarted` removes it, (d) undo targeting a missing id is ignored, (e) `forOccurrence` returns only matching events in time order.
- [ ] **Step 2: Run** `dart test test/model/event_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): append-only event model with effective view`

---

### Task 5: Prayer settings and prayer day

**Files:**
- Create: `packages/engine/lib/src/prayer/{prayer_settings,prayer_day}.dart`
- Test: `packages/engine/test/prayer/prayer_day_test.dart`

**Interfaces:**
- Consumes: `CivilDate`, `TimeWindow`, `GeoLocation`, `PrayerId`.
- Produces:
  - `enum CalcMethod { ummAlQura, muslimWorldLeague, egyptian, karachi, northAmerica, moonsightingCommittee, dubai, gulfRegion, kuwait, qatar, singapore, indonesian, turkiye, tehran, jafari, jordan, morocco, algerian, tunisia, france, russia, portugal }` — each maps to the same-named `CalculationMethodParameters.<x>()` in `adhan_dart`.
  - `enum AsrMadhab { shafii, hanafi }`, `enum HighLatRule { recommended, middleOfTheNight, seventhOfTheNight, twilightAngle }`.
  - `final class PrayerSettings { CalcMethod method; AsrMadhab asr; HighLatRule highLat; Map<PrayerId, int> adjustments; int hijriOffsetDays; Map<PrayerId, int> breakMinutes; bool travelCombining; bool jumuahAsDhuhr; bool logPrayers; bool quranInExcused; int weekStart; }` with JSON and `PrayerSettings.defaults({required CalcMethod method})` (`asr: shafii`, `highLat: recommended`, no adjustments, offset 0, breaks `kPrayerBreak` each, `travelCombining: true`, `jumuahAsDhuhr: false`, `logPrayers: true`, `quranInExcused: false`, `weekStart: DateTime.monday`). Setting `asr` to `hanafi` through `copyWith` also sets `travelCombining` to false unless explicitly passed.
  - `CalcMethod suggestedMethod(String iso2)` — SA→ummAlQura, AE→dubai, KW→kuwait, QA→qatar, BH/OM→gulfRegion, EG→egyptian, PK/IN/BD/AF→karachi, US/CA→northAmerica, GB/IE→moonsightingCommittee, TR→turkiye, IR→tehran, SG/MY→singapore, ID→indonesian, JO→jordan, MA→morocco, DZ→algerian, TN→tunisia, FR→france, RU→russia, PT→portugal, else muslimWorldLeague.
  - `final class PrayerDay { CivilDate date; Map<PrayerId, tz.TZDateTime> start; tz.TZDateTime sunrise; tz.TZDateTime nextFajr; bool get isFriday; TimeWindow window(PrayerId p, {bool travelling = false}); List<TimeWindow> get dislikedTimes; }`
    - Windows: fajr→sunrise, dhuhr→asr, asr→maghrib, maghrib→isha, isha→nextFajr. With `travelling && settings.travelCombining`: dhuhr and asr both `[dhuhr, maghrib)`, maghrib and isha both `[maghrib, nextFajr)`.
    - Disliked times (voluntary prayer): `[fajr, sunrise + 15 min)`, `[dhuhr − 10 min, dhuhr)`, `[asr, maghrib)`.
  - `PrayerDay computePrayerDay(CivilDate date, GeoLocation loc, PrayerSettings s)` — `PrayerTimes(coordinates:, date: DateTime(y, m, d), calculationParameters:, precision: false)`, converted with `tz.TZDateTime.from(utc, loc.zone)`; `nextFajr` from the same call for `date.addDays(1)`.

- [ ] **Step 1: Write failing tests** with reference values (Aladhan, 2026-12-14, Shafi'i Asr) — assert each prayer within ±2 minutes:

| City | Coordinates, zone | Method | Fajr | Sunrise | Dhuhr | Asr | Maghrib | Isha |
|---|---|---|---|---|---|---|---|---|
| Riyadh | 24.7136, 46.6753, Asia/Riyadh | ummAlQura | 05:06 | 06:29 | 11:48 | 14:47 | 17:06 | 18:36 |
| Dubai | 25.2048, 55.2708, Asia/Dubai | dubai | 05:33 | 06:56 | 12:16 | 15:12 | 17:34 | 18:54 |
| Cairo | 30.0444, 31.2357, Africa/Cairo | egyptian | 05:10 | 06:43 | 11:50 | 14:38 | 16:57 | 18:20 |
| New York | 40.7128, −74.0060, America/New_York | northAmerica | 05:50 | 07:12 | 11:51 | 14:12 | 16:29 | 17:51 |

  Plus: Riyadh Hanafi Asr 15:31 (±2); window boundaries (`window(isha).end == nextFajr`); combined windows while travelling; `travelCombining` false for Hanafi defaults; disliked times boundaries; Oslo (59.9139, 10.7522, Europe/Oslo) on 2027-06-21 with `recommended` returns non-null, ordered times (fajr < sunrise < dhuhr < asr < maghrib < isha < nextFajr); `suggestedMethod('SA') == CalcMethod.ummAlQura`.
- [ ] **Step 2: Run** `dart test test/prayer` — Expected: FAIL.
- [ ] **Step 3: Implement.** `HighLatRule.recommended` → `HighLatitudeRule.recommended(coordinates)`.
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): prayer settings and prayer day windows`

---

### Task 6: DayClock — Mizan day and Hijri at an instant

**Files:**
- Create: `packages/engine/lib/src/calendar/day_clock.dart`
- Test: `packages/engine/test/calendar/day_clock_test.dart`

**Interfaces:**
- Consumes: `computePrayerDay`, `hijriOf`, `GeoLocation`, `PrayerSettings`.
- Produces: `final class DayClock { DayClock(GeoLocation loc, PrayerSettings settings); PrayerDay prayerDay(CivilDate civil); CivilDate mizanDayOf(tz.TZDateTime t); TimeWindow mizanDayWindow(CivilDate mizanDay); HijriDate hijriAt(tz.TZDateTime t); HijriDate hijriDaytime(CivilDate mizanDay); tz.TZDateTime resolveClock(CivilDate mizanDay, ClockRef c); LogEvent stamp({required String id, required tz.TZDateTime at, required ItemRef ref, required EventKind kind, String? occurrenceKey, double? amount, Map<String, Object?> payload = const {}}); }`
  - `mizanDayOf(t)`: civil date of `t`; if `t` is before that date's Fajr, the previous date.
  - `hijriAt(t)`: `hijriOf(civil(t) + (t >= maghrib(civil(t)) ? 1 : 0), offsetDays: settings.hijriOffsetDays)`.
  - `hijriDaytime(d)` = `hijriOf(d, offsetDays: ...)`.
  - `resolveClock(D, hh:mm)`: civil `D` at hh:mm if that is `>= fajr(D)`, else civil `D+1` at hh:mm.
  - `stamp(...)` builds a `LogEvent` with `occurredAtUtc = at.toUtc()`, `mizanDay = mizanDayOf(at)`, `hijri = hijriAt(at)`, `tzName = loc.tzName`.
  - `prayerDay` memoizes per civil date.

- [ ] **Step 1: Write failing tests** (Riyadh, ummAlQura): 2026-12-15 00:30 → mizan day 2026-12-14; 2026-12-14 05:10 → 2026-12-14; 2026-12-14 17:10 (after Maghrib 17:06) → `hijriAt` = 1448-07-06 while `hijriDaytime(2026-12-14)` = 1448-07-05; `resolveClock(2026-12-14, 01:00)` → 2026-12-15 01:00; `stamp` fills mizanDay/hijri. New York on the 2027-03-14 DST change: 2027-03-14 02:30 local does not exist — use 2027-03-14 03:30 (EDT) → mizan day 2027-03-13.
- [ ] **Step 2: Run** `dart test test/calendar` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): mizan day clock with maghrib hijri changeover`

---

### Task 7: Repeat evaluation and occurrence expansion

**Files:**
- Create: `packages/engine/lib/src/schedule/{repeat_eval,occurrences}.dart`
- Test: `packages/engine/test/schedule/{repeat_eval,occurrences}_test.dart`

**Interfaces:**
- Consumes: `Item`, `ItemHistory`, `RepeatRule`, `Timing`, `DayClock`, `EffectiveEvents`.
- Produces:
  - `bool isDueOn(ItemHistory h, CivilDate d, {required DayClock clock, required EffectiveEvents events, required Map<String, ItemHistory> all, required int weekStart})` — uses the revision `h.at(d)`; false if none, archived, `mode == paused`, `d < startDate`, or `d > endDate`. Rules: Once → `d == date` (tasks: `d >= date` until a `done` exists for the item — open tasks roll forward); Daily → true; Weekdays → contains `d.weekday`; TimesPer(week/month) → true while completions (`done`/`partial` meeting target/`madeUp` credited) in the current week (starting `weekStart`) or Gregorian month are `< count`, counting completions on days before `d` only; EveryNDays → `startDate.daysUntil(d) % n == 0`; MonthlyGregorian → `d.day == day`, or the month's last day when `day` exceeds the month length; MonthlyHijri → `clock.hijriDaytime(d).day == day`; Linked → `isDueOn(all[itemId], d, ...)`.
  - `final class Occurrence { ItemRef ref; String key; int index; Timing timing; tz.TZDateTime? start; tz.TZDateTime? end; AnytimePeriod? anytime; bool triggered; }`
  - `List<Occurrence> expandOccurrences(CivilDate mizanDay, {required Iterable<ItemHistory> items, required DayClock clock, required EffectiveEvents events, required int weekStart, bool travelling = false, Set<String> coveredBySick = const {}})` (`coveredBySick` is passed through to `axiomDayFor` for axiom anchors) — for each due item, one occurrence per timing index:
    - Anytime → `start = end = null`, `anytime = period`.
    - Fixed → `start = resolve(at) − (reminderLead ?? 0)`; `end = resolve(at) + (duration ?? (critical ? until mizan day end : kFixedGrace))`.
    - Window → `start = resolve(start)`, `end = resolve(end)`.
    - AfterEvent with a prayer/sunrise/axiom anchor → `start = anchorTime + offset`; `end = resolve(deadline)` if set, else the anchored prayer's window end when the anchor is `PrayerStartAnchor`, else the Mizan day end.
    - AfterEvent with `ItemDoneAnchor(x)` → only when an effective `done` for `x` exists on this Mizan day; `start = thatDone + offset`, `triggered = true`.
    - Anchor resolution: `PrayerStartAnchor(p)` → `prayerDay.start[p]`; `PrayerEndAnchor(p)` → `prayerDay.window(p, travelling: travelling).end`; `SunriseAnchor` → sunrise; `AxiomStart/End(id)` → that axiom's first segment start / last segment end today (via Task 8's `axiomSegmentsFor`); missing axiom today → item not expanded for that timing.

- [ ] **Step 1: Write failing tests** — one per repeat rule (including MonthlyGregorian day 31 in February and TimesPer counting only earlier days); open Once task rolls forward until done; item edited mid-history (revision from 2026-12-10 switches Daily→Weekdays{Mon,Thu}): `isDueOn(2026-12-08)` true, `isDueOn(2026-12-12 Sat)` false; Fixed 01:00 lands after midnight on the same Mizan day; Window "Asr → Maghrib" equals the Asr window; AfterEvent "after Asr" with no deadline ends at Maghrib; ItemDone trigger only after gym `done`; two timings produce indexes 0 and 1 with distinct keys; paused item yields nothing.
- [ ] **Step 2: Run** `dart test test/schedule` — Expected: FAIL.
- [ ] **Step 3: Implement.** (Axiom anchors are wired after Task 8; mark those two tests `skip:` until Task 8, then unskip in Task 8.)
- [ ] **Step 4: Run** — Expected: PASS (axiom-anchor tests skipped).
- [ ] **Step 5: Commit** `feat(engine): repeat evaluation and occurrence expansion`

---

### Task 8: Axiom segments and prayer breaks

**Files:**
- Create: `packages/engine/lib/src/schedule/axioms.dart`
- Modify: `packages/engine/lib/src/schedule/occurrences.dart` (wire `AxiomStart/End` anchors), unskip Task 7's axiom tests
- Test: `packages/engine/test/schedule/axioms_test.dart`

**Interfaces:**
- Consumes: `Item` (kind axiom), `DayClock`, `EffectiveEvents`, `PrayerSettings.breakMinutes`, `isDueOn`.
- Produces:
  - `final class AxiomSegment { String axiomId; TimeWindow window; }` and `final class PrayerBreak { String axiomId; PrayerId prayer; TimeWindow window; }`
  - `final class AxiomDay { List<AxiomSegment> segments; List<PrayerBreak> breaks; AxiomSegment? segmentAt(tz.TZDateTime t); PrayerBreak? breakAt(tz.TZDateTime t); tz.TZDateTime? endOf(String axiomId); }`
  - `AxiomDay axiomDayFor(CivilDate mizanDay, {required Iterable<ItemHistory> axioms, required DayClock clock, required EffectiveEvents events, required Set<String> coveredBySick})`
    - Scheduled block from the axiom's timing (Window, or Fixed + duration).
    - Exceptions for that Mizan day: effective `axiomOff` → no block; `axiomHoursChanged` with `payload {'start': 'HH:mm', 'end': 'HH:mm'}` → replaces the block; ids in `coveredBySick` → no block.
    - Every prayer whose start falls inside the block cuts a break `[t, t + breakMinutes[p])` where `t` is the prayer start, or `details['breakAt'][p.name]` (`'HH:mm'`) when set and inside that prayer's window. Segments are the block minus breaks.

- [ ] **Step 1: Write failing tests** — Work Mon–Thu 07:00–16:00 in Riyadh on 2026-12-14: segments `[07:00,11:48) [12:08,14:47) [15:07,16:00)`, breaks Dhuhr and Asr of 20 min; `breakAt` dhuhr `12:30` moves the break; `axiomOff` removes the day; `axiomHoursChanged` 09:00–13:00 gives one Dhuhr break only; `coveredBySick` removes the block; `segmentAt(12:00)` null (inside break) and `breakAt(12:00).prayer == dhuhr`; Task 7's "after work" anchor now resolves to 16:00.
- [ ] **Step 2: Run** `dart test test/schedule` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS (no skipped tests remain).
- [ ] **Step 5: Commit** `feat(engine): axiom segments cut by prayer breaks`

---

### Task 9: State periods and coverage

**Files:**
- Create: `packages/engine/lib/src/grace/state_periods.dart`
- Test: `packages/engine/test/grace/state_periods_test.dart`

**Interfaces:**
- Consumes: `EffectiveEvents`, `Item`, `PrayerId`, `DayClock`, `PrayerSettings.quranInExcused`.
- Produces:
  - `enum StateType { excused, sick, travelling }`, `enum Coverage { none, optional, hidden }`.
  - `final class StatePeriod { StateType type; DateTime startUtc; DateTime? endUtc; Set<String> addedItemIds; Set<String> removedItemIds; bool overlaps(TimeWindow w); }`
  - `List<StatePeriod> statePeriodsFrom(EffectiveEvents e)` — `stateStarted` payload `{'type': 'excused'|'sick'|'travelling', 'plannedEndUtc'?: iso, 'added'?: [ids], 'removed'?: [ids]}`; `stateEnded` payload `{'type': ...}` closes the latest open period of that type; `plannedEndUtc` closes it if earlier.
  - `Coverage coverageForItem(Item item, CivilDate mizanDay, List<StatePeriod> periods, DayClock clock, {required bool quranInExcused})` — strongest coverage across periods overlapping the Mizan day window (`hidden > optional > none`). Default scopes (spec §6.9.1):
    - excused: `hidden` for items tagged `prayer` or `fast`, and `quran` when `quranInExcused`.
    - sick: `optional` for habits (both classes) and items tagged `fast`; axioms are handled by `coveredBySick` (Task 8).
    - travelling: `optional` for items tagged `fast`.
    - `addedItemIds` → at least `optional` (excused: `hidden`); `removedItemIds` → `none`.
  - `Coverage coverageForPrayer(PrayerId p, CivilDate mizanDay, List<StatePeriod> periods, DayClock clock)` — `hidden` while excused, else `none`.
  - `Coverage coverageForFastCard(CivilDate mizanDay, List<StatePeriod> periods, DayClock clock)` — excused `hidden`; sick/travelling `optional`.
  - `bool isTravelling(tz.TZDateTime t, List<StatePeriod> periods)`; `Set<String> sickAxiomIds(CivilDate d, Iterable<ItemHistory> axioms, List<StatePeriod> p, DayClock c)` (all axioms while sick unless removed).

- [ ] **Step 1: Write failing tests** — start/end pairing; planned end; undoing a start removes the period; excused hides a `prayer`-tagged Qiyam habit and a `fast`-tagged Monday fast but not a gym habit; `quranInExcused` toggles a `quran` habit; sick makes a gym habit `optional`; travelling makes fasts `optional`; `removedItemIds` overrides; `coverageForPrayer` hidden while excused.
- [ ] **Step 2: Run** `dart test test/grace/state_periods_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): state periods with per-item coverage`

---

### Task 10: Rolling consistency, runs, reserves, make-up

**Files:**
- Create: `packages/engine/lib/src/grace/consistency.dart`
- Test: `packages/engine/test/grace/consistency_test.dart`

**Interfaces:**
- Consumes: `isDueOn`, `coverageForItem`, `EffectiveEvents`, `DayClock`, `ItemHistory`.
- Produces:
  - `enum NaturalUnit { day, week, month }`; `NaturalUnit naturalUnitOf(RepeatRule r)` — TimesPer(week)→week; TimesPer(month), MonthlyGregorian, MonthlyHijri→month; else day.
  - `bool creditedOn(ItemHistory h, CivilDate d, EffectiveEvents e, DayClock clock)` — any effective `done`; or `partial`/`amountAdded` summing to `>= target` (or any amount when `target == null`); or a `madeUp` with `payload['targetMizanDay'] == d.toIso()` whose `occurredAt` lies in `[fajr(d+1), dhuhr(d+1))` and the item is tagged `night` or its timing is anchored at Isha or later.
  - `final class Consistency { int done; int of; int currentRun; int longestRun; int reservesLeft; int totalCompletions; }`
  - `Consistency consistencyFor(ItemHistory h, CivilDate today, {required EffectiveEvents events, required List<StatePeriod> periods, required DayClock clock, required Map<String, ItemHistory> all, required int weekStart, required bool quranInExcused, int window = kConsistencyWindow, int reservesPerMonth = kReservesPerHijriMonth})`
    - Units: due days (day unit), weeks starting `weekStart`, or Gregorian months; the current unit counts only if already credited.
    - A unit is **ineligible** when the item is paused, or coverage is `hidden`, or coverage is `optional` and the unit is not credited.
    - `done` / `of`: the last `window` eligible units (`of` < `window` only when history is shorter).
    - Runs: walk eligible units oldest→newest; reserves reset to `reservesPerMonth` whenever the Hijri month (of the unit's first day, `hijriDaytime`) changes; a missed unit consumes a reserve if one is left (run continues, unit not done), else the run resets to 0. `longestRun` is the max seen.
  - Throws `ArgumentError` when `h.latest.kind != ItemKind.habit` (red line 4). Earlier revisions of another kind (an intake item or task promoted to a habit, spec §6.7) still count as units.

- [ ] **Step 1: Write failing tests** — 30 straight days → `done 28 of 28`, run 30; one miss with reserves → run continues, `done 27 of 28`, `reservesLeft 1`; three misses in one Hijri month → third breaks the run; reserves refill on the next Hijri month (use 2027-02-08 = 1 Ramadan as boundary); excused week on a `prayer`-tagged habit → window reaches back, still `of 28`; sick `optional` day done counts, not done is skipped; weekly TimesPer(3) unit; edited item (daily→Mon/Thu) uses each unit's revision; make-up at 07:00 next morning credits a `night` habit, at 13:00 does not; non-habit throws.
- [ ] **Step 2: Run** `dart test test/grace/consistency_test.dart` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): rolling consistency with reserves and make-up`

---

### Task 11: Paths — definitions, ceilings, progress, step-up, graduation

**Files:**
- Create: `packages/engine/lib/src/paths/{path_def,path_progress}.dart`, `assets/content/paths/quran_wird.json`, `assets/content/paths/gym_visits.json`
- Test: `packages/engine/test/paths/{path_def,path_progress}_test.dart`, `packages/engine/test/content/content_files_test.dart`

**Interfaces:**
- Consumes: `NaturalUnit`, `Consistency`, `EffectiveEvents`, `ItemHistory`, `HabitClass`.
- Produces:
  - `enum RungMeasure { frequency, cumulative }`
  - `final class StepDef { double target; Map<String, String> title; }` (`title` keys `en`, `ar`)
  - `final class RungDef { String id; RungMeasure measure; double target; NaturalUnit? period; List<StepDef> steps; Map<String, String> title; }` — `frequency` counts credited units inside one `period` (calendar week/month); `cumulative` sums amounts since the rung started.
  - `final class PathCeilings { double? maxDailyAmount; int? maxUnitsPer; int? perDays; }`
  - `final class PathDef { String id; int version; HabitClass habitClass; String unit; List<double> floors; List<RungDef> rungs; PathCeilings ceilings; Map<String, String> title; List<String> references; Set<String> tags; static PathDef fromJson(Map<String, Object?>); List<String> validate(); }`
  - `PathDef generateCustomPath({required String id, required String unit, required double floor, required NaturalUnit cadence})` — monthly frequency ladders: cadence `day` → `[8, 12, 16, 20, 24, 28]`; `week`/`month` → `[4, 8, 12, 15]`; each rung has steps at quarters (rounded up, unique).
  - `final class PathEnrollment { String itemId; String pathId; int contentVersion; double floor; CivilDate startedOn; }`
  - `final class PathProgress { int rungIndex; int stepIndex; double rungValue; int completedRungs; bool complete; }`
  - `PathProgress pathProgress(PathDef def, PathEnrollment e, {required EffectiveEvents events, required DayClock clock, required CivilDate today})` — rung 0 starts at `startedOn − kHeadStartLookbackDays` for credit (real history only); a rung completes when `rungValue >= target`, and the next starts the next day; `stepIndex` is the highest step **ever** reached in the rung (never decreases), `rungValue` is the current period's count for frequency rungs.
  - `bool stepUpEligible(PathDef def, PathEnrollment e, Consistency c, CivilDate today)` — `c.done >= kStepUpDone`, `today − floorSince >= kStepUpMinDaysOnFloor` (floor start = latest effective `stepUpAccepted` or `startedOn`), a larger floor exists, and it respects `ceilings.maxDailyAmount`.
  - `int onTimeUnits(ItemHistory h, CivilDate today, {required EffectiveEvents events, required List<StatePeriod> periods, required DayClock clock, required Map<String, ItemHistory> all, required int weekStart, required bool quranInExcused, int window = kConsistencyWindow})` — of the last `window` eligible day-units, how many have a `done` whose `occurredAt` lies inside that day's occurrence `[start, end)` (anytime habits: every credited unit counts).
  - `bool graduationEligible(ItemHistory h, Consistency c, CivilDate today, {required int onTimeOfLast28})` — `onTimeOfLast28` comes from `onTimeUnits` — `c.done >= kGraduationDone && onTimeOfLast28 >= kGraduationDone && startDate.daysUntil(today) >= kGraduationMinDays`.
  - `PathDef.validate()` rules: floors 2–3 ascending; every floor `<= maxDailyAmount` when set; when `maxUnitsPer/perDays` is set, every floor (units per week) `<= 7 * maxUnitsPer / perDays` (Dawud's fast = 1 per 2 days); steps ascending and last step == rung target; `habitClass == worshipVoluntary` requires `references` non-empty and `title.en`/`title.ar` present.

Seed content (exact numbers are content decisions; these seeds exist to exercise the engine):
- `quran_wird.json`: unit `pages`, floors `[1, 2, 10]`, ceilings `maxDailyAmount: 201` (604 pages ÷ 3 days, Abu Dawud 1394); rungs cumulative `20` (≈1 juz, steps 5/10/15/20), `60`, `120`, `302` (half khatma), `604` (khatma); references `["Abu Dawud 1394", "Bukhari 5052"]`; tags `["quran"]`.
- `gym_visits.json`: life, unit `visits`, floors `[1, 2, 3]` per week, frequency rungs per month `[4, 8, 12, 15]`.

- [ ] **Step 1: Write failing tests** — seeds parse and validate; `onTimeUnits` counts a gym `done` at 16:30 (inside after-work window) but not one back-filled at 23:59 the next day; a floor of 250 pages fails validation; head start credits 3 visits logged in the 28 days before enrollment; a frequency rung's `stepIndex` stays at 2 after a new month starts with 0 visits; cumulative rung completes and the next starts the following day; `stepUpEligible` false at 13 days, true at 14 with 24/28; never offers above ceiling; `graduationEligible` needs all three conditions; `content_files_test.dart` loads every file under `assets/content/paths/` (path `../../assets/content/paths` from `packages/engine`) and asserts `validate()` is empty.
- [ ] **Step 2: Run** `dart test test/paths test/content` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): milestone paths with ceilings, step-ups and graduation`

---

### Task 12: Seasons — definitions, fiqh guards, cards, fresh start

**Files:**
- Create: `packages/engine/lib/src/seasons/{season_def,season_cards}.dart`, `assets/content/seasons/{weekly,monthly,annual}.json`
- Test: `packages/engine/test/seasons/season_cards_test.dart`; extend `content_files_test.dart`

**Interfaces:**
- Consumes: `DayClock`, `HijriDate`, `StatePeriod`, `coverageForFastCard`, `EffectiveEvents`.
- Produces:
  - `enum SeasonLayer { weekly, monthly, annual }`
  - `sealed class SeasonTrigger`: `WeekdayTrigger(int weekday)`, `HijriDaysTrigger(int? month, List<int> days)` (`month == null` = every month), `HijriMonthTrigger(int month)`.
  - `final class SeasonCardDef { String id; SeasonLayer layer; SeasonTrigger trigger; bool isFast; bool night; bool scholarsDiffer; int? maxCompletionsInWindow; Map<String, String> title; Map<String, String>? body; List<String> references; }`
  - `final class SeasonPack { List<SeasonCardDef> cards; static SeasonPack fromJsonList(List<Map<String, Object?>>); List<String> validate(); }` — validation rejects any `isFast` card whose trigger is `WeekdayTrigger(DateTime.friday)` (Bukhari 1985) and any card without `title.en`/`title.ar`/`references`.
  - `bool fastForbidden(HijriDate h)` — 1 Shawwal; 10, 11, 12, 13 Dhul Hijjah.
  - `final class SeasonCard { String defId; CivilDate mizanDay; HijriDate hijri; tz.TZDateTime visibleFrom; tz.TZDateTime visibleUntil; bool isFast; bool optional; bool scholarsDiffer; }`
  - `List<SeasonCard> seasonCardsFor(CivilDate mizanDay, {required SeasonPack pack, required DayClock clock, required List<StatePeriod> periods, required EffectiveEvents events})`
    - Day cards: trigger matched on `hijriDaytime(mizanDay)` / `mizanDay.weekday`; visible `[fajr, nextFajr)`.
    - Night cards (`night: true`, e.g. last-ten nights, suhoor/intention): matched on `hijriDaytime(mizanDay + 1)`; visible `[maghrib(mizanDay), nextFajr)`.
    - `isFast` cards: dropped when `fastForbidden`; coverage `hidden` drops, `optional` sets `optional`.
    - `maxCompletionsInWindow` (Shawwal six): dropped once that many effective `done` events exist for `season:<id>` in the current Hijri month.
  - `bool isLapsed(EffectiveEvents e, CivilDate today)` — no habit credit in the last 7 Mizan days but at least one ever.
  - `SeasonCard? freshStartCard(CivilDate mizanDay, {required DayClock clock, required EffectiveEvents events})` — only when `isLapsed` and the Mizan day is Hijri day 1 or 1 Ramadan; `defId: 'fresh_start'`.

Seed content (`references` exactly as listed; titles in both languages):
- `weekly.json`: `kahf_friday` (Weekday Fri, not fast), `fast_monday` and `fast_thursday` (Weekday Mon/Thu, `isFast`, Tirmidhi 747), `suhoor_monday`/`suhoor_thursday` (`night: true`, fast intention cards the evening before).
- `monthly.json`: `ayyam_al_beed` (HijriDays null [13,14,15], `isFast`, Tirmidhi 761), `new_moon` (HijriDays null [1]).
- `annual.json`: `ramadan_fast` (HijriMonth 9, `isFast`), `last_ten_night` (HijriDays 9 [21..30], `night: true` — matched on the next daytime's Hijri date, so it shows from the Maghrib that opens each of the last ten nights), `eid_taper` (HijriDays 10 [1]), `shawwal_six` (HijriDays 10 [2..30], `isFast`, `maxCompletionsInWindow: 6`, Muslim 1164), `dhul_hijjah_ten` (HijriDays 12 [1..9], `isFast`, `scholarsDiffer: true`, Abu Dawud 2437 / Muslim 1176), `arafah` (HijriDays 12 [9], `isFast`), `ashura` (HijriDays 1 [9,10], `isFast`, Muslim 1134).

- [ ] **Step 1: Write failing tests** (Riyadh, offset 0) — 2027-05-19 (13 Dhul Hijjah) yields no `ayyam_al_beed`; 2027-03-09 (1 Shawwal) yields `eid_taper` and no fast card; Mizan day 2027-02-27 has `last_ten_night` with `visibleFrom` = that day's Maghrib (21 Ramadan is 2027-02-28) and Mizan day 2027-02-26 does not; excused period hides `fast_monday`; travelling marks it optional; `shawwal_six` disappears after 6 done; Friday fast card rejected by `validate()`; `freshStartCard` only for lapsed users on Hijri day 1; content files validate.
- [ ] **Step 2: Run** `dart test test/seasons test/content` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): hijri season cards with fiqh guards`

---

### Task 13: Now queue

**Files:**
- Create: `packages/engine/lib/src/now/{day_context,now_queue}.dart`
- Test: `packages/engine/test/now/now_queue_test.dart`

**Interfaces:**
- Consumes: `expandOccurrences`, `axiomDayFor`, `statePeriodsFrom`, coverage functions, `seasonCardsFor`, `freshStartCard`, `PrayerDay`.
- Produces:
  - `final class DayContext { DayClock clock; CivilDate mizanDay; Map<String, ItemHistory> items; EffectiveEvents events; SeasonPack seasons; PrayerSettings settings; }`
  - `enum Ladder { prayer, criticalIntake, timedTask, timedHabit, timedIntake, season }` (axiom is a banner; Today's list is a separate field — spec §6.1.4).
  - `final class NowCard { Ladder level; ItemRef ref; String occurrenceKey; tz.TZDateTime? start; tz.TZDateTime? deadline; bool optional; bool isJumuah; bool acknowledgeOnly; }` — `acknowledgeOnly` for prayer cards when `logPrayers` is false.
  - `final class TodayEntry { ItemRef ref; String occurrenceKey; double logged; double? target; bool done; }`
  - `final class TodaysList { List<TodayEntry> intake, habits, tasks; int get openCount; }`
  - `final class AxiomBanner { String axiomId; tz.TZDateTime until; PrayerId? pausedFor; }`
  - `final class NowQueue { List<NowCard> cards; TodaysList todaysList; AxiomBanner? banner; PrayerId nextPrayer; tz.TZDateTime nextPrayerAt; bool welcomeBack; bool get showEndCard => cards.isEmpty; }`
  - `NowQueue buildNowQueue(tz.TZDateTime now, DayContext ctx)`

Rules (spec §6.1.4, §6.2, §6.5, §6.11, §6.12):
1. **Prayer cards**: for each prayer whose window (travel-combined when travelling) contains `now`, not hidden by coverage, and with no effective `done`/`madeUp`/`acknowledged` for `prayer:<p>` on this Mizan day. Dhuhr on Friday has `isJumuah = !settings.jumuahAsDhuhr`.
2. **Item cards**: occurrences with `start <= now < end`, no effective `done`/`skipped`/`taken`/`doseSkipped`/`notSure` for the occurrence key, not inside an active snooze (`snoozed` at `t` hides until `t + kSnooze`), coverage not `hidden`. Level: critical intake → `criticalIntake`; task → `timedTask`; habit → `timedHabit`; other intake → `timedIntake`. Critical intake stays until answered or the Mizan day ends.
3. **Anytime occurrences** never become cards; they fill `todaysList` (intake, habits) with `logged` = sum of `amountAdded`/`partial` amounts (or 1 for `done`).
4. **Tasks on Today's list**: untimed tasks picked for this Mizan day (effective `taskPicked` minus `taskUnpicked`, capped at `kTaskPicksPerDay` in pick order) plus tasks whose `deadline <= mizanDay` and not done (not counted against the cap).
5. **During an axiom segment** (not a break): only `prayer`, `criticalIntake`, `timedTask` cards and items whose `allowedDuring` contains that axiom id. Other cards whose `end` is after the segment's axiom end become visible from that end; those whose `end` falls inside the axiom are dropped silently. Banner `until` = axiom end; inside a prayer break, banner `pausedFor` = that prayer.
6. **Season cards** (+ fresh start) are added at level `season`; when non-season cards number `>= kSeasonReplaceThreshold`, each season card replaces the `timedHabit` card with the latest deadline, and that habit moves to `todaysList.habits`.
7. **Order**: by `Ladder` index, then `deadline` (null last), then `occurrenceKey`.
8. **Welcome back**: true when the user has any event ever, has none on this Mizan day, and the latest effective event's Mizan day is `< mizanDay − 1`.
9. `nextPrayer`/`nextPrayerAt`: the first prayer start after `now` (crossing into the next Mizan day's Fajr).

- [ ] **Step 1: Write failing tests** (Riyadh, 2026-12-14; fixture: Work Mon–Thu 07:00–16:00, metformin critical 08:00, vitamin D Window 08:00–11:00, creatine anytime, water measure 3 L anytime, gym habit after work, Quran habit after Asr, doctor task 16:00 with 1 h lead, errand task picked) —
  - 12:00 (Dhuhr break, metformin `taken` at 08:10): cards `[Dhuhr]`, banner `pausedFor dhuhr`.
  - 08:05: cards `[metformin(critical)]` only (vitamin D deferred: its window ends 11:00 inside work → dropped); Today's list has creatine, water, errand.
  - 15:30 (Asr logged): cards `[doctor]` — the task's 1 h lead puts it at 15:00 and timed tasks show during work; the Quran habit (after Asr, deadline Maghrib 17:06) is deferred to 16:00.
  - 16:05: cards `[doctor, Quran, gym]` — doctor (timedTask) first, then Quran (deadline 17:06), then gym (after work, deadline end of Mizan day).
  - No items at all at 13:00: cards `[]` except Dhuhr if not done, `showEndCard` after Dhuhr is logged, `nextPrayer == asr`.
  - Excused, at 16:05: no Asr card; the `quran`-tagged Quran habit is hidden only when `quranInExcused`; an untagged life habit "walk after Asr" still appears (prayer times stay anchors).
  - Fourth picked task does not appear; a deadline-today task appears in addition.
  - Snoozed metformin hidden for 15 min then back.
  - Five timed habits due + one season card → season replaces the latest-deadline habit, which moves to Today's list.
  - `welcomeBack` true after a two-day gap; false on a first-ever launch.
  - Friday 2026-12-18 Dhuhr card `isJumuah`.
- [ ] **Step 2: Run** `dart test test/now` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): now queue with priority ladder and bounded cards`

---

### Task 14: Reward facts and stats

**Files:**
- Create: `packages/engine/lib/src/insight/{reward_facts,stats}.dart`
- Test: `packages/engine/test/insight/{reward_facts,stats}_test.dart`

**Interfaces:**
- Consumes: `pathProgress`, `consistencyFor`, `axiomDayFor`, `EffectiveEvents`, `DayClock`.
- Produces:
  - `final class RewardFact { String templateId; Map<String, Object> args; }`
  - `RewardFact? rewardFactFor(LogEvent completion, {required ItemHistory item, required DayContext ctx, PathDef? path, PathEnrollment? enrollment})` — habits only (null otherwise). First applicable, in order: `rungDone` (`{rung}`), `stepReached` (`{step, of}`), `bestRun` (`{run}` when `currentRun` exceeds the previous `longestRun`), `countSinceRamadan` (`{n}` completions since the last 1 Ramadan, when within the past 12 Hijri months), `countSinceMonth` (`{n}` since Hijri day 1). Deterministic: same inputs → same fact.
  - `final class IntakeDayStat { CivilDate day; double amount; bool met; }`; `List<IntakeDayStat> intakeStats(ItemHistory h, CivilDate from, CivilDate to, EffectiveEvents e)`.
  - `Duration axiomTime(ItemHistory axiom, CivilDate from, CivilDate to, {required DayClock clock, required EffectiveEvents events})` — sum of segments (breaks excluded).
  - `final class TaskStats { int done; int appointmentsKept; int rescheduled; }`; `TaskStats taskStats(Iterable<ItemHistory> tasks, CivilDate from, CivilDate to, EffectiveEvents e)` — rescheduled = revisions that changed a timed task's timing.
  - `final class PrayerConsistency { int withinWindow; int of; }`; `PrayerConsistency prayerConsistency(PrayerId p, CivilDate today, {required EffectiveEvents events, required List<StatePeriod> periods, required DayClock clock})` — last 28 Mizan days not excused; `done` inside the window counts, `madeUp` does not count as within window (muhasabah only, spec §6.4).

- [ ] **Step 1: Write failing tests** — fact precedence (a completion that both finishes a rung and sets a best run returns `rungDone`); non-habit returns null; water stats over 3 days with target 3 L; axiom time for a week with one `axiomOff` day; prayer consistency skips excused days.
- [ ] **Step 2: Run** `dart test test/insight` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): reward facts and per-kind stats`

---

### Task 15: Notification plan

**Files:**
- Create: `packages/engine/lib/src/notify/notification_plan.dart`
- Test: `packages/engine/test/notify/notification_plan_test.dart`

**Interfaces:**
- Consumes: `DayContext`, `expandOccurrences`, `axiomDayFor`, coverage.
- Produces:
  - `enum NotificationChannel { critical, task, adhan, digest, axiom }` (this order = priority).
  - `enum InterruptionLevel { passive, active, timeSensitive }`
  - `final class PlannedNotification { String id; NotificationChannel channel; tz.TZDateTime at; String templateId; Map<String, String> args; ItemRef? ref; String? occurrenceKey; InterruptionLevel level; bool exact; }` — `id` is stable for the same occurrence and channel (so rescheduling is idempotent).
  - `final class NotificationPrefs { Map<PrayerId, bool> adhan; List<PrayerId> digestAfter; bool axiomStartReminder; bool calmMode; }` with `toJson`/`fromJson` and defaults `adhan` all false, `digestAfter [fajr, dhuhr, maghrib]`, `axiomStartReminder false`, `calmMode false`.
  - `List<PlannedNotification> planNotifications({required tz.TZDateTime from, required DayContext Function(CivilDate mizanDay) contextFor, required NotificationPrefs prefs, Duration horizon = kNotificationHorizon, int budget = kNotificationBudget})`
    - critical intake: at occurrence start (`timeSensitive`, `exact`), follow-up at `+kCriticalFollowUp` (`timeSensitive`, `exact`); template `reminder.generic` unless `showNameOnLockScreen` (`reminder.named`, arg `name`).
    - timed tasks: at `start` (already includes `reminderLead`) — `active`.
    - adhan: at each enabled prayer start — `timeSensitive`, `exact`; never while excused.
    - digests: at `prayerStart + kDigestDelay` for each `digestAfter` prayer — `passive`; arg `count` = timed habits + timed non-critical intake + Today's list open items due before the next digest; skipped when `count == 0`; graduated habits excluded.
    - axiom start reminders only if enabled.
    - `calmMode`: only critical, task, adhan.
    - Only instants in `[from, from + horizon)`; sorted by channel priority then time; truncated to `budget`; final list sorted by time.

- [ ] **Step 1: Write failing tests** — budget 64 keeps all critical items over a 48 h window crowded with 100 digests/adhans; ids stable across two calls; excused suppresses adhan; calm mode drops digests; digest count 0 skipped; lock-screen template generic by default.
- [ ] **Step 2: Run** `dart test test/notify` — Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** — Expected: PASS.
- [ ] **Step 5: Commit** `feat(engine): prioritized notification plan within iOS budget`

---

### Task 16: Engine API surface and full verification

**Files:**
- Modify: `packages/engine/lib/mizan_engine.dart` (export every public type above, nothing from `src/` internals beyond them)
- Create: `packages/engine/test/scenario_test.dart`

**Interfaces:**
- Produces: the complete `package:mizan_engine/mizan_engine.dart` surface consumed by plans 02–04.

- [ ] **Step 1: Write a scenario test** — simulate the owner's fixture (Task 13) across 3 Mizan days with events appended through `DayClock.stamp`: a gym habit gets credit, a reserve is used on a missed day, a sick day removes Work, a made-up Qiyam credits the previous night, Today's list water reaches 3 L, and `planNotifications` returns ≤ 64 items with metformin first.
- [ ] **Step 2: Run** `cd packages/engine && dart analyze && dart test` — Expected: no analyzer issues; all tests PASS.
- [ ] **Step 3: Run** from root `flutter analyze` — Expected: no issues.
- [ ] **Step 4: Commit** `test(engine): end-to-end scenario across three mizan days`
