# Mizan: product analysis and market research brief

**For:** a Claude session working as Mizan's product analyst and market researcher.
**From:** the engineering session, 2026-12-18, at the owner's request.
**Your output feeds:** the owner's scope decision, then the Claude Design overhaul, then the engineering plan that builds it.

---

## 1. The question

Mizan is built deep. The owner, after seeing it run, said:

> "To be honest, I'm second questioning the pardons and the useless depth that this app has."

Answer one question with evidence:

**Should Mizan keep its depth, keep it but manage it better (layering, progressive disclosure, sensible defaults), or cut down to a small set of features that are excellent and built to last?**

Then turn the answer into a concrete feature-by-feature verdict that a designer and an engineer can act on.

If "pardons" is unclear to you, ask the owner what they meant before you rely on it. It may mean the grace system (excused states, reserves, make-up windows), but don't assume so.

## 2. You are free to research, and expected to

- Search the web and run deep research as much as the question needs.
- Look at apps that have real depth, and find out how they manage it. Did they keep it, hide it, or cut it? What happened to retention, reviews and growth when they did?
- Look at apps that won by doing very little, very well, and at what made them last.
- Read the research on feature bloat, progressive disclosure, onboarding drop-off, choice overload and long-term retention in habit, planner and religious apps.
- Study the Muslim app market directly: what exists, what users praise, what they complain about, and where the gap is.

Some starting leads. They are only leads; follow the evidence, not this list.
- **Muslim apps:** Muslim Pro, Pillars, Athan, Quran.com, Tarteel.
- **Habit apps:** Streaks, Habitify, Loop Habit Tracker, Finch, Fabulous, Atoms.
- **Planners:** Things 3, Todoist, Structured, Tiimo, Sunsama.
- **Medication:** Medisafe.

**Sources:**
- Cite every claim with a link.
- Prefer primary sources: studies, developer posts and talks, store listings, changelogs, public metrics.
- Store reviews and Reddit threads are welcome as user voice; label them as anecdote.
- Mark clearly what is evidence and what is your judgment.
- The owner rejects work that is just Claude's own opinion. Ground the recommendation in what you found.

## 3. What Mizan is

Read these in order. The spec is the full truth; this section is the short version.

1. `Docs/superpowers/specs/2026-12-14-mizan-reboot-design.md`, the product spec (about 480 lines). §1–3 give the intent; §6 is every feature.
2. `reports/Habit app retention psychology.md`, the research the spec was built on: habit formation, gamification decay, grace and lapses, worship and motivation.
3. `Docs/app/screens/`, 53 screenshots of the current build in Arabic and English, light and dark. The visuals are placeholder and will be redesigned, so judge features and flows, not looks.
4. `Docs/Mizan Full PRD.md`, the previous, failed version of the app: an iOS planner with AI and points. It shows what was already tried.

**Summary.** A Muslim-first day planner and life tracker for iPhone and Android, in Arabic and English. Prayer is the top of the day; everything else is arranged around it. The home screen answers one question, "what do I do now?", one card at a time, and the queue always ends ("Done until Maghrib"). Everything stays on the phone: no accounts, no servers, no analytics.

**Users.**
- Practicing or trying-to-practice Muslims, 18–40, who want structure. They are not yet consistent, so the design must survive lapses.
- The owner is user zero: work, medicine, supplements, water, appointments, errands, prayer, Quran, gym and night prayer.

## 4. Feature inventory (all of this is built)

Status:
- Built and tested; runs on Android.
- iOS widgets and the iOS platform pass are still to come.
- Not released; no users yet besides the owner.
- The engine has 478 automated tests and the app has 762.

This inventory is what you are judging. Section numbers point into the spec.

