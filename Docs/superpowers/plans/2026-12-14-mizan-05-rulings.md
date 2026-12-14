# Plan 05 — Executor Rulings and Carry-Forward

Plan 05 (Content Library) was run with subagent-driven development. Each of its 6 tasks had a review, with fix rounds as needed. A final whole-branch review was followed by one fix wave, and then a scoped re-review, which found every item addressed. Commits 0b7f593..6db18bf. Test counts at close: engine 402, app 101, prototype 123; analyze is clean.

Every worship ruling is sourced only from Ibn Baz, Ibn Uthaymeen or alifta.gov.sa. The sources are listed in `Docs/fiqh/content-sources.md`.

## Rulings

| # | Ruling | Cost if wrong |
|---|---|---|
| R1 | Task 1 created every content file as a minimal valid stub, and later tasks filled them. | None |
| R2 | The year-check helper got a bite test of its own. | One small test |
| R3 | The `muhasabah` notification copy was written ahead of the engine template (plan 04 Task 1). | An unused rotation until plan 04 |
| R4 | The Fajr Sunnah is exempt from the disliked time between Fajr and sunrise (tag `fajr_sunnah`, Muslim 723, Ibn Baz). The four rak'ahs before Dhuhr are anchored after Dhuhr starts. | A rawatib preset at the wrong time |
| R5 / R14 | Duha runs from sunrise+30 (Ibn Uthaymeen, the later estimate) to Dhuhr−30 (Ibn Baz, Majmu' 30/56). The engine's first disliked window ends at sunrise+30. | A narrower Duha window |
| R6 | The White Days path counts per Hijri month (`NaturalUnit.hijriMonth` frequency rungs). | — |
| R7 | Tasbih cites Muslim 596 (33/33/34) and Muslim 597 (33×3 plus tahlil). | — |
| R8 | The year-check helper gives `fajr_sunnah` a narrow exemption, inside [Fajr, sunrise) only. | One tag |
| R9 (revised) | On a frequency path, a floor is the count in the habit's own repeat (for example gym 1–4 a week). | UI wording |
| R10 | Tasbih after prayer stays due while Excused, because dhikr is allowed (Ibn Baz fatwa 17257). | The user can add it to the Excused scope |
| R11 | `walking_steps` counts days per week. The daily step goal is the item's own target (6000). | One path re-authored |
| R12 | «بعد العشاء» becomes «بعد صلاة العشاء». The old wording reads as "after dinner". | — |
| R15 | Multi-day Hijri repeat (`MonthlyHijriRepeat.days`). White Days floors are [13], [13,14] and [13,14,15]. | An engine schema addition (legacy `day` still parses) |
| R16 | Monday/Thursday fasting is Monday-only at floor 1. A generic test checks that each preset's repeat count equals the path's first floor. | — |
| R17 | Suhoor and iftar serve the prayer day their start resolves on, not the civil midnight. | A fast prompt on Eid at high latitude |
| R18 | The digest copy keeps `{names}`. Plan 04 Task 1 supplies the names and never includes critical intake (red line 4). | One copy edit |
| Final review | Fast and timing fixes: voluntary fasts are held in Ramadan; a crossed Duha window is absent that day (far north); every path can be finished at its top floor; a night make-up applies only to items tagged `night`; the fast guard applies per timing. | — |
| Final review | Content fixes: the "Friday du'a" card; the Eid al-Fitr takbir is a night card from the eve; `khatmaPlan` has preconditions; habit presets have `amountType`; `kTagFajrSunnah` is in the engine. | — |
| Open | How long the disliked window before Dhuhr lasts. It is 10 minutes now; Ibn Baz gives 15–30. This is a question for the scholar review. Duha already ends at Dhuhr−30. | A voluntary prayer suggested up to 20 minutes into a disliked time |
| Accepted | Qiyam's top rungs take long at floor 10. Plan 04 phrases rungs from the floor. | — |

## Carry-forward to plan 04

**Task 1 (engine), at the start of the task:**
- `gym_visits` floors become `[1,2,4]` in the path and the preset. Update the `path_def_test` expectation. Bound the permanent "every path can be finished" test to 120 days or fewer. The top rung (15 a month) cannot be reached at 3 a week.
- Amend plan 01 rulings R27: a make-up applies only to items tagged `night`.
- These rules are already written into the plan 04 text:
  - digest names never include critical intake;
  - a counted day stops prompting;
  - no lone-Friday fast for habits, with the Muslim 1144 exception.

**Task 4 (Now):**
- One "After [prayer]" card for the habits anchored after that prayer.
- One card per fast, merging the season card and the enrolled habit.
- `new_moon` and `monthly_recap` shown as one card.

**Task 7 (editor):**
- Name items in the user's language, because `toItem` uses `title['en']`.
- The disliked-time note exempts `fajr_sunnah` inside [Fajr, sunrise).
- A "night wird" toggle sets the `night` tag.
- Consider `tick` for the 2-rak'ah Sunnah presets.
- Pluralize `{unit}` in English ("1 visits").

**Tasks 5 and 13:**
- `{prayer}` and `{rung}` arrive as ids and must map to display names.
- `{names}` arrives as a JSON list.
- `{run}` has no unit.

**Task 15:** monthly and season recaps leave out Excused days.

## Deferred minors (later)

- `_strict` is duplicated, and the `{en,ar}` maps accept extra keys.
- The White Days ceiling is an average-rate note.
- Odd rak'ah step counts (7, 11, 21, 63).
- Arabic polish: «الهدف:/المرحلة:» read like form labels.
- The Muslim 723 ledger row has a second URL.
- Taraweeh shows on the night an Excused period ends.
- The calendar test uses its own `fastForbidden` oracle.
- The Ashura card says "before or after", but it triggers only on 9–10 Muharram.
- A White Days month counts as kept after one fast at floor 3 (deliberate).
- Stale `MonthlyHijriRepeat(int day)` in the plan 01 doc.
- The banned-word substring check matches «تقبل» inside «مستقبل».
- The muhasabah variant says "Evening".
- The prototype's broad Arabic regex.

## Still owed before release

A native-Arabic review and a scholar review of all content (`x-review` markers), including the new Eid and Friday wording.
