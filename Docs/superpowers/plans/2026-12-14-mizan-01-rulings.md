# Plan 01 — Executor Rulings and Carry-Forward

Plan 01 (Foundation & Engine) was executed with subagent-driven development: 16 tasks, a review per task, and a final review of the whole branch with one fix wave. Where the plan was ambiguous, wrong, or in conflict with the spec, the executor made a ruling and kept going. Every ruling is listed below with its cost if it turns out wrong. The spec stayed the binding authority throughout.

Result: `packages/engine` has 251 tests passing, and `dart analyze` and `flutter analyze` both report no issues. Commits span `2ed6140..d8a2619` on `reboot`.

## Environment

| # | Ruling | Cost if wrong |
|---|---|---|
| R1 | `sdk: ^3.12.0` instead of `^3.13.0`. The build machine is Windows with Flutter 3.44.4 / Dart 3.12.2, and every dependency accepts it. | Bump one line per pubspec. |
| R2 | `swift-final` is an annotated tag on `main`, so `git push --follow-tags` carries it. | Push the tag by hand. |
| R3 | Tests take prayer boundaries from `computePrayerDay` rather than hard-coded minutes. The reference table is only accurate to ±2 minutes. | None. |
| R10 | Dubai sunrise is asserted at ±3 minutes. `adhan_dart`'s `dubai()` applies the official −3 minute sunrise adjustment, which Aladhan leaves out. | Dubai sunrise 3 minutes early. This is the conservative direction, because the Fajr window ends earlier. |

## Items, occurrences, axioms

| # | Ruling | Cost if wrong |
|---|---|---|
| R11 / R57 | Untimed one-off tasks roll forward until done. Timed one-off tasks (appointments) are due only on their date; plan 04 adds a reschedule helper. | A missed appointment would vanish instead of returning daily. |
| R13 | Linked repeats protect against cycles: a cycle or a missing target means not due. | None. |
| R14 | `expandOccurrences` skips axioms. Axioms are banners, expanded by `axiomDayFor`. | The day view needs both calls (it already makes them). |
| R15 | Any timed occurrence with `end <= start` is dropped for that day. | Rare items silently skipped. |
| R16 | "After X is done" triggers from the first effective `done` of X that Mizan day. | Trigger time off when X is done twice. |
| R18 | Occurrences are sorted by item, then by timing index. | None. |
| R19 | Prayer anchors wrap into the Mizan day. "Fajr − 30" resolves to the next Fajr − 30, which is how suhoor is expressed. An "Isha → Fajr" window ends at the next Fajr. "Maghrib + 90" with no deadline stays open until the day ends. | Anchored items shift by a day. |
| R21–R23 | Each axiom timing is one block. Prayer breaks are cut for each prayer whose start falls inside the block (including the next Fajr, for night shifts). A user-set `breakAt` is used only when it falls inside both the prayer's window and the block. "After work" means the end of the last block. | Breaks misplaced for unusual schedules. |
| R56 | Prayer breaks are part of the axiom, so items that wait for the axiom also wait through its breaks. | Items hidden during breaks that could have shown. |
| R75 | A habit is not due on a day when every timing it has cannot happen. Examples: "after work" on a non-work day or an `axiomOff` day, and "after gym is logged" with no gym logged. This fixes reserves draining every weekend for "gym after work". | Anchored habits never register a miss. |

## Grace, consistency, state periods

| # | Ruling | Cost if wrong |
|---|---|---|
| R4 / R12 | `creditedOn` is the single credit rule, used by repeat evaluation, consistency, paths, facts, stats and Today's list (R83). | None. |
| R5 | A reserve keeps a run alive but does not add to it. `reservesLeft` shows the new Hijri month's refill based on the current unit's first day. | Run lengths off by the number of reserves used. |
| R24 | A state period ends at the earlier of `stateEnded` and `plannedEndUtc`. A period covers the whole Mizan day it touches. Coverage is the strongest across overlapping periods, and an item the user removed from a period's scope is uncovered by that period. | Coverage edges a day early or late. |
| R25 / R36 / R37 / R76 | A week or month is credited when it reaches the rule's count. Each day uses the unit of the habit version in force that day, so edits never rewrite history. A week or month cut short by a start, end or pause counts only if completed, and is never a miss. A completed week or month is always eligible. An uncompleted one is ineligible if any of its days falls in a state period. Day units are unchanged. | Consistency numbers differ around edits and excused days. |
| R27 | A night wird made up between Fajr and Dhuhr credits the previous night, for items tagged `night` or anchored at Isha (Muslim 747). **Amended (plan 05 final review):** a make-up now applies only to items tagged `night`. | — |
| R28 | Runs and totals walk the full history from the first version's start date. | — |
| R87 | Monthly-Hijri habits (for example Ayyam al-Beed) use Hijri-month units. | — |
| Accepted | Monthly habits refill reserves almost every month, because the Gregorian 1st usually lands in a new Hijri month. This is lenient by design. | Monthly runs rarely break. |

