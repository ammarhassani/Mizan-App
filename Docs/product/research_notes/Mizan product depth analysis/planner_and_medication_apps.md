# Planner, to-do and medication/intake apps: how they manage feature depth, and what happened when they added, hid or cut features

Research date: 2026-12-18. All URLs were retrieved or surfaced by search on that date. "Evidence" means peer-reviewed or primary company data. "Anecdote" means individual reviews, forum posts or third-party opinion. Lines marked **[Interpretation]** are mine, not the sources'.

---

## 1. Planners: what they ship, how depth is organised, stated philosophy, pricing, scale, praise and complaints

### Takeaway
The most admired planners split into two camps. **Restraint apps** (Things 3, Tiimo, Structured early on) refine a few concepts and win design awards. **Depth apps** (OmniFocus, TickTick, Todoist) win power users and pay for it in learning curve and clutter complaints. Todoist sits in between on purpose: it is "powerful but simple", hiding depth behind natural-language input. No vendor publishes feature-adoption numbers, so the case for restraint rests on awards, reviews and stated philosophy, not on measured outcomes.

### Cited Findings

**Things 3 (Cultured Code)**
- CEO Werner Jainek: "unrivaled simplicity" is key to Things 3. Where other apps advertise new features in each update, Things focuses on "making the concepts that we've had in the app even simpler." The App Store story calls Things an Apple Design Award winner. — [App Store story, Things 3](https://apps.apple.com/ee/story/id1390028519)
- Cultured Code has been "independent and unfunded since 2007" (Mac Power Users #863, 20 Years of Things, posted 2026-08-23). Listeners name "restraint" as part of the appeal (*anecdote*). One writes: "If I needed other functionality I wouldn't be using Things." Others still ask for features: natural-language dictation, end-to-end encryption, turning a to-do into a project. — [MPU Talk #863](https://talk.macpowerusers.com/t/863-20-years-of-things-with-werner-jainek/46638)
- In that episode Jainek says he is not a heavy user of repeating tasks himself, but the team and many users are. Things is only now adding "the ability to complete repeating to-do's early", a basic recurrence capability that arrives about 9 years after Things 3 launched in 2017-05. The Jainek remark comes from a search summary of the episode transcript; the forum page itself has only listener comments. — [MPU Talk #863](https://talk.macpowerusers.com/t/863-20-years-of-things-with-werner-jainek/46638)
- A listener says Things doesn't order tasks well "unless you work heavily with tags": Things has no priority field (*anecdote*). — [MPU Talk #863](https://talk.macpowerusers.com/t/863-20-years-of-things-with-werner-jainek/46638)
- In a Chinese-language interview, Jainek describes early design goals: put user content in the most prominent place, give it clear structure, cut unnecessary decoration, and keep an animation only if it conveys information. The team drops animations that become tiresome in daily use. My paraphrase from Chinese. — [sspai interview](https://sspai.com/post/39724)
- Pricing: a one-time purchase per platform, no subscription. Launch prices (2017-05) were Mac $49.99, iPad $19.99, iPhone/Watch $9.99, and sync is free. — [MacRumors 2017-05-18](https://www.macrumors.com/2017/05/18/things-3-task-manager-for-mac-ios-and-apple-watch/); [Cultured Code store](https://culturedcode.com/things/mac/store)
- Things is Apple-only (no Android). No user numbers are published. — I found no official figure (see Gaps).

**Todoist (Doist)**
- Founder and CEO Amir Salihefendic, on simplicity: "You want to build something that's very powerful but is easy to use." He argues that a bare to-do list without advanced features would not grow, because it would not solve people's real problems. — [SaaS Club podcast, part 2](https://saasclub.io/podcast/amir-salihefendic-doist-part2/)
- Same message in another interview: a product must be "really simple to use, but also really powerful," and few products manage both. — [Mixergy interview](https://mixergy.com/interviews/doist-with-amir-salihefendic/)
- A third-party summary says Todoist had subtasks and natural-language date parsing from the start (not verified against the full interview). — [SaaS Club ep. 85](https://saasclub.io/85)
- Depth is hidden behind natural language. Typing "every other day/week/month", "every other fri", "every" (repeat from the scheduled date) or "every!" (repeat from the completion date) sets recurrence without opening any form. — [Todoist Help: Introduction to recurring dates](https://www.todoist.com/help/articles/introduction-to-recurring-dates)
- There are explicit limits. You cannot combine more than one "every" or mix patterns ("every Monday every 1 hour" fails). Todoist schedules recurrences only on future dates, so a long-overdue repeating task jumps forward instead of piling up. Czech and Turkish date parsing is not supported. — [Todoist Help: recurring dates](https://www.todoist.com/help/articles/introduction-to-recurring-dates)
- Todoist also has a help article titled "Set recurring tasks with an interface – April 30", which suggests natural language alone was not enough for some users. The page did not load, so the year and details are unverified. — [Todoist Help](https://www.todoist.com/help/articles/set-recurring-tasks-with-an-interface-april-30-JPr89kznO)
- Gamification: Karma launched 2013-03. Users earn it by completing tasks and lose it by postponing (negative karma at launch). It now has 8 levels from Beginner to Enlightened and can be switched off. Week-by-week graphs are Pro-only. — [The Next Web 2013-03-26](https://thenextweb.com/news/todoist-now-gamifies-your-task-management-activity-with-todoist-karma); [Todoist Karma page](https://todoist.com/karma?lang=en); [Todoist Help: Introduction to Karma](https://todoist.com/hc/en-us/articles/206209959)
- Pricing: from 2025-12-10, Pro went from $5 to $7 monthly and from $4 to $5 per month on annual billing ($60/yr). App Store subscribers stay on "Pro Legacy" at their old price. Brazil, Mexico and South Africa pay a localised $4/month. — [Todoist Help: Pro pricing update 2025](https://www.todoist.com/help/articles/todoist-pro-pricing-update-in-2025-bxBvHZuJZ)

**OmniFocus 4 (Omni Group)**
- Omni says OmniFocus 4 made it "easier than ever for new users to get started" while removing none of the advanced features. It offers "a commanding level of customization that satisfies the most demanding power user", and the outline can be made "as minimal or as detailed as you want." About 10,000 TestFlight testers took part. Newsletter dated Winter 2024. — [Omni Group letter #39](https://www.omnigroup.com/letters/39)
- Reviews still describe a steep learning curve and slower onboarding than Todoist or Asana. — [The Digital Project Manager 2026 review](https://thedigitalprojectmanager.com/tr/tools/2026-icin-omnifocus-gorev-yonetimi-yazilimi-incelemesi/); [Capterra](https://www.capterra.com/p/177722/OmniFocus/reviews/Capterra___176645/); [G2 reviews](https://www.g2.com/products/OmniFocus/reviews)
- TidBITS warns that people happy with Things 3 or Todoist would find OmniFocus has "quite a learning curve." — [TidBITS talk, OmniFocus 4.0.5](https://talk.tidbits.com/t/omnifocus-4-05/27019)
- An early 4.0 tester said the app sat "in the uncanny valley between being intuitive and powerful" (*anecdote*; some issues were fixed in 4.0.1). — [Omni discourse](https://discourse.omnigroup.com/t/a-bit-disappointed-in-the-quality-of-omnifocus-4-0-some-issues-already-fixed-in-4-0-1/70280)

**TickTick (the feature-rich counterexample)**
- Premium costs $35.99/yr (~$3/mo) per ClickUp's 2026 review and Capterra. Another 2026 review cites $27.99/yr, so prices vary by date or region. — [ClickUp 2026 review](https://clickup.com/learn/topic/task-management/tools/ticktick/); [Capterra](https://www.capterra.com/p/170641/TickTick/)
- Clutter complaints exist but are mild (*anecdote*): "The desktop app can occasionally feel a bit cluttered because it packs so many features into the interface... the sidebar becomes overwhelming." Another reviewer says the calendar view is not cluttered even on busy days. — [Capterra AU](https://www.capterra.com.au/software/170641/ticktick)
- TickTick publicly courted Microsoft To Do refugees with a migration guide in 2026-11. — [The Next Web 2026-11-21](https://thenextweb.com/news/microsoft-to-do-retiring-planner-personal-accounts-wunderlist)

**Structured (visual timeline)**
- Structured was built to plan one day at a time rather than a week or month. The founder found the App Store lacked a simple day planner and classmates asked for one. — [App Store story](https://apps.apple.com/us/story/id1617602317)
- Fifth-anniversary post (2025-04-10): "nearly 9 million users in the past year", about 15 people remote, iOS since 2020-04, Android late 2023, Web 2024-08. — [Structured blog](https://structured.app/blog/structuredfive)
- Depth was added over time. Structured 4.0 (2025-01) added weekly and monthly views. Structured AI (GPT-4o, 2024-06) does rescheduling, schedule clearing, trip planning and scanning paper calendars. Also added: Energy Monitor, Cycle Seasons, sounds, undo/redo. The post names no feature as cut. — [Structured blog](https://structured.app/blog/structuredfive)
- The App Store listing claims "over 1 million happy planners" (undated). Structured partnered with a Max Planck Institute researcher to study its features for ADHD/autistic users. — [App Store listing](https://apps.apple.com/app/structured-daily-planner/id1499198946); [Structured blog](https://structured.app/blog/structuredfive)
- A third-party analysis credits App Store search and word of mouth for growth (*secondary*). — [Starter Story](https://www.starterstory.com/businesses/structured-639131/growth-channels)

**Tiimo (visual planner for neurodivergent users)**
- Tiimo was named iPhone App of the Year at the 2025 App Store Awards (announced 2025-12-04), ahead of finalists BandLab and Ladder. It was an Apple Design Award finalist for Inclusivity in 2024. — [Apple Developer: App Store Awards 2025](https://developer.apple.com/app-store/app-store-awards-2025); [Apple Newsroom 2025-12](https://www.apple.com/newsroom/2025/12/apple-unveils-the-winners-of-the-2025-app-store-awards); [MacRumors 2025-12-04](https://www.macrumors.com/2025/12/04/apple-announces-2025-app-store-award-winners/)
- Apple describes it as turning chaotic calendars into "a timeline of soothing colors". It is free, with premium at about $10/month. — [Yahoo Tech](https://tech.yahoo.com/ai/apple-intelligence/articles/apples-iphone-app-ai-tool-123900823.html)
- Tiimo says it is guided by simplicity in the spirit of Dieter Rams, aims to feel "gentle, inviting, and easy to trust," and abandoned "a fair number of features" during development (none named). Its features include visual timeline planning, AI step-by-step plans with time estimates, focus timers inside tasks, widgets and Live Activities, a Watch app, mood tracking, and **streaks with trophies and rewards**. — [Tiimo resource hub, updated 2025-12-04](https://www.tiimoapp.com/resource-hub/tiimo-winner-2025-app-store-awards)
- At least one critic found it "OK, but not award-worthy" (*opinion*). — [AOL/Yahoo review](https://www.aol.com/news/tried-apples-app-more-tool-101107150.html)

**Sunsama (daily planning ritual)**
- Pro costs $17/month billed yearly or $22 billed monthly, per person, with a 14-day trial and no free tier. The "Pricing Manifesto" says "price should be determined by value created" (about $1 per workday) and rejects free-forever plans as bad incentives. — [Sunsama pricing](https://sunsama.com/pricing); [Sunsama Pricing Manifesto](https://help.sunsama.com/docs/pricing-manifesto)
- The core is a guided ritual: pick today's tasks, estimate time, drop them into calendar blocks, then a shutdown routine at day's end (*reviewer descriptions*). — [Morgen 2026 guide](https://www.morgen.so/blog-posts/sunsama-pricing); [ClickUp](https://clickup.com/learn/topic/productivity/tools/sunsama/)

**Any.do**
- "Moment" is a guided morning review of today's tasks plus yesterday's leftovers, with keep, reschedule or complete options for each. It is mobile-only and Premium. Reviewers call it "my favorite feature by far" (*anecdote*). Complaints: it cannot be limited to urgent tasks, and My Day leftovers do not carry over well. — [Capterra reviews](https://www.capterra.com/p/173614/Any-do/reviews/Capterra___2933404/); [App Store listing](https://apps.apple.com/app/id944960179)
- Premium costs $5.99/month or $35.99/year per the App Store listing (undated; other sources differ). — [App Store listing](https://apps.apple.com/app/id944960179)

**Microsoft To Do (Wunderlist successor)**: see Section 2.

### Inferences
- **[Interpretation]** The award signal (Things ADA, Tiimo App of the Year 2025, Structured featured by Apple) consistently rewards a *single strong mental model* (a calm list for Things, a visual day timeline for Tiimo and Structured) over feature count. None of these winners lead with priority ladders, complex repeat rules or stats.
- **[Interpretation]** Both "simple" winners still grew. Structured added week and month views plus AI. Tiimo added AI, focus timers and mood tracking. Restraint in these apps means *one obvious path through the core loop*, not a small feature list.
- **[Interpretation]** Todoist's position ("powerful but easy") is the closest analogue to Mizan's situation. The depth is real, but it is reached by typing a phrase or opening a secondary screen, never by facing a form.
- **[Interpretation]** Things shipped without priorities, and took nine years to add early completion of repeating tasks, yet is a 20-year independent business. A deep repeat engine is evidently not table stakes for a loved planner.
- **[Interpretation, red-line relevant]** Tiimo (streaks, trophies, rewards) and Todoist (Karma levels, negative karma for postponing) both ship game elements that Mizan's red lines forbid on worship and on critical intake. Copy their layout ideas, not their reward systems.

### Gaps
- No published user counts for Things or Todoist found as of 2026-12-18. Doist's current user total was not found.
- No vendor publishes feature-adoption rates (share of users who use priorities, recurrence, filters and so on).
- Could not confirm the year Things 3 won its ADA (the App Store story says "winner" without a year).
- No primary Doist "Ambition & Balance" post on progressive disclosure or onboarding was found.

---

## 2. Documented outcomes when depth was added, hidden or removed (backlash, ratings, growth, churn)

### Takeaway
The clearest documented outcomes concern **removal**, not addition. Cutting or failing to carry over features that users relied on causes loud, lasting backlash: Wunderlist to To Do, Todoist's Google Calendar integration, Medisafe's free-tier cut. Every one of these cases is a migration, integration or pricing event; none is a "simplify the core" redesign. I found no case where adding a hidden advanced option produced measurable harm. I also found no measured churn or ratings data for any of these events.

### Cited Findings
- **Wunderlist to Microsoft To Do (2017–2020).** On launch, PCWorld listed what To Do lacked versus Wunderlist: list sharing, comments, smart lists, starring, sub-tasks, notes, calendar integrations. Microsoft promised to bring them over with no timeline. — [PCWorld](https://www.pcworld.com/article/3191277/software/whats-wrong-with-microsoft-to-do-8-things-lacking-in-wunderlists-replacement.html)
- Wunderlist shut down on 2020-05-06. Microsoft added features to To Do the same day. — [Windows Central](https://www.windowscentral.com/wunderlist-will-official-shut-down-may-6-2020); [Engadget](https://www.engadget.com/microsoft-to-do-update-wunderlist-closure-225333701.html)
- **Microsoft To Do itself is being retired.** It was announced at Ignite (article dated 2026-11-21). The apps retire on 2027-06-30. Work and school users move to Planner; personal accounts get no replacement, and Planner is unavailable even to M365 Personal and Family subscribers. Data does not migrate to Planner. Microsoft said: "We recognize this change will affect customers differently, particularly those using personal Microsoft accounts." The Wunderlist founder replied "I'd love to buy it back anytime!" Todoist's CEO called it "pretty unexpected." — [The Next Web 2026-11-21](https://thenextweb.com/news/microsoft-to-do-retiring-planner-personal-accounts-wunderlist); [9to5Google 2026-11-20](https://9to5google.com/2026/11/20/microsoft-to-do-shut-down-wunderlist/)
- **Todoist 2023 declutter.** "We set out to declutter Todoist and simplify the layout on all devices." The Home button was removed, but the Home view stays reachable via setting or the H key. No backlash is documented in the changelog. — [Todoist What's New 2023](https://www.todoist.com/help/articles/whats-new-january-december-2023-PxOOr1WEV); [Todoist changelog 2023](https://www.todoist.com/help/articles/changelog-entries-from-2023-xGqFeBr0m)
- **Todoist legacy Google Calendar integration retired (2025).** A tech blog reports that users called the loss of two-way sync "a dealbreaker" and that the reaction was heated. Todoist cited unreliable sync and duplicates (*weak secondary source*). — [TechIssuesToday](https://techissuestoday.com/todoist-is-ending-legacy-google-calendar-integration)
- **Todoist price increase (2025-12-10)**, with App Store subscribers grandfathered. No public churn data. — [Todoist Help](https://www.todoist.com/help/articles/todoist-pro-pricing-update-in-2025-bxBvHZuJZ)
- **OmniFocus 4 redesign.** Omni simplified navigation for newcomers but explicitly removed nothing. Early 4.0 quality complaints were partly fixed in 4.0.1 (*anecdote*). — [Omni letter #39](https://www.omnigroup.com/letters/39); [Omni discourse](https://discourse.omnigroup.com/t/a-bit-disappointed-in-the-quality-of-omnifocus-4-0-some-issues-already-fixed-in-4-0-1/70280)
- **Medisafe free-tier cut (January 2026).** Users report the free tier now caps at 2 medications, with Premium around $4.99/mo or $59.88/yr (reports vary). Trustpilot shows 2/5 from 13 reviews. One reviewer says the app will be fully paywalled outside the US. A thread is titled "Medisafe app no longer free from January 1st 2026." *Anecdote; detailed write-ups come from competitor Pillo, so treat them with scepticism; no official Medisafe statement found.* — [MoneySavingExpert forum](https://forums.moneysavingexpert.com/discussion/6645234/medisafe-app-no-longer-free-from-january-1st-2026); [Trustpilot](https://uk.trustpilot.com/review/medisafe.com); [Pillo blog (competitor)](https://pillo.care/blog/medisafe-not-free-what-to-do)
- **Structured added depth** (week and month views, AI, Android, Web) during a period it reports as "nearly 9 million users in the past year" (2025-04). This is correlation, not a measured effect of any feature. — [Structured blog](https://structured.app/blog/structuredfive)
- **Things' long restraint**: 20 years independent and unfunded (2026-08). It added the long-requested early completion of repeating to-dos only in 2026. — [MPU Talk #863](https://talk.macpowerusers.com/t/863-20-years-of-things-with-werner-jainek/46638)

### Inferences
- **[Interpretation]** For an *unreleased* app like Mizan, the strongest lesson is asymmetric: features shipped are expensive to take away later, and every documented backlash is about losing something users already depend on. Cutting before launch costs nothing in backlash; cutting after launch is the risky path.
- **[Interpretation]** "Hide, don't remove" (Todoist keeps Home behind a keystroke; OmniFocus makes the outline minimal by default but keeps everything) is the pattern incumbents fall back on when they want simplicity without backlash.
- **[Interpretation]** The Microsoft To Do retirement (2026-11) creates a live pool of personal-account users looking for a new app as of 2026-12. That is market context, not a depth lesson.

### Gaps
- No App Store rating time series, churn or retention data before and after any redesign was found for any app.
- No documented case of an app *adding* an advanced recurrence or priority feature and measurably losing or gaining users.
- No Reddit or community thread from 2024–2026 on a Todoist redesign backlash was surfaced.

---

## 3. How the best apps expose recurrence and timing complexity; data on advanced recurrence use

### Takeaway
The leaders expose recurrence through **natural-language entry** (Todoist: "every other fri", "every!"), with a secondary picker for people who don't type commands. Even Todoist caps combinations: one "every" pattern per task, no mixed patterns. Things kept repeats so minimal that "complete early" only arrived in 2026. **No public data exists on how many users use advanced recurrence.**

### Cited Findings
- Todoist's natural-language grammar covers "every other day/week/month/year", "every other fri" (starting from the second Friday out), "every" (counted from the scheduled date) and "every!" (counted from the completion date, e.g. "every! 3 months"). — [Todoist Help: recurring dates](https://www.todoist.com/help/articles/introduction-to-recurring-dates)
- Todoist forbids combining multiple "every" clauses or mixing patterns. It only schedules repeating tasks on future dates, so a missed repeat never stacks up as several overdue copies. — [Todoist Help: recurring dates](https://www.todoist.com/help/articles/introduction-to-recurring-dates)
- The Todoist help article "Set recurring tasks with an interface – April 30" indicates a form-based recurrence picker was later added alongside natural language (page did not load; date and details unverified). — [Todoist Help](https://www.todoist.com/help/articles/set-recurring-tasks-with-an-interface-april-30-JPr89kznO)
- Things: Jainek says he does not use repeating tasks heavily, but the team and many users do. Completing repeating tasks early was still being added as of 2026-08. — [MPU Talk #863](https://talk.macpowerusers.com/t/863-20-years-of-things-with-werner-jainek/46638)
- Apple Medications (iOS 16, 2022-10) had one or more fixed daily times, or "as needed", but **no way to set a course with a defined end** (an antibiotic, for example). TidBITS flagged this as a gap. — [TidBITS 2022-10-07](https://tidbits.com/?p=59847)
- A search for usage data on recurring-task adoption across to-do apps returned only marketing claims and Similarweb app-level metrics, which do not measure feature use. — search on 2026-12-18 (no citable source; see Gaps)

### Inferences
- **[Interpretation]** Patterns with a demonstrated audience: fixed weekly days, every N days/weeks, "every other", and repeat from completion vs. repeat from schedule. Those Mizan rules with no precedent found in mainstream planners: "X per week" without fixed days, Hijri monthly dates, and "only on days another item happens". The Hijri rule has a clear Muslim-specific justification (e.g. Ayyam al-Bid fasting). The other two are candidates to hide behind an "advanced" disclosure, or to defer.
- **[Interpretation]** Todoist's "future dates only, never stacked overdue" behaviour matches Mizan red line 6 (no red "overdue"). It is precedent that a market leader already treats missed repeats as "next one" rather than as debt.
- **[Interpretation]** If Mizan offers natural-language entry, Arabic parsing is a real cost: Todoist still lacks Czech and Turkish after more than 15 years. Chip/wheel pickers (Mizan's existing `ClayWheel`/`Look.choices`) are a defensible alternative for a bilingual app.

### Gaps
- **No published data** (vendor or academic) on the share of users or tasks using advanced recurrence, as of 2026-12-18. This is the biggest gap for the owner's "useless depth" question. It can only be answered with Mizan's own on-device usage (if consented, local only) or a beta survey.
- No usability study comparing natural-language vs. picker recurrence entry was found.

---

## 4. Timeline/time-blocking vs. list: evidence on adherence or user preference

### Takeaway
There is **no rigorous controlled evidence** that time-blocking beats lists for task completion; the case is mostly expert opinion and app success stories. The closest robust science is on **implementation intentions** ("when X happens, I will do Y"), which have a medium-to-large effect on goal attainment. Those are what anchors like "after Fajr" encode, more than time blocks do.

### Cited Findings
- Implementation intentions (Gollwitzer & Sheeran 2006 meta-analysis): d = 0.65 across 94 independent tests (8,000+ participants), a medium-to-large effect on goal attainment beyond goal intentions alone. — [NCI Cancer Control: Implementation Intentions](https://cancercontrol.cancer.gov/brp/research/constructs/implementation-intentions); [Konstanz repository (paper)](https://kops.uni-konstanz.de/server/api/core/bitstreams/eb48c8cf-7855-478e-90ec-1ea6d44f8252/content)
- Later meta-analyses find smaller effects in health behaviour. Mental contrasting with implementation intentions: g = 0.336 across 21 studies (15,907 participants). Health behaviour: g = 0.28 (Cross & Sheffield). Figures are from search snippets; full papers not checked. — [PMC8149892](https://pmc.ncbi.nlm.nih.gov/articles/PMC8149892); [White Rose eprint](https://eprints.whiterose.ac.uk/id/eprint/94825/3/WRRO_94825.pdf)
- Habit research: contextual cues (doing a behaviour after an existing routine) supported habit formation better than reminders. Reminders helped people remember but may *hinder* habit development (4-week study, artificial habit). — [Stawarz et al., Frontiers in Public Health 2015 (DOAJ)](https://doaj.org/article/e295012ca8ba4b9a83d33d8bd5772933)
- Cal Newport (opinion) argues daily to-do lists omit task duration and available time, and that student lists are "hopelessly ambitious". He says blocks should be reworked, not followed rigidly. — [Cal Newport: Don't plan your day with a to-do list](https://calnewport.com/monday-master-class-dont-plan-your-day-with-a-to-do-list/)
- Two widely repeated statistics are weak. "Time-blockers complete 53% more tasks" appears on Wikipedia with no verifiable study. "41% of to-do items are never completed" comes from a vendor (iDoneThis), not a study. **Do not use either as evidence.** — [Wikipedia: Timeblocking](https://Www.Wikipedia.org/wiki/Timeblocking); [Fast Company](https://www.fastcompany.com/3069293/could-time-blocking-replace-your-to-do-list)
- Market signal on user preference: timeline-first apps won top editorial awards. Tiimo: "timeline of soothing colors", iPhone App of the Year 2025. Structured: built around a single-day timeline, ~9M users in the year to 2025-04. — [Yahoo Tech](https://tech.yahoo.com/ai/apple-intelligence/articles/apples-iphone-app-ai-tool-123900823.html); [Structured blog](https://structured.app/blog/structuredfive)
- Daily-ritual apps (Sunsama planning and shutdown, Any.do Moment) combine a list with scheduling, and users single out the ritual as the favourite feature (*anecdote*). — [Capterra Any.do](https://www.capterra.com/p/173614/Any-do/reviews/Capterra___2933404/); [Morgen on Sunsama](https://www.morgen.so/blog-posts/sunsama-pricing)

### Inferences
- **[Interpretation]** Mizan's prayer anchors ("after Dhuhr", "after an event") are the best-evidenced part of its timing model: they are textbook implementation intentions and contextual cues. If anything gets cut from timing, it should not be anchors.
- **[Interpretation]** The evidence favours a *hybrid*: capture in a list, then commit a few items to the day's timeline. Mizan's "pick 3 for today" plus the Fajr-to-Fajr timeline matches the Sunsama/Any.do ritual pattern users praise.
- **[Interpretation]** Rigid "fixed" and "window" timing should be the exception, not the default. Newport and the habit literature both suggest anchors and flexible blocks beat exact times for most items. Exact times are justified for appointments and critical medicine.

### Gaps
- No RCT or large observational study comparing timeline/time-blocking apps with list apps on completion, adherence or retention was found.
- Structured's Max Planck ADHD study results were not found (only the partnership is announced).

---

## 5. Medication apps: what they ship, what moves adherence, lock-screen privacy, follow-up and escalation alerts

### Takeaway
Reminder apps produce a **modest, mostly self-reported** adherence gain (around twice the odds of self-reported adherence, or d ≈ 0.4), with follow-up of 16 weeks or less and no specific feature proven to drive the effect. Across Apple, Samsung and Medisafe the industry has converged on: tiered alert strength (critical vs. supplement), **one** follow-up about 30 minutes after an unlogged dose, optional critical alerts that bypass Focus, a caregiver escalation, and a neutral display name instead of the drug name on notifications. Mizan's critical mode already matches this consensus.

### Cited Findings

**What moves adherence (evidence)**
- Armitage, Kassavou & Sutton, *BMJ Open* 2020, meta-analysis of 9 RCTs (988 pooled). App users were more likely to *self-report* adherence (OR 2.120, 95% CI 1.635–2.747; I² = 9.8%). Six studies used self-report scales. Follow-up was at most 16 weeks. Risk of bias was unclear in all studies. **Meta-regression found no significant link between any behaviour-change technique (including prompts and reminders) and effect size.** — [PMC7045248](https://pmc.ncbi.nlm.nih.gov/articles/PMC7045248)
- A chronic-disease meta-analysis (14 studies, 1,785 participants) found d = 0.40 (95% CI 0.27–0.52), with low GRADE certainty. Medication reminders were the second most heavily weighted feature after documentation. *From search snippet; I did not open the full text, and the URL-to-paper mapping is per the search result.* — [PMC10391210](https://pmc.ncbi.nlm.nih.gov/articles/PMC10391210)
- Lanke et al., *JMIR* 2025: in 14 RCTs on chronic conditions, all reported improvement and 10 were statistically significant. Pooled difference-in-differences was 0.38 on the MMAS-8 scale (I² = 0%) and 0.55 on MMAS-4. — [JMIR 2025;e60822](https://www.jmir.org/2025/1/e60822)
- An NIHR evidence summary found reminder-app users about twice as likely to *say* they took medication as prescribed. Effectiveness varied, and the period over which apps stay effective is an open question. — [NIHR Evidence](https://evidence.nihr.ac.uk/?p=40365)
- A CHI 2022 paper notes reminders significantly improve adherence "but effect sizes are limited." — [Caldeira et al., CHI 2022 (PDF)](https://blogs.iu.edu/claracaldeira/files/2022/03/MedicationFramework-CHI22.pdf)
- A multicomponent app (gamification, reminders, incentives) showed nonsignificant adherence differences at 3 and 6 months in a retrospective study. — [JMIR 2020;22(8):e17834](https://jmir.org/2020/8/e17834/PDF)

**Medisafe (company data; treat as vendor-reported)**
- 2024 RCT (Vanderbilt, *Journal of Behavioral Medicine*), in Medisafe's words: 43.3% of Medisafe users showed a reliable increase in adherence scores vs. 9.7% of controls, in medically underserved populations. — [Medisafe press release](https://medisafe.com/news-events/novel-randomized-control-trial-reveals-impact-of-medisafe-on-medication-self-efficacy-and-medication-adherence-to-improve-health-outcomes-in-medically-underserved-populations)
- 2025 *JMIR Human Factors* study at a US federally qualified health center (FQHC): 93% said reminders helped them take medication on time (self-report, per Medisafe). — [Medisafe release](https://medisafe.com/education-resources/medisafe-demonstrates-significant-impact-on-medication-adherence-in-medically-underserved-populations)
- 2018-05: hypertensive users increased refills by almost 10% after starting the app (claims-matched, company-reported). — [Medisafe release](https://www.medisafe.com/?p=239)
- Merck KGaA programs: 83% average adherence after 5 months across three countries (company-reported; no control group stated). — [PR Newswire](https://prnewswire.com/news-releases/medisafe-announces-strong-results-from-digital-medication-management-programs-300951248.html)
- **Medfriend (caregiver escalation).** If a dose is not acted on, the Medfriend is notified 30 minutes after the patient's last reminder, i.e. 1 hour after the scheduled time. The interval cannot be changed, and rescheduling resets the timer. The Medfriend needs their own Medisafe account. — [Medisafe Help: All about Medfriends](https://help-center.medisafe.com/en/articles/8395236-all-about-medfriends); [Medisafe Help: What is a Medfriend](https://help-center.medisafe.com/en/articles/8097801-what-is-a-medriend-and-how-does-the-feature-work)
- The Medfriend alert does not reveal the medication name, only that a dose was missed. — [Healthline](https://healthline.com/health/best-medication-reminders)
- Medisafe's retrospective analysis says users with a Medfriend were 59% more likely to still be using Medisafe after 90 days. *Vendor figure from a search snippet; the source page returned 404 on 2026-12-18.* — [Medisafe (Medfriend impact page)](https://www.medisafe.com/?p=97)
- **Medication names on notifications.** Medisafe has a "Show med names" (Android) / "Show My Meds" (iOS) setting that users turn on to see names. Its existence implies names are hidden by default; the article does not say so explicitly. Long-press reveals the name. Article dated 2025-04-16. — [Medisafe Help](https://help-center.medisafe.com/en/articles/8103246-can-i-see-the-name-of-my-medications-with-my-notifications)

**Apple Health Medications**
- iOS 16 (TidBITS, 2022-10-07): add a medication by camera scan or search. Set one or more daily times, or as-needed. Pill shapes and colours are available, and **a display name can replace the drug name in notifications**. Log taken or skipped from the notification. Includes adherence history and interaction checks (including alcohol, cannabis, tobacco). The reviewer called it "a good start". Criticisms: no course with an end date, weak supplement and vitamin database, notifications less urgent than Reminders. — [TidBITS 2022-10-07](https://tidbits.com/?p=59847)
- iOS 17 / watchOS 10 (announced 2023-06): **Follow-Up Reminders** fire if a medication is not logged 30 minutes after its scheduled time. Optional **per-medication Critical Alerts** appear on the Lock Screen and play sound even when muted or in Focus, and require Follow-Up Reminders to be on. — [MacRumors 2023-06-06](https://www.macrumors.com/2023/06/06/ios-17-follow-up-medication-reminders/); [MacRumors how-to](https://www.macrumors.com/how-to/set-up-critical-medication-reminders-ios); [Apple Support: Track your medications](https://support.apple.com/en-bw/guide/iphone/iph811670c81/ios)

**Samsung Health Medications (Android)**
- US launch via app update in late 2023-12, later India. Reminders for doses and refills are graded by importance. For critical medicines, a **strong reminder is a full-screen alert with a long tone**. Less crucial items like supplements show as simple pop-ups. Requires Android 8+ and Samsung Health 6.26+. — [Samsung Newsroom US](https://news.samsung.com/us/samsung-announces-new-medications-tracking-feature-for-samsung-health/); [Engadget](https://www.engadget.com/samsung-adds-medication-tracking-to-its-health-app-174053413.html?src=rss)
- I found no Google first-party (Fit, Health Connect) medication reminder feature (see Gaps).

**MyTherapy (smartpatient)**
- Free with in-app purchases (ad-free subscription, lifetime "Plus"). Features: reminders for pills, injections and supplements; refill and prescription reminders; a diary for measurements, symptoms and doctor visits. Accessibility support: VoiceOver, Larger Text, contrast. A user complaint: the notification still shows the medication as waiting after it was marked taken or skipped (*anecdote*). — [App Store listing](https://apps.apple.com/app/id662170995)

**Habituation and notification fatigue**
- No study directly measuring habituation to medication reminders was found. Indirect evidence: reminders may support remembering but delay habit formation compared with contextual cues. — [Stawarz et al. 2015 (DOAJ)](https://doaj.org/article/e295012ca8ba4b9a83d33d8bd5772933)
- A co-design study of a multi-channel medication notification app reports that participants experienced notification fatigue yet kept reminders on. *Attribution to this exact paper is per search summary; I did not verify the passage.* — [arXiv 2310.13703](https://arxiv.org/pdf/2310.13703)

### Inferences
- **[Interpretation]** Mizan's critical medicine design (Taken / Skipped / Not sure, **one** follow-up, name hidden on the lock screen) sits squarely in the 2023–2026 platform consensus: Apple's 30-minute follow-up plus opt-in critical alerts, Samsung's tiered strength, Medisafe's hidden names and single escalation. This part is **not** useless depth. It is the minimum bar the OS vendors themselves now ship.
- **[Interpretation]** Medisafe's evidence suggests a *social* escalation (Medfriend) is associated with retention. Mizan rule 11 (no data leaves the device) rules out a server-backed caregiver feature. An on-device equivalent (e.g. a share sheet to send a message) would be a different, unstudied mechanism.
- **[Interpretation]** Since no single feature is proven to drive the adherence effect, and Apple and Samsung now ship good free trackers, Mizan's intake value must come from integration (anchoring doses to prayers, one calm day view), not from out-featuring Medisafe.
- **[Interpretation]** Samsung's split (full-screen for critical, quiet pop-up for supplements) supports keeping critical and non-critical intake as clearly different tiers, with non-critical items folded into digests rather than each getting its own alert.
- **[Interpretation]** "Not sure" as a third state has no direct precedent in Apple or Samsung (they offer taken or skipped). It is a defensible safety choice for critical medicine, but I found no evidence for or against it.

### Gaps
- No peer-reviewed evidence isolating the effect of follow-up/escalation alerts, critical alerts or hidden names on adherence.
- No published reception data (ratings or adoption) for Apple's Medications feature or Samsung's.
- No Google first-party Android medication reminder found; not exhaustively checked.
- No official Medisafe statement on the 2026 free-tier change; current user count not found.

---

## 6. Water and intake trackers (WaterMinder, Waterllama, Plant Nanny): what keeps users, notification fatigue

### Takeaway
There is **no retention data** for any water app. All the evidence is anecdotal. Complaints centre on ads, paywalls and repetitive notifications (Plant Nanny). Satisfied users often **turn reminders off** and use the app as a quick-log tracker (Waterllama, WaterMinder).

### Cited Findings
- Plant Nanny complaints: ads on every reopen in the free version, plants locked behind premium, an expensive subscription, and "repetitive notifications" (*anecdote, aggregated reviews*). — [Product Hunt reviews](https://www.producthunt.com/products/plant-nanny/reviews); [AppShunter](https://appshunter.io/ios/topics/water-plant-reminder); [JustUseApp](https://justuseapp.com/en/app/1424178757/plant-nanny/reviews)
- A Waterllama user treats it "as a tracker, not so much a reminder", with notifications off. A WaterMinder user "usually ignore[s] it on the weekends" (*anecdote, MacRumors forum*). — [MacRumors forum](https://forums.macrumors.com/threads/what-if-any-water-reminder-app-do-you-use.2456156/page-2)
- An opinion piece argues reminders should be a short-term training tool, and that engagement-driven apps "keep the notifications coming because your continued dependency is their metric of success" (*opinion*). — [MindfulSuite 2026](https://www.mindfulsuite.com/reviews/best-water-drinking-reminder-apps)

### Inferences
- **[Interpretation]** Water quick-add earns its place as a *one-tap log* that feeds the day view. Dedicated water reminders are what users switch off. Mizan's digest cap (max 3 per day) and "anytime items never get their own cards" (red line 9) match what satisfied users do anyway.
- **[Interpretation]** Plant Nanny's virtual-pet mechanic is a game element. Mizan allows those on habits only, so it is not a model for intake.

### Gaps
- No retention, DAU or churn figures for WaterMinder, Waterllama or Plant Nanny.
- No study on notification fatigue specific to hydration apps.

---

## 7. Pricing models and price points (context only)

### Takeaway
Prices cluster at about $3–7 per month for consumer to-do apps, $10 per month for Tiimo and $17–22 per month for Sunsama. Things is the notable one-time-purchase holdout. Medication apps are moving from free toward paid; Apple and Samsung now give the basics away free in the OS.

### Cited Findings
- Things 3: one-time purchase per platform. Launch prices (2017) were Mac $49.99, iPad $19.99, iPhone $9.99; no subscription. — [MacRumors 2017-05-18](https://www.macrumors.com/2017/05/18/things-3-task-manager-for-mac-ios-and-apple-watch/); [Cultured Code store](https://culturedcode.com/things/mac/store)
- Todoist Pro from 2025-12-10: $7/month or $60/year; localised $4/month in some countries. — [Todoist Help](https://www.todoist.com/help/articles/todoist-pro-pricing-update-in-2025-bxBvHZuJZ)
- TickTick Premium: $35.99/year (2026). — [ClickUp](https://clickup.com/learn/topic/task-management/tools/ticktick/)
- Any.do Premium: $5.99/month or $35.99/year (App Store, undated). — [App Store](https://apps.apple.com/app/id944960179)
- Sunsama Pro: $17/month yearly or $22 monthly; no free tier (checked 2026-12-18). — [Sunsama pricing](https://sunsama.com/pricing)
- Tiimo: free, premium about $10/month (2025-12). — [Yahoo Tech](https://tech.yahoo.com/ai/apple-intelligence/articles/apples-iphone-app-ai-tool-123900823.html)
- Structured: free core; Pro and subscription payments added on web (2025). — [Structured blog](https://structured.app/blog/structuredfive)
- OmniFocus 4: two-week free trial; the pricing model is not detailed in Omni's letter. — [Omni letter #39](https://www.omnigroup.com/letters/39)
- Medisafe: reportedly free for 2 medications from 2026-01, Premium about $4.99/month or $59.88/year (*reports vary; competitor and forum sources*). — [MoneySavingExpert](https://forums.moneysavingexpert.com/discussion/6645234/medisafe-app-no-longer-free-from-january-1st-2026); [Pillo (competitor)](https://pillo.care/blog/medisafe-not-free-what-to-do)
- MyTherapy: free with optional ad-free and lifetime Plus purchases. — [App Store](https://apps.apple.com/app/id662170995)
- Apple Health Medications and Samsung Health Medications: free, built into the OS or first-party app. — [Apple Support](https://support.apple.com/en-bw/guide/iphone/iph811670c81/ios); [Samsung Newsroom](https://news.samsung.com/us/samsung-announces-new-medications-tracking-feature-for-samsung-health/)

### Inferences
- **[Interpretation]** Things proves a calm, restrained, one-time-purchase app can sustain an independent company for 20 years. That fits Mizan's on-device, no-server stance better than Sunsama-style subscriptions, whose value story depends on cloud integrations.
- **[Interpretation]** Medisafe's 2026 paywall backlash is a caution against gating safety-relevant intake features. It sits alongside Mizan red line 7 (grace never sold or gated) in spirit.

### Gaps
- Current (2026-12) Things prices not independently confirmed beyond the store page and launch reports. Structured Pro price not found.
