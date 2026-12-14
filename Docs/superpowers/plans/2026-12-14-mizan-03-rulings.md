# Plan 03 — Executor Rulings and Carry-Forward

Plan 03 (Visual Prototype) was executed with subagent-driven development: 6 tasks, a review per task, and a final whole-branch review followed by one fix wave. The prototype lives in `prototype/`, runs on the real engine, and is never shipped. The owner reviews it through `Docs/prototype/REVIEW.md`, and plan 04 is written from the answers and the exported tokens.

**Machine note:** it was built on Windows with no iPhone simulator and no Android emulator. The screenshots are rendered by the app's own test renderer at phone size with the real fonts. One live run happened in Chrome. **It has not been run on a phone yet.**

## Rulings

| # | Ruling | Cost if wrong |
|---|---|---|
| Q1 | The prototype also targets **web**, so it runs in Chrome on this machine. | — |
| Q2 / Q13 | Screenshots come from a `capture`-tagged test suite: 390×844 logical px at 2× scale, with the real bundled fonts. One extra live Chrome screenshot proves the app launches. | Slight differences from a real device (shadows, blur, safe areas). |
| Q3 | No `google_fonts` package (its current version needs Flutter 3.47). The OFL fonts are bundled instead: IBM Plex Sans Arabic, Readex Pro, Noto Naskh Arabic, IBM Plex Sans, Noto Serif. | — |
| Q5 | Every color, including all sky stops, lives in `prototype/lib/tokens.dart`. A test scans for colors anywhere else. | — |
| Q6 | Export opens a dialog showing the JSON, with a Copy button. On web there is also a Download button, which downloads only on request. The owner saves the file as `Docs/prototype/chosen-tokens.json`. | — |
| Q7 / Q8 | Prototype strings live in `prototype/lib/strings.dart` (English and Arabic). State is plain `ChangeNotifier`, with no Riverpod. | Throwaway; don't copy. |
| Q10 | Prayer cards have no Skip or Snooze, only "See whole day". The engine keeps the ladder order, so medicine waits behind an unprayed prayer. **The owner decides this in REVIEW.md.** | — |
| Q11 | A timed task card shows the item's own time, never the grace-extended deadline. | — |
| R-A | Each card accepts only one action while it is animating away. Without this, a Skip tapped during the fly-off also logged a done. | — |
| R-B | Prayers kept "as anchors only" log `acknowledged`, not `done`. | — |
| R-C | On an excused day, the day view draws prayer times as neutral anchors: no accent, no title, no break note, and no state label anywhere. | — |
| R-D / R-E / R-F | The day view has a pure, memoized layout. A span ending at next Fajr reads "until Fajr". Items outside the Mizan day are not drawn. The view follows the scrubber. | — |
| Task 2 | Text is never placed directly on the sky gradient, only on card surfaces. The glass card style keeps contrast at 4.5:1 or better (it is 92% opaque). | — |
| Task 3 | The reward moment keeps its words when the OS reduce-motion setting is on (`AnimationBehavior.preserve`). | — |
| F1 | The welcome card never sits above an open prayer (red line 1). | — |
| F4 | An unanswered critical dose becomes a quiet, passive **"Missed dose?"** card 30 minutes after its time (spec §6.6). In Arabic it asks whether the dose at that time was taken. | Copy conflict: "Missed" is the spec's own word, and plan 04 must decide it. |
| F5 | A one-line "Next:" strip under the card shows what comes next (spec §6.2). | — |
| F6 / F7 / F8 | • Tasks get a non-check mark.<br>• The Today's list card disappears once nothing is open.<br>• A measure item at its target shows as done.<br>• The day view's tray leaves out items that already have a timeline row. | — |
| F9 | App-level localization makes sheets and dialogs RTL in Arabic. The separator is chosen by digit style: "،" next to Arabic digits, never "·". | — |

## Carry-forward to plan 04 (do not copy these prototype patterns)

- **Patterns to replace:**
  - **Localization:** use app-level localization (`AppLocalizations`), not per-screen `Directionality`.
  - **Tokens:** read them through `Theme.of(context).extension<MizanTokens>()` (as CLAUDE.md requires), not passed down by constructor.
  - **No `occurrenceKey` parsing in the UI:** the engine should expose the timing index.
  - **No fixture globals:** cards must not read fixture globals.
  - **Colors and curves:** no `ColorScheme.fromSeed` colors; animation curves become tokens.
- **Copy rules:**
  - Never put a middle dot "·" next to Arabic digits, because it reads as zero. Use "،".
  - Arabic copy needs a native review.
- **Prayers and cards:**
  - Anchor-only prayers log `acknowledged`.
  - On prayer cards, the owner decides Snooze, Skip and "Not yet".
  - The reward moment is too short to read a fact (owner question).
  - The work banner wording must work for any commitment name.
- **Intake:**
  - An anytime critical intake on Today's list needs Taken / Skipped / Not sure, not a one-tap tick.
  - "Allowed during work" may be needed (Vitamin D never appears on the Now screen on workdays).
- **Day view:**
  - Route transitions go through motion tokens.
  - Overlapping axioms, and a `breakAt` gap drawn away from its prayer.
  - Compress the night (owner question).
- **Sky:** the blend assumes every period lasts over 20 minutes; handle shorter periods near the poles.
- **Missed-dose timing:** the passive card triggers from the occurrence start, which includes any reminder lead. In plan 04 it must trigger from the dose's own time.
- **Owner answers:** everything in `Docs/prototype/REVIEW.md` feeds plan 04, together with `Docs/prototype/chosen-tokens.json`.

## Process note

While stopping the Chrome smoke-run server in Task 6, the implementer killed every `dart.exe` process on the machine. That may have restarted the owner's VS Code Dart analyzer. No code was affected.

## After the review gate (2026-12-14, owner delegated the review to Claude)

- **Redesign.** The owner rejected the Material look and asked for designs researched from real designers. The prototype was re-skinned as "Clay and Sky" (`Docs/design/2026-12-14-design-direction.md`). The tokens in `Docs/prototype/chosen-tokens.json` came from the knobs panel's real Export. The answers to all 22 review questions are in `Docs/prototype/REVIEW.md`.
- **Fiqh.** D1–D9 were implemented in the engine, from Ibn Baz and Ibn Uthaymeen only (`Docs/fiqh/2026-12-14-decisions.md`).
- **Android.** The first real build found Gradle 9.1.0 too old for AGP 9.1.1, so the wrapper is now 9.3.1. The app and the prototype both run on an Android 17 emulator on the PC.

Carried to plan 04:
- **End card:** put the next prayer's time on the card itself, and drop the repeated "Then:" line.
- **Habit facts:** show a habit fact as one quiet line on the next screen. Habits only.
- **Vitamin D rule:** an item whose whole window falls inside a commitment moves to Today's list when the commitment starts.
- **Missed-dose question:** retire it once the next dose of the same medicine is answered.
- **Text size past 2×:** the tightest Now screen scrolls instead of shrinking.
- **Travel UI:** write `travelMode` and the planned end. Change mode by ending one period and starting another, which the engine now guards against same-instant ties.
- **Combining while Staying:** offer a manual "combine today" action. Stats already credit combining for a non-resident traveller.
- **Sha'ban guard:** also count a regular faster who logs those fasts only through their own habit.
- **Engine helper for occurrence timing:** the prototype still splits `occurrenceKey` in `card_shell.dart`.