## Paths

| # | Ruling | Cost if wrong |
|---|---|---|
| R6 / R7 | `pathProgress` takes `item`, and `stepUpEligible` takes `events`. Both are extra parameters beyond the plan's signatures. | One parameter to drop. |
| R8 | Head start counts real history from 28 days before enrollment, never invented history. | — |
| R30 / R31 / R34 | Path JSON schema as implemented. Seeds get quarter steps. Custom paths get monthly frequency ladders with floors `[floor, 2×floor]`, and plan 05 supplies their copy. | — |
| R32 / R45 | Cumulative rungs sum logged amounts. A `done` with no amount counts as the floor in force on that day. A `stepUpAccepted` event must carry `amount` = the new floor. | Retroactive inflation if events lack `amount`. |
| R33 / R38 / R46 | Steps never decrease within a rung. Frequency rungs count the whole current calendar period. Cumulative overshoot carries into the next rung. | — |
| R35 | Graduation's 6 weeks are counted from the habit's first start date. | — |
| R47 | Paths are habits-only, a code guard enforcing red line 4. | — |

## Seasons

| # | Ruling | Cost if wrong |
|---|---|---|
| R39 / R89 | Season JSON schema. Parsers reject unknown keys (except `x-review`) and require `isFast` and `night` explicitly. Worship paths tagged quran or fast must declare ceilings. | Content typos fail loudly instead of silently disabling fiqh guards. |
| R40 | References were added for seed cards the plan left without one: Kahf "Sahih al-Jami 6470", Ramadan "Quran 2:183", last ten "Bukhari 2017", Eid taper "Muslim 1164", Arafah "Muslim 1162", new moon "Tirmidhi 3451", suhoor "Bukhari 1923". Every seed card is marked `x-review: scholar`. **Superseded:** the references are now those of fiqh decisions D6 and D7 ([decisions](../../fiqh/2026-12-14-decisions.md)). | Fixed in scholar review (plan 05 / release gate). |
| R41 / R42 / R86 | Suhoor and intention cards are fast prompts that target the next day: hidden while Excused, and dropped when the next day is a forbidden fast day or in Ramadan. | — |
| R43 / R82 | The fresh-start card is shown only to lapsed users: no habit activity in 7 days, at least one ever, and no state period in that window. | — |
| R44 | Shawwal six counts completions within the Hijri month. | — |
| R54 | At most one fast card per day; the highest layer wins (annual > monthly > weekly). `dhul_hijjah_ten` covers days 1–8, because Arafah has its own card. | — |
| R81 | Season cards have tags. `kahf_friday` is tagged `quran`, so it follows the "Quran while excused" setting. | — |

## Now queue

| # | Ruling | Cost if wrong |
|---|---|---|
| R48 | Graduated habits get no card of their own; they stay loggable on Today's list. | — |
| R49 / R64 / R83 | Today's list amounts are summed over the item's period. A habit entry counts as done by the credit rule, and `taken` counts as done. | — |
| R50 | Untimed tasks enter Today's list only when picked (up to 3) or when a deadline task is due that day. | — |
| R51 | During an axiom, other timed items wait until it ends. An item whose window closes inside the axiom is dropped quietly, with no event written. | — |
| R52 | A season card on a full day with no habit card left to replace is still added. | One extra card on rare days. |
| R63 | Combined prayers while travelling are shown in prayer order (Dhuhr before Asr). | — |
| R65 | No Jumu'ah card while travelling; it shows as Dhuhr. **Flagged for scholar review.** **Superseded by fiqh D2:** on the road Friday shows Dhuhr; staying in a city it shows Jumu'ah ([decisions](../../fiqh/2026-12-14-decisions.md)). | Fiqh. |
| Kept | A timed task card's deadline is its occurrence end (time plus grace). The UI shows the item's own time. | UI must not show the deadline as the appointment time. |