| Area | What it does | Spec |
|---|---|---|
| Item model | Five kinds of item (axiom, intake, habit, task, plus system prayer and season cards), each with its own rules | §6.1.1 |
| Timing | Anytime, fixed time, window, or after an event. Window ends can be clock times or anchors (prayers, sunrise, work start/end, another item done) | §6.1.2 |
| Repeat | Once, daily, weekdays, X per week/month, every N days, Gregorian or Hijri monthly date, "only on days another item happens" | §6.1.3 |
| Priority ladder | Fixed 8-level order deciding the Now queue, conflicts and the notification budget | §6.1.4 |
| Now screen | One card at a time, swipe to log, skip/snooze, Today's list card, end card, welcome back after a gap | §6.2 |
| Day view | Timeline from Fajr to Fajr. Prayers are the spine; work blocks are cut by prayer breaks | §6.3 |
| Prayer | Offline times, method settings, windows (not points), made-up prayers, Jumu'ah, travel modes (on the road or staying), private logging | §6.4 |
| Axioms | Work, uni or school blocks that are assumed to happen; exceptions only; prayer breaks; usable as anchors | §6.5 |
| Intake | Tick, count or measure with targets and quick-add. A critical (medicine) mode with Taken/Skipped/Not sure, one follow-up alert, and the name hidden on the lock screen | §6.6 |
| Habits | Worship and life classes, if-then setup, floors, "just mark done" mode, pause, graduation when the habit sticks, turning an intake or task into a habit | §6.7 |
| Paths | Milestone ladders with steps; head start from real history; opt-in step-ups; Sunnah ceilings. 8 worship and 4 life starter paths, plus a custom generator | §6.8 |
| Streaks and grace | Rolling consistency ("21 of the last 28"). Four grace layers: state periods (Excused, Sick, Travelling), Sunnah make-up windows, 2 reserves per habit, welcome back | §6.9 |
| Rewards | A true fact about your own progress; quiet "Alhamdulillah" for worship; nothing for intake or tasks | §6.10 |
| Seasons | Hijri content: Friday, Monday/Thursday, Ayyam al-Beed, Ramadan, Eid taper, Shawwal, Dhul Hijjah, Arafah, Ashura, with fiqh guards | §6.11 |
| Tasks | Errands and appointments, pick 3 for today, deadlines, reschedule helper, never "overdue" | §6.12 |
| Muhasabah and stats | Evening review, per-kind stats, heatmap, history, CSV/JSON export, import/restore | §6.13 |
| Notifications | Adhan, critical doses, task lead times; everything else in at most 3 digests a day | §6.14 |
| Widgets | Next item with Done; Today's list with ticks and +250 ml; next prayer with countdown | §6.15 |
| Onboarding | Language, location, method, which prayers you keep, your work/study hours, 1–3 habits | §6.16 |
| Settings | Prayer settings, Hijri offset, digests, theme, Calm mode, an occasional "helps me / pressures me" check, data export/delete, phone reliability guide | §6.17 |

## 5. What engineering can tell you about the cost of your answer

- **Cutting is cheap.** Each feature is a contained part of the engine plus a screen. Removing one is days, not weeks, and the tests show what breaks.
- **Hiding costs about the same as cutting.** Every action is stored as an event, so a feature that is hidden (for example behind an "advanced" switch) keeps its history and can come back later.
- **Two things are expensive to change**, because everything sits on them: the item model (kinds, timing, repeat) and the prayer engine. You can recommend fewer kinds or simpler timing, but say so explicitly and expect it to be the biggest cost in the engineering plan.
- **Removed code is not lost.** It stays in git and can be restored.

## 6. Fixed rules: plan within them

The owner set 11 red lines, listed in `CLAUDE.md` and spec §9. In short:
- nothing ranks above prayer;
- no points, XP or leaderboards;
- no rewards for worship;
- game elements on habits only, never on medicine;
- no "late" label inside a valid prayer window, and no headline prayer streak;
- no shame copy;
- grace never sold;
- worship never pushed beyond Sunnah limits;
- the Now queue always ends;
- excused states never questioned or summarised;
- no data leaves the device.

Cutting features never breaks these, since removing things can't add a reward or a leak. If your research argues strongly against one of them, say so in a separate, clearly marked section, but build your main recommendation inside them.

Two further rules:
- **Worship rulings:** the owner accepts only Ibn Baz, Ibn Uthaymeen and the Saudi Permanent Committee / Council of Senior Scholars, with fatwa links. Don't propose worship behaviour from other sources.
- **Monetization** is deferred by the owner until the app proves itself. Note what the market charges and how, as context, but don't design a business model.

## 7. How to work

1. **Talk to the owner first, briefly.** Ask at most five questions: what they actually use every day, what feels like useless depth, and what they would miss if it vanished. Their answers are your first data point. They are user zero.
2. Read the spec, the research report and the screenshots.
3. Research the market and the evidence (§2).
4. Write the deliverable (§8).
5. Stop, and hand it to the owner. Don't change code, write engineering plans, or produce visual designs.

## 8. Deliverable

Write `Docs/product/2026-12-product-analysis.md`, in plain English, with these sections:

1. **Verdict.** One paragraph: keep deep, layer the depth, or cut to a core. Give the main reasons.
2. **Market scan.** The apps you studied, what each ships, how each handles depth, and what users praise and complain about, with links. End with where the gap is for Mizan.
3. **What the evidence says about depth.** Feature bloat, progressive disclosure, focused products versus suites, retention. Sources, and how strong each is.
4. **Feature verdicts.** One row per row of the inventory in §4.
   - Columns: feature, verdict, reason, evidence.
   - Each verdict is one of:
     - **keep**;
     - **simplify** (say how);
     - **hide as advanced**;
     - **cut**;
     - **later** (a future release).
5. **The core.** The smallest set of features that makes Mizan worth installing and worth keeping for years. For each one, say what would make it excellent rather than merely present.
6. **The hero.** The one feature or moment the design should be built around, and why.
7. **Brief for the designer.** The screens and flows that survive your verdicts, ranked by importance. This goes straight to Claude Design.
8. **Risks.** What could go wrong with your recommendation, and what would show it was wrong.
9. **Questions for the owner.** Decisions only the owner can make.
