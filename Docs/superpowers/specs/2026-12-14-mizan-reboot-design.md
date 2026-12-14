# Mizan Reboot — Design

**Date:** 2026-12-14
**Status:** Draft for owner approval (revision 2 — consolidated item model)
**Evidence base:** `reports/Habit app retention psychology.md` (cited below as "the report") and its notes in `research_notes/Habit app retention psychology/`.

---

## 1. Intent and why

Mizan was a SwiftUI iOS day planner that treated prayer times as fixed blocks, with an AI assistant bolted on. It is being rebuilt from scratch as a **Muslim-first life tracker for iPhone and Android** — not just a habit tracker.

The owner is the first user. Their day is scattered across prayers, work, medicine, supplements, fixed appointments, errands and habits they want to build. They want one thing that always tells them **what to do now and what comes next** — "now you have this, after one hour you have that, Asr is at 15:22" — and that records everything so they can see their life as data.

Why it should win:
- Prayer apps remind you to pray but don't run your day. Habit and to-do apps ignore prayer. Mizan puts **prayer at the top of the day** and arranges everything else around it.
- A life is more than habits: fixed commitments (work, uni, school), things you take (medicine, creatine, water), one-off errands and appointments all live in one model, each behaving the way that kind of thing should.
- The target user is **not productive yet**. The app must teach productivity through evidence-based, healthy engagement — the owner's phrase is "healthy addiction to productivity". The research settled what that means: the thing that becomes automatic is the **behavior, cued by the prayer**, not opening the app. The app should be needed less for each habit as it sticks.
- Content must last **all year**, not three objectives finished in a week. Hand-authored milestone paths plus the Hijri calendar provide that.

AI is removed entirely: anyone wanting AI planning can use a general chatbot; Mizan's edge is structure, data and design.

## 2. Users

- **Primary:** practicing or trying-to-practice Muslims, 18–40, who want structure; "data enthusiasts" who like tracking their day. Not yet consistent — the design must survive lapses.
- **Owner as user zero:** work, medicine doses, supplements, water, recurring fixed appointments, errands, prayer, Quran, gym, Qiyam al-Layl.
- **Languages:** Arabic and English at launch, both first-class; Arabic is RTL.

## 3. Goals, non-goals, anti-goals

**Goals**
1. A "Now" screen that always answers "what do I do now?", one card at a time, one gesture to log, and never overflows.
2. Prayer as the top level of the day, calculated offline, correct per fiqh (windows, not points). Nothing ranks above prayer.
3. One consolidated item model for the whole life: axioms, intake, habits, tasks — any of them timed or untimed.
4. Year-round content: habit milestone paths with sub-milestones, and Hijri seasons that recur weekly, monthly and yearly.
5. Gamification that lasts — progression, mastery, personal bests, seasons — on habits only, grounded in the report.
6. Rich, honest data: full history, stats for every kind, muhasabah review, export.
7. Exceptional, clean UI and motion on both platforms.
8. Fully local: no accounts, no servers, no analytics, no network required.

**Non-goals (this milestone)**
- AI of any kind.
- Integrations (Gmail, Outlook, calendars, other trackers, imports) — milestone 3.
- Apple Watch and Live Activities — milestone 2.
- Monetization / Pro / paywall — decided after the app proves itself.
- Social features, sharing, accounts, sync between devices.
- Islamic education content (Quran text, hadith library, dua collections).

**Anti-goals (failure even if it works)**
- Users hooked on the *app*: endless cards, maximizing time-in-app, compulsive checking.
- A Now screen flooded by errands, supplements or reminders.
- Guilt or shame: red X's, "you're slipping", streak-loss threats, "late" labels inside a valid prayer window.
- Points, XP, coins, currencies, loot, combos, leaderboards — the failed `event-horizon` model.
- Any reward, unlock or score attached to worship. Any "hasanat earned" counter.
- Any game element on critical intake (medicine).
- Data leaving the device.

## 4. Constraints

- **Platforms:** iOS and Android from one codebase. Native code only where the platform requires it (home-screen widgets now; Watch and Live Activities later).
- **Local-only:** all data on device. Must still protect against data loss (phone change, reinstall) — see §7.9.
- **No network:** prayer calculation, Hijri dates, location and content all work offline.
- **Tooling on the dev machine:** Flutter with Dart 3.13.5, Xcode 26.1.1, Android SDK (platform-tools/adb not yet on PATH).
- **Fiqh correctness** in everything touching worship (§6.4, §6.11). A named scholar should review worship copy and defaults before any public release (report, conclusion).
- **Store policies:** Apple 4.5.4 (no promotional pushes without opt-in, no sensitive info in notifications), 5.1.2(i) (features must work without push), 1.4.1 (no medical advice); Google Play exact-alarm policy (§7.7).

## 5. Approaches

### Fixed choices (no real alternative)
| Area | Choice | Why |
|---|---|---|
| Framework | **Flutter** | One codebase for iOS + Android, full control of custom UI and motion. React Native/KMP considered; Flutter gives the most control over a bespoke look. |
| Storage | **SQLite via Drift** | Typed, reactive streams, migrations, SQL suits stats. Isar's original maintainer left; Hive can't query. |
| Prayer times | **`adhan_dart`** | Maintained Dart port (v2.0.2, Nov 2026) of the same Batoul Apps library the Swift app used (Adhan-Swift); the older `adhan` package was last published in 2023. |
| Hijri | Umm al-Qura calendar + user offset (−2…+2 days) | Communities differ on moon sighting (Muslim 1087). |
| Content | Bundled JSON assets (AR + EN), schema-validated by tests | No server; content ships in app updates. |