## Facts, stats, notifications

| # | Ruling | Cost if wrong |
|---|---|---|
| R58 / R74 | Facts compare the state before and after the completion. Facts are given only for effective completions of that habit. "Best run" needs a run of at least 2. | — |
| R72 | "N since Ramadan" applies in Ramadan, Shawwal and Dhul Qadah. Other months use "N this month". | — |
| R60 / R61 / R73 | Intake amounts per Mizan day. Reschedules are measured against the last timed version. Axiom hours exclude sick days. | — |
| R62 / R77 | Prayer consistency skips excused days and counts only from the user's first day, so a new user isn't shown "5 of 28". | — |
| R66–R71 / R90 | Notification-plan rules: critical alerts with one follow-up using the same template, so names stay off the lock screen by default. Digests respect state coverage and exclude graduated habits. Ids are stable. `digestAfter` is de-duplicated. | — |
| Owner | **Notification budget order: medicine first** (critical > tasks > adhan > digests), as decided by the owner on 2026-12-14. | — |
| R78 / R79 | Polar resolution is `aqrabBalad`. Every `DayClock` instant is normalized to the location's zone before the day and Hijri date are computed. | — |
| R80 | Engine contract: `DayContext.events` is the complete effective history. | See plan 02 below. |
| R84 / R85 / R88 / R91 | Event lookups are indexed. Instants are stored as plain UTC. There is one settings source (`clock.settings`) and one `weekStartOf` helper. `copyWith(asr:)` resets travel combining only when the madhab actually changes. | — |

## Carry-forward

**Plan 02, before Task 1: engine "Task 0".**
- **Polar winter crash:** `computePrayerDay` still throws "Unordered prayer times" in Tromsø and Murmansk from mid-November to mid-January (except around the solstice) and in Longyearbyen on 107 days a year, because Asr is unreachable when the sun barely rises. Reykjavik with `middleOfTheNight` throws on summer days. Fix by falling back (for example, step the latitude toward 65° until the times are ordered). Add tests that run every day from November to January for Tromsø, Murmansk and Longyearbyen, and Reykjavik's summer.
- **`taskStats`:** it receives only tasks, so a task anchored "after work" can never count as kept. Pass the full item map.

**Plan 02:**
- **Task 3:** `DayContextLoader` must provide the **complete** event history (R80). Keep one `EffectiveEvents` in memory, load it once, and append on new events. This replaces the 62-day window; resolving 53k events takes about 26 ms.
- **Task 2:** decode persisted `Item` / `LogEvent` JSON with defaults before any new field is added. Give same-day item revisions an explicit tie-break by revision number.
- `stepUpAccepted` events carry `amount` (R45). `plannedEndUtc` is written with `toUtc().toIso8601String()`.
- **Engine API changes since the plan text:**
  - `DayContext` has no `settings`.
  - `isLapsed` and `freshStartCard` take `periods` (and `clock`).
  - `axiomDayFor` requires `weekStart`.
  - `pathProgress` takes `item`, and `stepUpEligible` takes `events`.
  - `taskStats` takes `clock`.
  - New exports: `weekStartOf`, `plainUtc`, `excusedOn`, `axiomExceptionOn`, `NaturalUnit.hijriMonth`, `PathDef.toJson`, `SeasonCardDef.tags`.
- **Machine:** this Windows machine has no Android SDK, Xcode or Visual Studio. The `flutter build apk` and `flutter build ios` verification steps cannot run here.

**Plans 03 and 04:**
- **Timed tasks:** show the item's own time, not `NowCard.deadline`.
- **Night habits:** yesterday reads as missed until the make-up is logged.
- **Prayer cards:** decide whether Snooze and Skip appear on them (the engine ignores both for prayers).
- **Travelling:** align the four definitions of "travelling" (now / day start / any overlap / event time).
- **Excused:** decide the banner wording during prayer breaks.

**Plan 05 and release:**
- Scholar review: R40 references, R65 Jumu'ah while travelling, every `x-review: scholar`.
- Native-Arabic review of seed titles, which use simplified number agreement.
