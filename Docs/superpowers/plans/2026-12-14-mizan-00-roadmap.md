# Mizan Reboot — Plan Roadmap

**Spec:** `Docs/superpowers/specs/2026-12-14-mizan-reboot-design.md`
**Research:** `reports/Habit app retention psychology.md`
**Branch:** `reboot` (the Swift app stays on `main`, tagged `swift-final`)

The spec is one product but several subsystems, so it is built through a sequence of plans. Each plan ends with working, tested software. Plans 01–03 are written in full. Plans 04–06 are scoped here and get written with `superpowers:writing-plans` only after the owner's prototype review, because their details depend on it (plan 04) or on plan 01's final content schemas (plans 05–06).

| # | Plan | Status | Depends on | Ends with |
|---|---|---|---|---|
| 01 | Foundation & Engine — `2026-12-14-mizan-01-foundation-engine.md` | Done (built on branch `reboot`) | — | Flutter workspace; `mizan_engine` fully tested (prayer, Mizan day, items, occurrences, axioms, grace, paths, seasons, Now queue, facts, stats, notification plan) |
| 02 | Data Layer & Services — `2026-12-14-mizan-02-data-services.md` | Done (built on branch `reboot`) | 01 | Drift event log, repositories, live Now queue, location, notifications, backup, l10n scaffold |
| 03 | Visual Prototype — `2026-12-14-mizan-03-visual-prototype.md` | Done (reviewed; retired in plan 06 Task 11, tag `prototype-final`) | 01 | Clickable prototype + screenshots + `Docs/prototype/REVIEW.md` → **STOP for owner review** |
| 04 | Design System & Screens — `2026-12-14-mizan-04-design-system-screens.md` | Done (built on branch `reboot`) | 02, 03, **05** + owner feedback | The real app on both platforms |
| 05 | Content Library — `2026-12-14-mizan-05-content-library.md` | Done (built on branch `reboot`) | 01 | Full paths, seasons, presets and copy in AR + EN |
| 06 | Widgets, Platform Polish & Release Prep — `2026-12-15-mizan-06-widgets-platform-release.md` | Part A done on the PC (Tasks 1-12, final review passed; rulings in `2026-12-15-mizan-06-rulings.md`); Part B (Tasks 13-14) waits for the Mac (Xcode) | 04 | Widgets, adhan audio, accessibility and performance pass, release checklist |

## Gate: owner prototype review (after plan 03)

The executor stops after plan 03 Task 6. The owner runs the prototype, answers the questions in `Docs/prototype/REVIEW.md`, and exports their chosen design tokens to `Docs/prototype/chosen-tokens.json`. Then plan 04 is written from those answers.

## Scope of plans 04–06 (for whoever writes them)

**04 — Design System & Screens** (spec §6.2–§6.7, §6.9–§6.10, §6.12–§6.13, §6.16–§6.19)
- `MizanTokens` as a `ThemeExtension` built from `Docs/prototype/chosen-tokens.json`; sky ambient from the prototype; light/dark; RTL; type and spacing scales; replace the interim `CLAUDE.md` design section.
- App shell and navigation; Now screen; day view; Today's list; reward moment and haptics.
- Item editor: kind → name/preset → **"Does this have a time?"** → timing (anytime / fixed / window / after an event, with anchor pickers) → repeat → kind-specific fields (amount type, target, quick-adds, Critical switch, habit class, deadline, reminder, allowed during axioms).
- Axiom setup with prayer-break rules; axiom exceptions (off today, different hours, exception periods).
- Task list and daily picks (cap 3); path library, enrollment with floors, step-up offers, graduation offer; state period controls (Excused / Sick / Travelling with scopes).
- Onboarding (spec §6.16) with permission-on-first-need; prayer settings; Hijri offset; notification digests; Calm mode; wellbeing check; data screen (export/import/delete via plan 02's `BackupService`).
- Muhasabah review and stats screens (spec §6.13).
- Widget tests per screen, golden screenshots in AR/EN × light/dark, integration smoke test on iOS simulator and Android emulator.

**05 — Content Library** (spec §6.8, §6.11, §6.19)
- All starter paths listed in spec §6.8 and the custom generator's copy; all seasons in §6.11 (weekly, monthly, annual, Eid taper, Ramadan reshaping — suhoor and iftar are expressed with existing anchors: `AnchorOffsetRef(PrayerStartAnchor(fajr), −offset)` and `PrayerStartAnchor(maghrib)`); intake/habit/task presets (common supplements, water, medicine units, errands); notification wording rotations; fact templates.
- Every worship item carries collection + number references and an `x-review: scholar` marker; every Arabic string an `x-review: native-arabic` marker. Content validation tests from plan 01 must pass for every file.

**06 — Widgets, Platform Polish & Release Prep** (spec §6.15, §7.6–§7.9, §8)
- Home widgets via `home_widget` + WidgetKit (SwiftUI) + Android Glance: next item with interactive Done (never for critical intake), Today's list quick ticks and water quick-add, next-prayer countdown.
- Adhan audio after the license check; boot/time-change rescheduling verified on device; OEM battery-optimization guidance screen.
- Accessibility audit (screen readers in AR/EN, large text, reduce motion), performance pass (cold start, Now queue recompute cost), data-safety drills (kill during import, migration backup).
- `Docs/release/CHECKLIST.md`: privacy labels ("Data Not Collected"), Play exact-alarm declaration, Time Sensitive entitlement, scholar review, native-Arabic review, hadith wording verified against a reliable source. (Public release itself is a separate step after M1 — spec §8.)

**M2 (Apple Watch, Live Activities) and M3 (integrations)** get their own specs later.