### The real fork: how the core is built
- **A) Engine + event log — chosen.** A pure-Dart `engine` (no Flutter imports) computes prayer windows, the Now queue, grace, path progress, seasons and stats. Every user action is an append-only event; all derived state (streaks, progress, stats) is computed from the log. Full history for data users, trivial export, rule changes recompute history correctly, engine fully unit-testable. Cost: more design up front; derived values need caching.
- **B) Screens first, store current counters.** Faster first pixels, but logic spreads into widgets (the old app's 40k-line sprawl), changing a grace rule corrupts history, and stats are limited to what was stored.

The owner handed over the "how"; **A** is the call.

## 6. Product design

### 6.1 The item model

Everything in a life is described by three independent choices: **what kind of thing it is**, **when it happens**, and **how often it repeats**. Kind decides behavior (rules, stats, game elements). Timing and repeat are the same for every kind, so a supplement, a habit, an errand and an appointment are all configured the same way.

#### 6.1.1 Kinds

| Kind | Examples | What it is | Behavior |
|---|---|---|---|
| **Prayer** *(system)* | Fajr, Dhuhr, Asr, Maghrib, Isha, Jumu'ah | The top level of the day | Computed, not created. Cuts through everything, including axioms. Nothing ranks above it (§6.4). |
| **Axiom** | Work, uni, school, a regular shift | A fixed commitment that shapes the day | A block of time on a schedule. **Assumed to happen**; the user only records exceptions. Never ticked daily, never a habit (§6.5). |
| **Intake** | Medicine, creatine, protein shake, vitamin D, 3 L water | Anything you take or consume | A tick or an amount toward a target. A **Critical** switch applies the strict medicine rules (§6.6). No game elements. |
| **Habit** | Quran, gym, Qiyam, reading, sleep | Something you are growing | The **only** kind with milestone paths, streaks, grace and reward moments (§6.7–§6.10). |
| **Task** | Doctor at 16:00, weekly therapy, renew passport, call the bank | Something to get done | One-off or recurring; timed (appointment) or untimed (errand), with an optional deadline (§6.12). |
| **Season card** *(system)* | Ayyam al-Beed fast, Kahf on Friday, Eid taper | Hijri-calendar content | Generated from content packs (§6.11). |

Users can create **any** intake, habit, task or axiom by name — there are thousands of possible intakes. A bundled preset list (common supplements, water, medicines' units, common errands, common habits with paths) only speeds up entry; nothing is limited to presets.

#### 6.1.2 Timing — "does this have a time?"

Every item (except Prayer and Season cards, which the engine times) has one or more timing settings — one per occurrence in a day (a medicine at 08:00 and 20:00 has two). Anytime is always the only timing when used. The first question when creating an item is **"Does this have a time?"** — the owner's flag.

| Timing | Meaning | Example |
|---|---|---|
| **Anytime** *(no time — the default for intake and tasks)* | Due sometime in its period: today (default), this week, or this month | Creatine; "3 L water today"; "renew passport this week" |
| **Fixed time** | At a clock time, with an optional duration | Doctor 16:00–16:45; metformin 08:00 |
| **Window** | A start and an end. Each end is a **clock time or an anchor** | Vitamin D 08:00–11:00; Duha "sunrise +15 min → Dhuhr −10 min"; reading "Asr → Maghrib"; "after Fajr → before work" |
| **After an event** | Becomes due when an anchor happens, with an optional deadline | "After Isha"; "after work"; protein shake "after Gym is logged" |

**Anchors** that timing can refer to: each prayer's start (and its window end), sunrise, an axiom's start or end, and the completion of another item. Prayer anchors are the default suggestion for habits (the report: event cues build automaticity), but nothing requires them.

#### 6.1.3 Repeat

Same options for every kind: **once**; daily; chosen weekdays; X times per week or per month; every N days; on a monthly Gregorian or Hijri date; **only on days another item happens** ("protein shake on gym days"). Plus start and end dates.

#### 6.1.4 Priority ladder — nothing overflows *(owner direction; Claude's design)*

One fixed order decides the Now queue, conflicts in the day view, and which notifications win the iOS 64-notification budget:

1. **Prayer** — always top; cuts axioms.
2. **Critical intake** (medicine).
3. **Timed tasks** (appointments).
4. **Axiom** — shown as context, not as a card (§6.5).
5. **Timed habits.**
6. **Timed non-critical intake.**
7. **Season cards.**
8. **Today's list** — one card holding every *anytime* item due today.

Ties within a level go by deadline. The same inputs always produce the same order. Four rules keep the queue bounded:
- **Anytime items never get their own card.** Anytime intake, anytime habits and the tasks picked for today all live on **one Today's list card** (§6.2). The queue's length is bounded by what is actually timed.
- **Untimed tasks don't enter the day on their own.** They wait in the task list; the user picks up to **3 for today** (tunable). A task with a deadline joins Today's list automatically on its due day.
- **Season cards replace, not stack** (§6.11).
- **During an axiom**, only levels 1–3 and items explicitly allowed during that axiom produce cards; other timed items whose window is still open move to the axiom's end (§6.5). Today's list stays reachable (water at work).

#### 6.1.5 What each kind gets

| | Prayer | Axiom | Intake | Critical intake | Habit | Task |
|---|---|---|---|---|---|---|
| Card / gesture | Swipe = prayed | Context banner | Tick or amount | Taken / Skipped / Not sure buttons | Swipe = done; partial | Tick |
| Paths, streaks, grace, reward moment | No (muhasabah only) | No | No | No | **Yes** | No |
| Stats | Private, in muhasabah | Hours per week, exceptions | Consistency, amounts | Neutral dose log | Full (§6.13) | Done count, on-time |
| Notifications | Adhan (optional) | Optional start reminder, off by default | Digests | Individual, time-sensitive | Digests | Lead-time alert if timed |

#### 6.1.6 Day boundaries *(builder-check answer; Claude's call)*
- A **Mizan day** runs from Fajr to the next Fajr and is labelled with the Gregorian date on which it starts. Isha prayed at 00:30, Qiyam at 02:00 and a 01:00 dose all belong to the day that began at the previous Fajr; the day view shows them at the end of that day ("night").
- The **Hijri date changes at Maghrib**, so night-season cards (odd nights of the last ten, the night before a Monday/Thursday or Ayyam al-Beed fast, the suhoor/intention card) appear from Maghrib of the evening before.
- Each event stores its Mizan day and its Hijri date at the moment it occurred (§7.3).

### 6.2 The Now loop

The home screen. One full-screen card = the thing to do now.

- **Card contents:** title, its real deadline ("Asr — window ends 16:52"), its timing ("after Asr"), and for habits the current path step ("Juz 12 · step 3 of 5").
- **Order:** the priority ladder (§6.1.4). Never tuned for engagement.
- **Axiom context:** a banner across the top while an axiom is running — "At work until 16:00", or "Work · paused for Dhuhr" during a prayer break.
- **Gestures:** swipe up = done (prayers, habits, season cards). **Skip today**, **Snooze** and **See whole day** are always visible next to the swipe; done and skip use different gestures. Critical intake uses explicit buttons, never the swipe (§6.6).
- **Today's list card:** the last card before the end card. Grouped sections — Intake, Habits, Tasks — each item ticked inline; amount items show progress with quick-add buttons ("water 1.2 / 3 L  +250 ml"). Collapsed it shows "2 of 6 left"; it never splits into separate cards.
- **Momentum only inside what's due:** "2 more before Isha". Never filler cards.
- **End card:** when nothing timed is due, the queue ends on "Done until Maghrib · 17:48", with what's left on Today's list shown as a count, and nothing behind it.
- **After a prayer is swiped,** items timed "after" that prayer appear next.
- **Welcome back:** the first open after a gap of ≥1 missed day shows a warm card — "New day. Bismillah." — no backlog, no count of misses (report §4).
- **Partial progress:** habits and amount-intake can be logged partially ("4 of 10 pages") and resume there.

```
 NOW · 12:06              Work · paused for Dhuhr
 ┌────────────────────────────────────────────┐
 │  Dhuhr                                     │
 │  window ends 15:22                         │
 │                       ↑ swipe = prayed     │
 └────────────────────────────────────────────┘
 Next: Doctor 16:00  ·  Today's list 2/6
```

### 6.3 Day view

A vertical timeline of the whole Mizan day (Fajr → Fajr), reachable from every card.
- **Prayers are the spine.** Axioms are drawn as blocks that **prayer breaks cut through**:
```
 07:00 ┃ Work
 12:05 ┣━━ Dhuhr ━━━━━━━━ (break)
 12:25 ┃ Work
 15:22 ┣━━ Asr ━━━━━━━━━━ (break)
 15:40 ┃ Work → 16:00
 16:00 ┃ Doctor
 17:48 ┣━━ Maghrib ━━━━━━
```
- Timed items sit at their times; windows show as spans; anytime items appear in a Today's list tray.
- Items can be moved and edited here; moving a habit asks whether to change its timing permanently or just today.

### 6.4 Prayer

- **Top level, always.** A prayer is never hidden by, merged into, or ranked below anything else. It cuts axioms (§6.5) and leads the Now queue whenever its window is open.
- Offline calculation with `adhan_dart`; settings: calculation method, Asr method (Shafi'i/Hanafi), high-latitude rule, per-prayer minute offsets, Hijri offset. Defaults chosen from location (Umm al-Qura in KSA, etc.).
- Location from device GPS (works offline) or manual pick from a **bundled city list** (no network geocoding).
- **Windows, not points.** A prayer card is valid from its start until the next prayer's start (Fajr until sunrise), except: **Isha until midnight**, halfway between sunset and the next Fajr (Muslim 612, «إلى نصف الليل»; fiqh D1); and **Asr's chosen time ends when an object's shadow is twice its length**, plus its noon shadow (the Jibril hadith's second day, Abu Dawud 393; fiqh D9, owner's choice), which does not apply with the Hanafi Asr setting because Asr starts there. Past midnight or past Asr's chosen end the prayer is still owed, so the card stays until Fajr or Maghrib, neutral: no "late" word, no red, no shame copy. A prayer logged then counts as made up, not within window. **No "late" label inside a valid window** (Abu Dawud 393, Muslim 612).
- Logging prayers is **on by default, private**, with a setting "Use prayers as anchors only — don't log them".
- **Made-up prayer** (after sleeping or forgetting) logs as made-up and counts (Muslim 684).
- **Jumu'ah:** on Fridays the Dhuhr card becomes Jumu'ah, with a user choice to keep it as Dhuhr. Travelling on the road, Friday shows Dhuhr; staying in a city, it shows Jumu'ah (fiqh D2). Asr is never combined with Jumu'ah.
- **Adhan notification** per prayer, user-controlled (§6.14). Adhan audio files from the old app may be reused if licensing allows (builder to check).
- **Excused**, **Sick** and **Travelling** state periods (§6.9.1). Travelling has two modes, asked once when it is switched on and changeable any time (fiqh D2): **On the road** combines Dhuhr+Asr and Maghrib+Isha per the madhhab setting (Hanafi: no combining except at Arafah and Muzdalifah); **Staying in a city** shows normal windows, with no combining. Combining is still allowed in either mode, so a traveller's prayer prayed inside the combined window logs as within its window, not made-up; the combined windows end where Asr's chosen time and Isha end. While travelling, Dhuhr, Asr and Isha cards note "2 rak'ahs" (fiqh D3). By default (Ibn Baz) a stay planned for more than 4 days counts as resident: nothing is shortened, nothing combined counts as within window, and fasting is not optional. A setting offers Ibn Uthaymeen's view, with no day limit.
- **No headline prayer streak.** Rolling "within window" consistency appears only inside the evening muhasabah (§6.13).
- **Voluntary prayers** (rawatib, Duha, Qiyam) are **habits** timed relative to prayers and must never be suggested in the disliked times (Bukhari 586, Muslim 831). The old `NawafilConfig.json` is the starting reference for nawafil timing and is ported into content.

### 6.5 Axioms

- An axiom has a name, an icon, a weekly schedule (days and start/end — clock times or anchors), and optional travel buffer before/after.
- **Assumed to happen.** No daily tick. The user records exceptions only: **Off today**, **Different hours today**, or an **exception period** (vacation, semester break, exam week). The Sick state period can also cover axioms.
- **Prayer cuts axioms.** Each prayer whose start falls inside an axiom creates a **prayer break** of a set length (default 20 min, per prayer, tunable), placed at the prayer's start or at a user-set time within the window (e.g. a workplace's fixed Dhuhr break at 12:30). The axiom pauses for the break and resumes after it.
- **Axioms are anchors:** "after work", "before uni".
- **During an axiom** the Now screen shows the axiom banner; only prayers, critical intake, timed tasks, and items the user marked "allowed during [axiom]" produce cards. Other timed items whose window is still open move to the axiom's end; if their window closes first, they are quietly marked missed with no prompt. Today's list stays reachable.
- **Stats:** hours per week/month in each axiom, exceptions taken, prayer breaks within axioms (private).

### 6.6 Intake

- An intake item has a name, an **amount type** — **tick** (creatine taken), **count** (2 pills, 1 scoop) or **measure** (ml, L, g, mg, IU) — an optional target per period ("3 L per day"), configurable quick-add amounts (+250 ml, +500 ml), and any timing and repeat (§6.1.2–6.1.3).
- **Anytime intake** (the default) lives on Today's list. **Timed intake** gets its own card when due.
- **Critical switch** (on for medicines, off for supplements and water; any item can be switched):
  - Card: explicit **Taken / Skipped / Not sure** buttons (no swipe), the **last logged time** shown before a new Taken, and dose text.
  - Alerts: one on-time alert, **at most one follow-up** (default 30 min, tunable), then a passive "Missed dose?" card. Interruption level: time-sensitive (iOS) / exact alarm (Android).
  - Lock screen shows only **"Reminder"** by default; showing the item name is opt-in.
  - Ranked at level 2 of the priority ladder; shown during axioms.
- **No intake item ever has streaks, points, confetti, "perfect day", dose advice or adherence claims.** Stats show consistency and amounts for non-critical items and a neutral log for critical ones.
- **Linked repeat** covers training-day intake: "protein shake on gym days", "after Gym is logged".

### 6.7 Habits

- Created from a **path template** (§6.8) or as a **custom habit** (name, unit, floor, timing, repeat).
- **Classes:** **worship-voluntary** (wird, Qiyam, Duha, rawatib, Sunnah fasts, dhikr) and **life** (gym, reading, sleep, custom). Rules differ per class (§6.9, §6.10).
- **If-then framing at creation:** "After [anchor], I will [habit]". Habits default to "after an event" timing with a prayer anchor suggested; onboarding offers only prayers the user already keeps, plus axiom and other anchors (report §1: anchoring to unkept prayers is fragile). Anytime habits are allowed and live on Today's list.
- **Floors:** each habit starts at the smallest size from 2–3 offered sizes (e.g. Quran: 1 page / 2 pages / ½ juz). A floor is always enough to count the day.
- **Modes:** normal; **"just mark done, no numbers"** (hides counts and stats for that habit, per Etkin 2016); **paused** (no cards, no misses counted).
- **Graduation:** when a habit is completed reliably in the same timing (default: ≥24 of the last 28 eligible days, after ≥6 weeks — untested defaults, tunable), the app *offers* to graduate it: its prompts stop and its card becomes passive (still loggable, still on the day view). This is the north-star signal that the app is working.
- **Promotion:** any intake item or recurring task can be turned into a habit later ("make this a habit"), keeping its history.

### 6.8 Paths (milestones and sub-milestones)

- **Structure:** path → rungs (milestones) → steps (sub-milestones). Rungs take days to about two weeks; long goals are split so no rung sits long in the middle (report §5, Bonezzi 2011).
- **Progress never moves backwards.** A miss never removes completed steps.
- **Head start from real history:** when a path is started for a habit with logged history, already-qualifying progress is credited ("you've already done 3 of 7"). Never invented progress.
- **Next rung appears the moment one completes.** Partial work resumes.
- **Step-ups are opt-in:** after sustained consistency on a rung, the app *offers* the next floor; it only takes effect if accepted. Never auto-escalate.
- **Sunnah ceilings** cap worship paths: no khatma faster than 3 days (Abu Dawud 1394; 7 days advised), no fasting beyond Dawud's alternate days (Bukhari 1131, 1977), no perpetual fasting.
- **Framing:** show progress made early in a rung; show what remains near the end (Koo & Fishbach 2012).
- **Starter path library (M1):**
  - Worship: Quran wird (pages → juz → khatma, juz-chunked); Qiyam al-Layl (2 rak'ahs → 10 verses → 100 verses → 1,000 verses, per Abu Dawud 1398); the 12 Rawatib (build up toward Muslim 728); Duha (Muslim 720); morning and evening adhkar; post-prayer tasbih 33/33/34 (Muslim 597); Monday/Thursday fasting; Ayyam al-Beed.
  - Life: gym visits per month; walking/steps (manual entry); reading (pages); sleep (bedtime after Isha).
  - **Custom path generator:** for custom habits, rungs are generated from the chosen unit and floor (e.g. monthly ladders like 4 → 8 → 12 → 15 visits). Exact numbers are content decisions, not hardcoded.
- Path content is data (§7.5), authored in both languages, reviewed for fiqh.

### 6.9 Streaks and grace (habits only)

- **Primary number: rolling consistency** in the habit's natural unit — "21 of the last 28 days", "6 of the last 8 weeks", "5 of the last 6 months" for Ayyam al-Beed. Longest run and total completions are kept permanently but are secondary.
- **How grace affects that number** *(builder-check answer; Claude's call)*:
  - The window counts the last 28 **eligible** units. Days inside a state period that covers the habit, and paused days, are not eligible, so the window reaches further back to find 28. The total always reads "of 28", which keeps the number honest without hinting that excused days exist (red line 10).
  - **Reserve days keep a run alive but do not count as done** in rolling consistency.
  - **Reserves are per habit** (each habit has its own 2), matching how emergency reserves were tested (per goal).
- **Streaks** exist for voluntary worship (private) and life habits, in natural units. No other kind has streaks.
- **Four grace layers** (report §4 — a synthesis, not a tested design):
  1. **State periods** — Excused, Sick, Travelling (§6.9.1). Unlimited, neutral, freeze runs, ask no reason, never shown in any summary. The reason shown is the hadith itself, quoted rather than promised in the app's voice: «إذا مرض العبد أو سافر كتب الله له مثل ما كان يعمل مقيمًا صحيحًا» (Bukhari 2996). It covers deeds the user already did regularly. For Excused it is worded as a hope, «يُرجى» (Ibn Baz). It is never shown as a reason to skip deeds while travelling (fiqh D8).
  2. **Sunnah make-up windows** — a night wird missed through sleep can be made up between Fajr and Dhuhr with full credit (Muslim 747). "Intended but missed" can be acknowledged (Ibn Majah 1344) but never auto-credits.
  3. **Emergency reserves** — at most **2** per habit, free, visible from the start, applied **automatically** so a run never visibly breaks, refilling at each new Hijri month. Tunable.
  4. **Welcome back** — the first completion after a gap gets the warmest moment in the app; no backlog; no count of misses.
- **Never:** streak-loss banners, "at risk" pushes, paid or Pro-gated freezes, streaks tied to points.

#### 6.9.1 State periods *(builder-check answer; Claude's call — flagged for scholar review)*
A state is a **period** the user switches on (from the Now screen's overflow or settings) with an optional planned end. One tap, not one tap per card. Stored as start/end events (§7.3). The user can edit any period's scope.

| State | Default scope | Prayer cards | Fast / season cards | Other items |
|---|---|---|---|---|
| **Excused** (every user, no gender question; covers menstruation and postpartum, Muslim 335) | Obligatory prayers, fasts, voluntary prayer habits | Hidden. Prayer **times still act as anchors**, so items timed "after Asr" still appear | Fast cards hidden; missed Ramadan fasts noted privately for later make-up | Other worship (dhikr, dua, listening) and life habits continue unless added. Quran recitation follows a setting, which says what the scholars say: reciting from memory is allowed; Ibn Uthaymeen prefers it only for a need and counts the daily wird as one; the mushaf is not touched directly, but may be held through gloves (Ibn Baz) (fiqh D8) |
| **Sick** | Life habits, voluntary worship, axioms | Shown (the obligation remains) | Fasting optional | Intake and tasks continue |
| **Travelling** | Nothing frozen by default | Shown. On the road: combined windows per madhhab. Staying in a city: normal windows and Jumu'ah (§6.4) | Fasting optional unless resident under the stay rule (§6.4) | Continue; user can add items |

Travelling is switched on manually in M1; suggesting it from a location change is later.

### 6.10 Rewards and feedback (habits only)

- **Every completion is credited the same way, every time.** What varies is a **true fact** about the user's own progress: "40th day of Quran wird since Ramadan", "step 3 of 5 in Juz 12", "longest run of gym weeks: 6".
- **Worship completions:** a quiet "Alhamdulillah" plus one true fact; completion credited to Allah's enabling; no self-praise (report §3).
- **Life habits:** informational facts, personal bests, occasional **unannounced** markers at real thresholds (a rung completed).
- **Other kinds** (intake, tasks, prayers) get a plain confirmation and the same consistent haptic, nothing more.
- **One consistent success haptic** per outcome type; celebration under one second; never gates the next card.
- **The only rival is the past self:** "this Ramadan vs last Ramadan".
- **Never:** XP, coins, currency, loot, random rewards, combos, unlocks from worship, leaderboards.

### 6.11 Seasons (Hijri content engine)

- **Weekly:** Jumu'ah (Friday card, Surat al-Kahf reading card from Friday Fajr until Friday Maghrib (fiqh D4), salawat), Monday/Thursday fasts (Tirmidhi 747).
- **Monthly:** new-moon card, Ayyam al-Beed (13–15; Tirmidhi 761), monthly recap.
- **Annual:** Ramadan (daily fast card, taraweeh, Quran khatma plan sized to the user's floor, last ten nights), Eid, six days of Shawwal (Muslim 1164), first ten of Dhul Hijjah (Bukhari 969), Day of Arafah, Ashura with the 9th (Muslim 1134), and others the content team adds.
- **Season tracks** are free, finishable with normal effort, never expire forever, re-run every year, and close with a recap and a bridge to the next goal. "This Ramadan vs last Ramadan" uses the event log.
- **Ramadan reshapes the day:** suhoor and iftar become anchors; axioms keep their schedule unless the user sets Ramadan hours (an exception period).
- **Eid taper:** on Eid day, a card offers to keep **one** Ramadan habit at a smaller dose, alongside the Shawwal six-fasts tracker (report §5).
- **Fresh starts:** "New chapter" cards at the start of a Hijri month or season are shown to **lapsed** users. Users mid-run see seasons add chapters without wiping anything. No "restart when Ramadan comes" teasers weeks ahead; a short preview a few days before is fine.
- **Seasonal cards replace, not stack:** on an already-full day they take the place of lower-priority timed habit cards rather than adding to the queue.
- **Fiqh guards (must be tested):** no fast cards on the two Eids (Bukhari 1990) or days of Tashriq (Muslim 1141) — which suppresses Ayyam al-Beed on 13 Dhul Hijjah; never prompt a Friday-only fast (Bukhari 1985); from 16 Sha'ban to the month's end, Monday/Thursday fast and suhoor cards only for a user who already keeps that fast (Ibn Baz; fiqh D5); respect the Hijri offset; mark "scholars differ" only where the allowed scholars differ. Fasting the first nine of Dhul Hijjah is recommended (Bukhari 969, Abu Dawud 2437; fiqh D7), not "scholars differ".
- **State interplay:** no fast prompts while Excused; fasting cards optional while Sick or Travelling.

### 6.12 Tasks

- A task has a title, optional notes and location text, any timing and repeat, an optional **deadline**, and optional **lead-time reminder** (default 1 hour for timed tasks).
- **Timed tasks** (appointments, including the owner's fixed regular appointments as repeating tasks) appear at level 3 of the ladder and in the day view; conflicts with a prayer window are shown, not blocked.
- **Untimed tasks** (errands) live in the **task list**. Each day the user picks up to 3 for today (from the list or from Today's list's "add a task"); a task with a deadline joins Today's list on its due day. Open tasks roll forward quietly as "still open" — never "overdue" in red.
- A missed timed task gets a **reschedule helper**, never a penalty.
- **Stats:** tasks done, appointments kept, rescheduled — descriptive only.

### 6.13 Muhasabah, stats and data

- **Evening muhasabah** (after Isha, optional reminder): a short review of the day with **blessings to thank for** and **lapses to return from**, rolling consistency for the five prayers (private), and one next small step. Never lifetime worship totals as the headline, never "hasanat earned", never claims a deed was accepted. Attribute "take yourselves to account…" to Umar, not the Prophet.
- **Stats screen (second layer, not the home screen):** per-habit rolling consistency, heatmaps, longest runs, path progress, time-of-day regularity; intake consistency and amounts (water per day, supplement adherence) and the neutral critical-intake log; axiom hours; task and appointment history; season recaps. Descriptive, compared only with the user's own past. **No composite "productivity score"**, no red percentages, never in notifications.
- **Export:** CSV and JSON of the full event log and definitions. **Import** of Mizan's own JSON export (restore).

### 6.14 Notifications

- **Adhan:** per prayer, user setting, time-sensitive allowed.
- **Critical intake:** individual, time-sensitive / exact (§6.6).
- **Timed tasks:** per-task lead time.
- **Everything else** (timed habits, timed non-critical intake, Today's list) goes into at most **three digests a day**, delivered after chosen prayers (default: after Fajr, after Dhuhr, after Maghrib), listing what's due in the coming window. Interruption level: passive/active. Digests step down for graduated habits.
- **Axioms:** optional start reminder, off by default.
- **Copy:** hope-forward, wording rotates (from content), timing never varies. Never streak-risk, guilt or fear copy; never late-night streak rescues; no promotional pushes.
- **Permission is requested when it's first needed** (adding a critical intake, a timed task, or enabling adhan), not at first launch. Every feature works without notifications.

### 6.15 Widgets

- Home-screen widget (iOS + Android): the **next due item and its time** with an interactive **Done** for habits and tasks (never for critical intake); a Today's list variant with quick ticks and quick-add (water +250 ml); a small variant with the next prayer and its countdown.
- No teasers, no persistent dashboard.
- Live Activities (bounded windows only: current prayer window, appointment) are **milestone 2**.

### 6.16 Onboarding

- Language (Arabic/English), location (GPS or city), calculation method (auto-suggested).
- **Which prayers do you already pray regularly?** (anchors offered = those + other anchors).
- **Your axioms:** do you work, study or go to school? Which days and hours? (skippable)
- Pick **1–3 habits** from the path library or custom, each with an if-then sentence and the smallest floor pre-selected.
- Optional: add intake (with the "Does this have a time?" question and the Critical switch) and tasks now or later.
- Honest copy: "most habits take two to five months; missing a day won't undo your progress". No "21 days", no identity tricks, no permission wall.
- A short privacy statement: everything stays on this phone.
- The first 90 days are treated as the habit-forming window: new rungs and season content are timed to land around weeks 2–6 (novelty dip).

### 6.17 Settings and Calm mode

- Prayer settings (§6.4), Hijri offset, axioms, notification digests, language, theme (light/dark/system), haptics, sounds.
- **Calm mode:** one switch that turns off streak displays, celebrations/animations and all non-essential pushes (critical intake, timed tasks and adhan stay). Anticipates the proposed EU Digital Fairness Act's right to switch off compulsive features.
- **Optional "helps me / pressures me" check:** an occasional one-tap question, stored on device only, shown in the user's own stats. No telemetry.
- Data: export, import/restore, delete all.

### 6.18 Visual identity and motion

The owner wants "clean, insane UI and UX". The look is the owner's call; the design commits to principles and the plan starts with a prototype the owner reacts to before screens are built.

- **Principles:** calm and content-first; one focal element per screen; Arabic typography treated as a first-class design element (not translated English layouts); motion that carries meaning (card physics on swipe, path progress filling, an axiom block parting for a prayer break), never decoration; generous space.
- **Proposed signature (to prototype):** the interface's ambient color follows the **actual sky of the current prayer period** — pre-dawn indigo at Fajr, bright at Dhuhr, warm at Asr, dusk at Maghrib, deep night at Isha — computed from the user's real prayer times.
- **Each kind is visually distinct** at a glance (prayer, axiom, intake, habit, task) without relying on color alone.
- **Theming:** design tokens only (no hardcoded colors), light and dark, RTL mirroring correct, Dynamic Type / font scaling, screen-reader labels, reduce-motion respected.
- The old app's five themes and the `event-horizon` cosmic look are **not** carried over.

### 6.19 Localization

- Arabic and English at launch, both complete. All UI strings, presets, path content, season content, notification copy and fact templates exist in both.
- Arabic numerals (٠١٢) vs Western digits: user setting.
- Hadith references in copy use the collection + number only; wording must be checked against a verified source before shipping (the report's hadith wording is paraphrased).

## 7. Technical architecture

### 7.1 Repository and the old app
- Tag the current `main` as `swift-final` so the Swift app stays recoverable.
- Build the Flutter app on a new branch at the repo root; the Swift sources, Xcode project, `build/` folder and fix scripts are removed on that branch. The AI code is simply not ported.
- The `event-horizon` worktree/branch is left untouched (not merged); removing it is the owner's call.
- **Carried over as knowledge, not code:** prayer calculation settings and defaults (`PrayerConfig.json`), nawafil timing rules (`NawafilConfig.json`), Arabic strings worth keeping (`LocalizationConfig.json`), adhan audio files (licensing permitting), test locations from the README.
- Replace the Swift-specific `CLAUDE.md` with Flutter-specific guidelines (tokens-only colors, typography and spacing scales, RTL rules) once the design system exists.

### 7.2 Code structure
- `packages/engine/` — **pure Dart** (no Flutter imports): the item model (kinds, timing, repeat), prayer windows (wraps `adhan_dart`), Hijri dates, occurrence expansion (which items are due on a Mizan day and when), axiom blocks and prayer breaks, the priority ladder and Now queue, grace rules, path progress, season rules and fiqh guards, stats. Takes a clock, settings, definitions and the event log as inputs; deterministic.
- `lib/` — Flutter app: screens, design system, Drift database, notification scheduler, platform channels.
- Native: iOS widget extension (SwiftUI/WidgetKit) and Android widget (Glance or RemoteViews), fed via the `home_widget` package.
- State management: Riverpod (builder may substitute if it materially simplifies; one choice, used consistently).

### 7.3 Data model (Drift / SQLite)
- **Definitions** (mutable, `updated_at`):
  - `items` — one table for axioms, intake, habits and tasks: `id`, `kind`, `name`, `icon`, `timing` (mode: anytime/fixed/window/after; period for anytime; start/end refs, each a clock time or an anchor ref with offset), `repeat` (rule, start/end dates, linked item), `amount_type`, `unit`, `target`, `quick_adds`, `critical`, `habit_class`, `deadline`, `reminder`, `allowed_during` (axiom ids), `mode` (normal/no-numbers/paused/graduated), `archived`. Kind-specific extras in a `details` JSON column.
  - `axiom_schedules` (weekday blocks) and `prayer_break_rules`.
  - `path_enrollments` (item, path id, content version, current floor, started_at).
  - `task_picks` (which tasks are picked for which Mizan day).
  - `settings`.
- **Events** (append-only, never updated or deleted except by "delete all"): `id`, `occurred_at` (UTC), `mizan_day` (§6.1.6), `hijri_date`, `tz`, `item_kind`, `item_id` (or prayer id), `occurrence` (which due instance, e.g. dose 2 of 3), `kind` (done, partial, amount_added, skipped, snoozed, made_up, taken, dose_skipped, not_sure, axiom_off, axiom_hours_changed, graduated, step_up_accepted, state_started, state_ended, reserve_applied, undo, …), `amount` (nullable), `payload` (JSON).
- **Derived** (cache tables, rebuildable from events at any time): per-item consistency, runs, path position, amounts per day, axiom hours, stats aggregates. A "rebuild derived data" routine must exist and be tested.
- **Undo:** an `undo` event referencing the original, not a delete.
- **Editing an item's timing or repeat** takes effect from the edit onward; past occurrences keep the rule they had (store the rule version on each event's occurrence).
- Time zones: store UTC plus the local Mizan day and zone at the time of the event, so travel doesn't corrupt history.

### 7.4 Engine responsibilities (all unit-tested)
- Prayer windows for a date and location; anchors; disliked times.
- Hijri date with offset; season calendar for a date; fiqh guards.
- Occurrence expansion: for a Mizan day, every due occurrence of every item from its timing and repeat (including linked repeats and "after an event" triggers).
- Axiom blocks with prayer breaks; deferral of items during axioms.
- The Now queue for an instant (priority ladder, Today's list grouping, task picks, end card).
- Grace application: state periods and scopes, make-up windows, automatic reserves, refill on Hijri month, eligible-day windows.
- Path progress from events; head-start credit; step-up and graduation eligibility.
- Stats for every kind.
- Fact selection for the reward moment (true facts only, from templates).

### 7.5 Content packs
- `assets/content/paths/*.json`, `assets/content/seasons/*.json`, `assets/content/presets/*.json` (intake, habit, task presets with default units and quick-adds), `assets/content/copy/*.json` — each with Arabic and English text, references (collection + number), and rule fields (units, floors, rungs, steps, ceilings, Hijri dates, guards).
- A JSON schema per type; a test validates every bundled file (both languages present, ceilings respected, references present for worship content).
- Content version stored with enrollments so updated packs don't rewrite a user's history.

### 7.6 Notification scheduling
- Uses `flutter_local_notifications`.
- **iOS keeps at most 64 pending local notifications.** The scheduler keeps a rolling window (about the next 48 hours), filled in priority-ladder order: critical intake > timed tasks > adhan > digests. It reschedules on app open, on any relevant event or edit, on settings change, on time zone/location change, and opportunistically via background refresh.
- iOS: request the Time Sensitive capability; interruption levels per §6.14.
- Notification actions: critical intake Taken/Skipped; habit and task "Done" from digests where supported.

### 7.7 Android specifics
- Exact alarms for critical intake and adhan: `SCHEDULE_EXACT_ALARM` needs a user grant on Android 14+, and `USE_EXACT_ALARM` is restricted by Google Play policy to certain app categories. **Builder must check current Play policy** for whether a medicine-reminder / prayer-time app qualifies, and implement the grant flow plus an inexact fallback with a clear in-app notice.
- Reboot and time-change receivers re-register schedules. Battery-optimization guidance for OEMs that kill alarms.

### 7.8 Platform permissions
- Location (when in use), notifications (on first need), exact alarms (Android, on first critical intake/adhan), no contacts/calendar/health in M1.

### 7.9 Backup and data safety
- Rely on OS backup (iCloud device backup for app documents on iOS; Android Auto Backup) — the database must be in a backed-up location and under Android's size limit.
- Manual **export/import** of a full JSON backup file (share sheet / file picker).
- Database migrations are tested; a failed migration must never delete data (keep the old file, show recovery).
- "Data Not Collected" privacy labels on both stores.

### 7.10 Testing
- Engine: thorough unit tests —
  - prayer windows for the README's test locations (Riyadh, Dubai, Cairo, New York) against reference values;
  - occurrence expansion for every timing mode and repeat rule, including linked repeats, "after an event", windows anchored at both ends, and rule edits mid-history;
  - axiom blocks, prayer breaks, deferral during axioms, axiom exceptions;
  - the priority ladder and queue bounds (anytime items never produce separate cards; task picks capped; season cards replace);
  - grace layers, state periods and scopes, combined travel windows, anchors persisting while prayers are hidden;
  - path progress and ceilings; season guards (Eids, Tashriq, 13 Dhul Hijjah, Friday-only fast, Hijri offset);
  - Mizan-day boundaries (post-midnight Isha, Qiyam, doses) and Maghrib Hijri changeover;
  - rolling consistency with eligible-day windows and reserves;
  - rebuild-derived-data equals incremental results.
- Content: schema validation of every bundled file.
- App: widget tests for the Now loop (swipe, skip, end card, Today's list ticks and quick-add, critical-intake buttons, axiom banner, RTL); a smoke integration test on an iOS simulator and an Android emulator.
- Notification scheduler: unit tests on the rolling-window selection and the 64-limit prioritization.

## 8. Milestones

- **M1 — The app (this design):** everything in §6 and §7 on iOS and Android, both languages, starting with a visual prototype for the owner's sign-off.
  - **No date.** The owner said not to plan around a launch; build the full scope at best quality.
  - **Done means** the full scope works on both platforms and the owner runs their own day on it from development/TestFlight builds. *(Claude's call)* iOS gets the first usable build, since the owner is an iPhone user planning Apple Watch support; Android is built from the same code alongside it.
  - **Public release is a separate step after M1**, gated on: scholar review of worship copy, rules and defaults; native-Arabic review of all copy; every hadith reference and wording checked against a verified source; store paperwork (privacy labels, Play exact-alarm declaration, Time Sensitive entitlement). The reviewers are an external dependency with no date.
- **M2 — Apple surfaces:** watchOS app (native Swift, data via WatchConnectivity), Live Activities for the current prayer window and appointments, Watch complications.
- **M3 — Integrations:** calendars (EventKit/Google/Outlook) into tasks and axioms, email-derived appointments, import from other trackers, possibly Health data (e.g. water, workouts).
- **Later:** Pro and pricing (red lines: grace and worship are never paid), opt-in partner check-ins, more paths, presets and seasons.

## 9. Red lines (from the report and the owner — non-negotiable)

1. Nothing ranks above prayer.
2. No points, XP, currency, loot, random rewards or leaderboards anywhere.
3. No reward, unlock or score for worship; no "hasanat" counters; no claim a deed was accepted.
4. Game elements on habits only. No game elements on critical intake; no dose advice; item names off the lock screen by default for critical intake.
5. No "late" label inside a valid prayer window; no headline obligatory-prayer streak.
6. No shame copy, streak-loss threats, guilt pushes, or red "overdue".
7. Grace is never sold or gated.
8. Worship paths never exceed Sunnah ceilings; never auto-escalate.
9. No endless cards; anytime items never get their own cards; the Now queue always ends.
10. Excused states never ask a reason and never appear in summaries.
11. No data leaves the device.

## 10. Left to the builder

- Exact Drift table definitions, indexes, and caching strategy for derived data.
- Riverpod structure and navigation package.
- Native widget implementation details per platform.
- Bundled city list source and size (must work offline; keep the app size reasonable).
- Exact animation curves, haptic patterns, typography and color tokens — after the owner signs off on the prototype.
- Default numbers marked "tunable" (reserves = 2, follow-up = 30 min, prayer break = 20 min, task picks = 3, graduation thresholds, digest times).
- Path rung numbers, preset lists and full season content, within the rules above; worship content flagged for scholar review.
