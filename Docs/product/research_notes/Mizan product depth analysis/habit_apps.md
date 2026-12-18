# Habit-tracking apps: feature depth, grace mechanics, and what happened to them

Research date: 2026-12-18. "Retrieved 2026-12-18" means the figure was read off a live store listing on that date. Store reviews, Reddit, Product Hunt, Indie Hackers and dev.to posts are **anecdote**. Company blogs, shareholder letters, peer-reviewed papers and developer statements are **evidence**, with the source type named. Third-party estimators (Sensor Tower, AppGoblin, Adapty) are **estimates**.

---

## 1. Per-app profiles: what each ships, how depth is organized, pricing, scale, longevity, reception

### Takeaway
The apps that have lasted longest with high ratings (Streaks since 2015, Loop since 2016, Way of Life since 2010) ship a small, stable core and offer grace as one simple tool, a "skip" or a forgiving score. The apps that grew big (Fabulous, Finch) grew on content, a companion and coaching, sold by subscription. Complaints about them are mostly about billing and upselling, not about having too many habit settings. Habitify is the clearest case of an app piling on features over time (AI, MCP, app blocking, challenge leaderboards).

### Cited Findings

#### Streaks (Crunchy Bagel, iOS only)
- It was designed with a deliberate cap. At launch it allowed only six goals: "One of the app's most opinionated design decisions from the start was to limit users to tracking just six goals." The stated reason: "Limiting the number of goals was meant to constrain users to an achievable number of goals and helped reduce complexity." The reviewer adds that "Streaks is an app in which you shouldn't spend a lot of time." (John Voorhees, c. July 2017.) — [MacStories, Streaks 3 Review](https://www.macstories.net/reviews/streaks-3-review/)
- It won an Apple Design Award in 2016. MacStories says its focus on ease of use is "what undoubtedly won it an Apple Design Award in 2016." — [MacStories](https://www.macstories.net/reviews/streaks-3-review/)
- The cap has grown over time: 6 at launch, later 12 (older store listing text, seen only in a search snippet and not verified), and **up to 24 tasks** across four pages of six as of the US listing retrieved 2026-12-18. — [App Store US](https://apps.apple.com/us/app/streaks/id963034692); [MacStories](https://www.macstories.net/reviews/streaks-3-review/)
- What it ships today (retrieved 2026-12-18): negative tasks for breaking bad habits, timed tasks with Live Activity, auto-completion from 80+ Apple Health data types, Screen Time tasks, flexible schedules, weekly and monthly goals, widgets, Apple Watch, Shortcuts, iCloud sync, Family Sharing. The listing does not mention skip, pause or rest days. Rated 4.8 from 27K ratings, Editors' Choice, version 11.6.3. It is a paid-upfront app; one review cites $5.99. — [App Store US](https://apps.apple.com/us/app/streaks/id963034692)
- Review quotes (anecdote). Praise: "Streaks seems to hit that perfect balance between simplicity and functionality." Complaint: "Two times a day should mean two instances… not 4 minutes or 2 minutes total." — [App Store US](https://apps.apple.com/us/app/streaks/id963034692)
- Reviews are split on the cap (anecdote). One reviewer appreciates that the limit "forces you to focus." Another wanted it to be a recommended default rather than a hard cap. — [App Store listings, via search](https://apps.apple.com/gb/app/id963034692?l=en-gb)
- No revenue or download figures were found.

#### Loop Habit Tracker (Álinson Santos Xavier / iSoron; Android; open source)
- Scope and positioning: "minimalist, lightweight", "unlimited habits, all features available to everyone, and no in-app purchases", "completely ad-free and open source", no account and no internet needed, export to CSV or SQLite, Tasker integration. Licensed GPLv3. Copyright runs 2016–2025. — [Loop README](https://raw.githubusercontent.com/iSoron/uhabits/dev/README.md)
- Its grace mechanic is the score, not the streak. Habit strength is computed by exponential smoothing: "a short lapse after a long streak doesn't wipe out your progress." — [Loop README](https://raw.githubusercontent.com/iSoron/uhabits/dev/README.md)
- Skip: a dash marks a day as skipped. The score is unchanged and the streak doesn't break. The intended use is when a habit can't be done, for example because it needs a particular location and you're away. **Skip days can be turned off in settings.** A poor score "recovers quickly with a few repetitions", but frequent breaks lower it. (Maintainer FAQ, Dec 28, 2020.) — [GitHub Discussion #689](https://github.com/iSoron/uhabits/discussions/689)
- Feature requests go through GitHub Discussions. — [Loop README](https://raw.githubusercontent.com/iSoron/uhabits/dev/README.md)

#### Habitify (Unstatic Ltd Co, iOS/Android/Mac/Web; since 2016)
- Pricing (retrieved 2026-12-18): Pro $8.99/month, $49.99/year, lifetime listed at both $119.99 and $59.99; Plus $29.99/year; family plans $11.99/month and $89.99/year. Free users can create unlimited habits, but those beyond the basic limit are "view-only". A 2020 developer reply mentions a free limit of 3 habits. — [App Store US](https://apps.apple.com/us/app/habitify-routine-habit-tracker/id1111447047)
- Features keep accumulating (retrieved 2026-12-18): done / skip / missed states; pause "anytime life changes"; a February 2026 "mindful pause" for noting why a habit was skipped or failed; areas (Plus); mood and notes; timers (Pomodoro on Pro); **Habi AI** companion; **API/MCP for ChatGPT and Claude**; **Habit Gate**, which blocks apps through Screen Time until a habit is verified by photo, location, NFC, Health or Screen Time; **challenges with leaderboards**; Health, Fitbit, Strava and RescueTime integrations. Version 55.0.0 (Dec 9). Claims "3M+ people… 20M+ habits since 2016." Rated 4.6 from 7.2K ratings. — [App Store US](https://apps.apple.com/us/app/habitify-routine-habit-tracker/id1111447047)
- Scale (company statement, 2020): about 1M downloads and $21,000/month, "from $0 in 6 months". — [Habitify blog / Failory interview](https://habitify.me/blog/from-0-in-6-months-to-1m-downloads-and-21-000-month-the-story-of-habitify-the-habit-tracker-app); [Indie Hackers: 890k installs and $21k/mo after 4 yrs](https://www.indiehackers.com/product/habitify/reached-890k-installs-and-21k-mo-after-4yrs--LxaneA80hrhdxNgZLLC)
- Estimates conflict. AppGoblin puts revenue under $10K/month and installs around 574K on Android. — [AppGoblin](https://appgoblin.info/apps/co.unstatic.habitify)
- On their feedback board, a user asked for a "Grace Day / Optional Day": "Not every day is a 'work' day, but our streaks shouldn't have to suffer for planned rest." It got 2 votes. The team replied that the existing Skip vs. Fail option already does this. — [Habitify feedback board](https://feedback.habitify.me/p/new-habit-logic-grace-optional-days-skip-vs-fail)
- Review quote (anecdote, 2024): "The habits are tied to specific days. That's not great for the neurodivergent brain." An older review (2020) calls the paywall "completely not worth the cost." — [App Store US](https://apps.apple.com/us/app/habitify-routine-habit-tracker/id1111447047)

#### HabitKit (Sebastian Röhl, solo indie, built in Flutter; iOS/Android)
- Built with Flutter. — [Starter Story](https://www.starterstory.com/habit-kit-breakdown)
- Self-reported figures (founder's year-in-review, Dec 31, 2025): 272,000 App Store and 290,000 Google Play downloads. The post doesn't make clear whether these are 2025-only or cumulative. Ratings 4.8 from 6,630 on iOS and 4.6 from 9,443 on Android. "Made over $600k in total revenue with HabitKit." The business totals ($602,000 revenue, $28,000 MRR, 25,100 active subscribers) sit next to another app (FocusKit), so they may cover the whole portfolio. — [Röhl, "2025 – The Year That Changed Everything"](https://sebastianroehl.substack.com/p/2025-the-year-that-changed-everything)
- In 2024 he reported $10K MRR. — [Röhl 2024 review](https://sebastianroehl.substack.com/p/2024-my-indie-app-business-year-in); [Indie Hackers: $15k/mo](https://www.indiehackers.com/post/how-building-in-public-got-my-habit-tracking-mobile-app-to-15k-mo-DCOYyF9O14dBnuGkkaQR)
- 2025 changes were refinements, not new feature areas: the "completions per day" limit was removed, emoji support added, the detail view redesigned, and reminders rebuilt to allow several per habit. "Sometimes you need to step back and redesign things properly." — [Röhl 2025](https://sebastianroehl.substack.com/p/2025-the-year-that-changed-everything)

#### Atoms (James Clear / Atomic Development Inc.; launched February 2024)
- At launch, premium cost $120/year. Entrepreneur compared it with a competitor's $9 lifetime price. — [Entrepreneur](https://entrepreneur.com/business-news/james-clears-atoms-app-helps-build-atomic-habits/473491)
- Retrieved 2026-12-18: Pro $4.99/month or $39.99/year (a review cites $9.99/month). Features: identity-based guided habit creation, daily lessons and a Mindset library, Apple Watch, daily goals (v3.1.0), habit stacking (v3.4.0), Focus mode with Spotify music (v2.6.0). Rated 4.8 from about 11K ratings, Editors' Choice, version 3.5.0. — [App Store US](https://apps.apple.com/us/app/-/id6474421906)
- Review complaints (anecdote): price "steep at $9.99 per month", and once a day has passed there is no way to log a habit you actually completed. A third-party reviewer called a three-habit free tier "frankly a non-starter". — [App Store US](https://apps.apple.com/us/app/-/id6474421906); [YourStory review](https://yourstory.com/2024/05/james-clear-atoms-app-transform-habits)
- Clear's own grace rule is "never miss twice" (interview). — [My Morning Routine interview](https://mymorningroutine.com/james-clear/)

#### Finch (Finch Care Public Benefit Corporation; iOS/Android; released 2021)
- Retrieved 2026-12-18: 4.9 from about **787K ratings**, Editors' Choice. Finch Plus is priced $5.99–$69.99, and there is a $7.99 "Guardian Program". Features: virtual pet bird, morning and evening check-ins, goal tracker, bullet journal, breathing, quizzes (anxiety, depression, body image), mood tracker, sleep, insights. Version 3.73.249. — [App Store US](https://apps.apple.com/us/app/finch-self-care-pet/id1528595748)
- Grace design: a **Pause Mode** keeps the streak paused and preserved and hides most features, including goals, until it is turned off. **Rainbow Stones can repair a streak** after an accidental skipped day. (Help-centre articles; seen through search snippets because the fetch returned 403.) — [Finch Help: Pause Mode](https://help.finchcare.com/hc/en-us/articles/37936144770701-Pause-Mode); [Finch Help: Understanding Streaks](https://help.finchcare.com/hc/en-us/articles/37780736136205-Understanding-Streaks)
- Scale (Sensor Tower, US, Q4 2025, post dated January 2026): one of the five apps featured in US health & fitness (listed last, after Planet Fitness, Flo, Yuka and Strava). Revenue peaked around $550K in early October; downloads reached 153K in December; active users peaked around 9.7M in December. The intro implies these are weekly series but the units are not explicit. Q2 2025 showed about $380K revenue, about 126K downloads and about 8.3M active users. — [Sensor Tower Q4 2025](https://sensortower.com/blog/2025-q4-unified-top-5-health-and-fitness-units-us-600af518241bc16eb8dce802); [Sensor Tower Q2 2025](https://sensortower.com/blog/2025-q2-unified-top-5-health%20and%20fitness-units-us-600af518241bc16eb8dce802)
- Adapty estimates about $1M/month revenue and 600K/month downloads (undated estimate). — [Adapty paywall library](https://adapty.io/paywall-library/finch/)
- Critical journalism (Slate, Sara Jin Li, Sept 6, 2026). Finch "sends only encouragement" even after long absences ("gentle parenting"). But: "Every time I checked off a goal, I'd be flooded with notifications." The app was "doing everything in its power to lull you into spending more time there." The author felt she was "performing wellness rather than actually feeling well." One interviewee found daily logging a chore and quit around month four. Plus is $9.99/month or $69.99/year, with regular upgrade prompts. — [Slate](https://slate.com/technology/2026/09/finch-app-self-care-wellness-review.html)
- Review quotes (anecdote). Praise: "You also don't get penalized/made to feel bad if you don't complete some goals for your day." Complaint: friends quit because "there's no challenge or is not really growing", and some users tick off goals for rewards without doing them. — [App Store US](https://apps.apple.com/us/app/finch-self-care-pet/id1528595748)

#### Fabulous (TheFabulous; incubated at Duke's behavioral-economics lab, 2015)
- Origin: the founders were incubated at Duke University's Behavioral Economics Lab in 2015 (Dan Ariely). — [Wamda, Nov 2016](https://www.wamda.com/2016/11/feeling-fabulous-tunisian-app-helps-healthy-rituals)
- Awards and growth: Material Design Award (2016, "Charming Engagement"), Play Store Editors' Choice and Top Developer, finalist for Most Innovative App. Daily downloads rose from about 300 to 5,000 after the Material redesign. — [Google Design case study](https://design.google/library/engagement-is-fabulous-health-app); [Android Developers Blog, Jan 2018 Android Excellence](https://android-developers.googleblog.com/2018/01/android-excellence-congratulations-to.html?hl=en)
- Current depth (retrieved 2026-12-18): Journeys, daily coaching series, 1:1 coaching, routines with unlimited habits, planner and to-do, live challenges, gratitude journal, affirmations, meditation, breathing, workouts, mood tracking, goal tracker, "AI Helper". In-app purchases range $16.99–$59.99, including an annual subscription and a "Sphere" bundle. Rated 4.4 from 90K ratings, Editors' Choice, version 25.1.1. — [App Store US](https://apps.apple.com/us/app/fabulous-daily-habit-tracker/id1203637303)
- Expert critique (Jason Hreha, The Behavioral Scientist, Mar 6, 2023). The onboarding "asks users to give them a lot of information without first building trust". It acts as a filter: "filtering out everybody who's not very motivated and just letting in the most motivated people… The high motivation levels of the people that make their way through the onboarding process caused change, not the app." User counts are inconsistent inside the app itself ("30 million" on one screen, "22 million" on another). — [The Behavioral Scientist](https://www.thebehavioralscientist.com/articles/fabulous-app-product-critique-onboarding)
- Billing complaints (anecdote). Trial conversions users didn't expect, hard cancellation, and charges through a web signup that bypasses app-store billing. These come from a BBB Scam Tracker entry and review aggregators, not from any regulator finding. — [BBB Scam Tracker](https://www.bbb.org/scamtracker/lookupscam/1074094); [Kimola Google Play review analysis](https://kimola.com/reports/unlock-insights-fabulous-app-user-feedback-report-google-play-154052)

#### Habitica (HabitRPG, Inc.; since 2013; gamification contrast)
- Founded in 2013 through a Kickstarter that raised over $40K against a $25K goal. Renamed from HabitRPG in July 2015. Code is GPL-3.0. Moderators left after a disagreement with staff in December 2022. The Tavern and guilds were removed on August 8, 2023, and much of the community moved to Discord. — [Wikipedia: Habitica](https://en.wikipedia.org/wiki/Habitica)
- The official reason for cutting a feature: guilds and the Tavern "are utilized by a disproportionately small percentage of our player base", and removing them avoids "restricting access in regions where more active content oversight than we can provide is required." — [Habitica Wiki: Tavern and Guild Shutdown FAQ](https://habitica.fandom.com/wiki/Tavern_and_Guild_Shutdown_FAQ)
- Grace: "Rest in the Inn", now "Pause Damage" / "Pause your Dailies" in Settings, exists for when players are "ill, on vacation, or otherwise unable" to do their Dailies. It stops health loss, but on a boss quest other party members' missed Dailies still damage you. — [Habitica Wiki: Rest in the Inn](https://habitica.fandom.com/wiki/Rest_in_the_Inn)
- Wikipedia cites a 2019 study titled "Counterproductive effects of gamification: An analysis on the example of the gamified task manager Habitica" (findings not summarized there). — [Wikipedia](https://en.wikipedia.org/wiki/Habitica)
- Unverified anecdote: a Canary article claims there have been "no significant updates to the app in years" and reports unauthorized subscription charges. — [The Canary](https://www.thecanary.co/50j0)

#### Way of Life (Way of Life ApS, Denmark; "trusted since 2010")
- Retrieved 2026-12-18: Yes / No / Skip / Erase per day; trend lines and a "Trend pill" that flags habits needing attention; "Premium simply unlocks unlimited habits" ($14.99–$44.99 one-off tiers). Rated 4.8 from 5.4K ratings, version 4.7.0, copyright 2010–2026. — [App Store US](https://apps.apple.com/us/app/-/id393159800)
- Review quote (anecdote): "I've possibly tried every habit app, and keep coming back to this one." (2021) Complaint: "I have tried everything to sync across devices. But, it never works." — [App Store US](https://apps.apple.com/us/app/-/id393159800)
- Per search snippets of store replies: skip keeps the streak, and the developer says a "vacation mode" for longer pauses is planned (not confirmed as shipped). A third-party reviewer says the core experience "hasn't changed much in years" and praises that it "doesn't lead with streaks". — [App Store (NO)](https://apps.apple.com/no/app/way-of-life-habit-tracker/id393159800); [Macaron review](https://macaron.im/en/blog/way-of-life-habit-tracker-review)

#### Productive (iOS, id983826477)
- The listing says you can "create, complete, stop, or pause habits whenever it is convenient". Review anecdote: on the every-day schedule, missing a day loses the streak; complaints about subscription pricing and a confusing "free trial" button. — [App Store](https://apps.apple.com/app/id983826477); [JustUseApp reviews](https://justuseapp.com/en/app/983826477/productive-habit-tracker/reviews)

#### Strides (comparison point for a documented "no skip" decision)
- On a 2017 request to "Skip/pause habit (without failing)", the founder (Kyle Richey, Oct 11, 2017) declined: "No, and this is very intentional, based on lots of research." His reasoning: once skipping has no effect, "it becomes far too easy to skew your stats and the entire system breaks down." His advice was to do a reduced version and log Yes, or add a note. Status: Declined, 4 votes. — [Strides UserVoice](https://strides.uservoice.com/forums/249947-vote-on-features/suggestions/31798639-skip-pause-habit-without-failing)

### Inferences
- *Interpretation.* The apps still going after 10+ years (Way of Life, Streaks, Loop) each have one small, stable core and one simple grace tool (skip, or a forgiving score). Their changes over the years were refinements, such as Streaks raising its cap from 6 to 24 and HabitKit redesigning reminders, not new layers. Depth in these apps arrives as integrations (Health, Shortcuts) more than as more rules.
- *Interpretation.* Streaks shows a hard limit can be a selling point (an Apple Design Award, and reviewers praising the focus), but it also gave in over time (6, then 12, then 24). A hard cap kept for its own sake doesn't seem to hold.
- *Interpretation.* Fabulous's depth is content (journeys, coaching, challenges), not habit-rule configuration. Hreha's critique suggests the depth works as a filter for people who are already motivated. That is the opposite of Mizan's target user, "people who don't move until nudged".
- *Interpretation.* Finch's 787K ratings at 4.9 show that a no-punishment, encouragement-only design can coexist with scale. Its grace is two simple tools: a pause, and a repair paid for with in-app currency. Mizan's red lines would not allow a repair bought with currency, but Pause Mode carries over directly.

### Gaps
- Loop's Play Store download count and rating (the fetch returned truncated content). The F-Droid page has no download counts.
- I found no GitHub issues where Loop's maintainer explicitly declines a feature as "out of scope". Only the FAQ's design rationale was found.
- No revenue or download figures for Streaks, Way of Life, Productive or Atoms. Fabulous's user counts are self-reported and contradict each other (22M vs 30M).
- **Done** (habit tracker): no primary information was collected. This is a gap.
- The HabitKit App Store listing (free-tier limit, current price) could not be fetched (404 on the guessed URL).

---

## 2. Which lasted with small scope vs. grew with content, and what drove each

### Takeaway
Long-lived, small-scope apps were carried by simplicity, design recognition and trust (Streaks: Apple Design Award 2016; Loop: free, open source, private; Way of Life: unchanged core since 2010). Fast-growing apps were carried by a companion pet (Finch), content and coaching (Fabulous), RPG gamification (Habitica), or a famous author's brand plus content (Atoms). The gamified, community-heavy one (Habitica) later cut social features and lost its volunteer moderators.

### Cited Findings
- **Streaks**: the drivers are design awards and focus. Apple Design Award 2016; "constrain users to an achievable number of goals and helped reduce complexity." — [MacStories](https://www.macstories.net/reviews/streaks-3-review/). Still updated, rated 4.8 from 27K ratings, Editors' Choice (retrieved 2026-12-18). — [App Store](https://apps.apple.com/us/app/streaks/id963034692)
- **Loop**: the drivers are free, unlimited, open source and private. "No limits… no in-app purchases", "ad-free and open source", no account; maintained 2016–2025. — [README](https://raw.githubusercontent.com/iSoron/uhabits/dev/README.md)
- **Way of Life**: the driver is longevity with a stable core. Since 2010, Yes/No/Skip, rated 4.8 from 5.4K ratings. — [App Store](https://apps.apple.com/us/app/-/id393159800)
- **Finch**: the drivers are the companion pet and no-guilt tone. Rated 4.9 from about 787K ratings; Sensor Tower lists it among the five featured US health & fitness apps in Q4 2025. — [App Store](https://apps.apple.com/us/app/finch-self-care-pet/id1528595748); [Sensor Tower](https://sensortower.com/blog/2025-q4-unified-top-5-health-and-fitness-units-us-600af518241bc16eb8dce802)
- **Fabulous**: the drivers are behavioral-science branding, design awards and content. Material Design Award 2016; daily downloads went from 300 to 5,000 after the redesign. — [Google Design](https://design.google/library/engagement-is-fabulous-health-app). Has since grown into coaching, journeys, challenges and an AI helper. — [App Store](https://apps.apple.com/us/app/fabulous-daily-habit-tracker/id1203637303)
- **Habitica**: the driver is RPG gamification and community. It cut the Tavern and guilds in 2023 because they were used by "a disproportionately small percentage" of players and needed moderation it could not provide. — [Habitica Wiki FAQ](https://habitica.fandom.com/wiki/Tavern_and_Guild_Shutdown_FAQ); [Wikipedia](https://en.wikipedia.org/wiki/Habitica)
- **Atoms**: the drivers are author brand plus lessons. Launched February 2024 at $120/year; now $39.99/year with habit stacking, focus music and lessons added. — [Entrepreneur](https://entrepreneur.com/business-news/james-clears-atoms-app-helps-build-atomic-habits/473491); [App Store](https://apps.apple.com/us/app/-/id6474421906)
- **HabitKit**: the drivers are a simple GitHub-style grid, building in public, and cheap pricing. It is a solo-developer business at about $600K lifetime revenue (self-reported, Dec 2025). — [Röhl 2025](https://sebastianroehl.substack.com/p/2025-the-year-that-changed-everything); [Indie Hackers](https://www.indiehackers.com/post/how-building-in-public-got-my-habit-tracking-mobile-app-to-15k-mo-DCOYyF9O14dBnuGkkaQR)
- **Duolingo** (lesson on simplicity): streaks were first tied to XP, which confused users. Simplifying the rule to completing one lesson a day made streaks more effective. "Your streak or goal feature should be easy to understand at a glance." "Streaks are an engaging tool, but they can't make up for a weak product." (Jackson Shuttleworth, Lenny's Podcast, Dec 15, 2024.) — [Lenny's Newsletter](https://www.lennysnewsletter.com/p/behind-the-product-duolingo-streaks)

### Inferences
- *Interpretation.* Two models succeed, and they don't mix well. In the **tool** model (Streaks, Loop, Way of Life, HabitKit), the user brings the motivation and the app is quick, trustworthy and simple. In the **companion/content** model (Finch, Fabulous), the app supplies motivation through narrative, a pet or coaching. Mizan's target user, who "doesn't move until nudged", sits nearer the companion side in motivation. But Mizan's red lines (no rewards for worship, no currency) rule out Finch's actual engines: coins, rewards and adventures. That leaves Mizan with the tool model's simplicity plus a gentle, encouraging tone.
- *Interpretation.* Duolingo's XP-to-one-lesson simplification is the best-documented case of a large company cutting a rule to improve a streak. It suggests that "21 of the last 28", floors, reserves and make-up windows all need to be understandable at a glance, or they will undercut each other.

### Gaps
- No primary interview with Crunchy Bagel explaining why the cap was raised from 6 to 12 to 24.
- No dated churn or longevity comparison across these apps (for example DAU over the years) is publicly available.

---

## 3. Documented feature decisions (add / cut / hide / decline) and their outcomes

### Takeaway
Documented decisions with measured outcomes come almost entirely from Duolingo. For the habit apps themselves, there are documented decisions (Streaks' cap, Strides refusing skip, Habitica cutting social spaces, Loop making skip optional, HabitKit removing a limit) but no published outcome data.

### Cited Findings
- Duolingo **added** the option to equip up to two Streak Freezes. Result: "+0.38%" relative daily active learners, and it "did not encourage more days off". (Duolingo blog, Jan 31, 2022.) — [Duolingo Blog](https://blog.duolingo.com/how-duolingo-streak-builds-habit/)
- Duolingo **added** milestone streak animations. Result: +1.7% chance that a new learner is still active on day 7. — [Duolingo Blog, 2022](https://blog.duolingo.com/how-duolingo-streak-builds-habit/)
- Duolingo **tested the Weekend Amulet**: learners offered it were 4% more likely to return a week later and 5% less likely to lose their streak. Duolingo's conclusion: "by giving learners the option to take a break, they're actually more likely to do more in the long run." (Kai Herng Loh, May 10, 2017.) — [Duolingo Blog](https://blog.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals)
- Duolingo **simplified** the streak rule from XP to one lesson a day; it ran 600+ streak experiments over about 4 years. Letting users choose their own streak goal "significantly increased retention" (no figures given). — [Lenny's Podcast, Dec 15, 2024](https://www.lennysnewsletter.com/p/behind-the-product-duolingo-streaks)
- Duolingo **ran a one-time Streak Revival** (June 2026): "15.4 million learners revived their streaks, including nearly 8 million users who had no active streak." "It shows how much the streak matters to our learners." CURR is at an "all-time high of 84%". DAU 58.7M (+23% YoY). (Q2 2026 shareholder letter, Aug 5, 2026.) — [SEC 8-K, Duolingo Q2 2026 letter](https://www.sec.gov/Archives/edgar/data/0001562088/000162828026053299/q2fy26duolingo6-30x26share.htm)
- Duolingo **capped notifications** with the rule "protect the channel". More notifications required CEO approval. The first big streak win was a late-night "streak saver" notification. (Jorge Mazal, former CPO, Feb 28, 2023.) — [Lenny's Newsletter](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- Streaks **limited** goals to six "to constrain users to an achievable number of goals and… reduce complexity", then raised the limit (24 as of 2026-12-18). — [MacStories](https://www.macstories.net/reviews/streaks-3-review/); [App Store](https://apps.apple.com/us/app/streaks/id963034692)
- Strides **declined** skip/pause in 2017 ("very intentional, based on lots of research"). Users kept asking for it in comments until 2021. — [Strides UserVoice](https://strides.uservoice.com/forums/249947-vote-on-features/suggestions/31798639-skip-pause-habit-without-failing)
- Loop **made skip optional**: it exists, but "can be disabled in the settings". — [GitHub #689](https://github.com/iSoron/uhabits/discussions/689)
- Habitica **cut** the Tavern and guilds on Aug 8, 2023, citing low usage and moderation burden; the community moved to Discord. — [Habitica Wiki](https://habitica.fandom.com/wiki/Tavern_and_Guild_Shutdown_FAQ); [Wikipedia](https://en.wikipedia.org/wiki/Habitica)
- HabitKit **removed** its "completions per day" limit and rebuilt reminders in 2025. — [Röhl 2025](https://sebastianroehl.substack.com/p/2025-the-year-that-changed-everything)
- Habitify **added** AI, MCP, Habit Gate and challenge leaderboards (2025–2026). No outcome data. — [App Store](https://apps.apple.com/us/app/habitify-routine-habit-tracker/id1111447047)

### Inferences
- *Interpretation.* The one grace mechanic with published A/B results (Duolingo's freeze and amulet) shows **small positive** effects (+0.38% DAU, +4% week-later return, −5% streak loss) and no increase in days off. That supports having *some* pre-committed break mechanism. It does not show that stacking several grace layers adds value.
- *Interpretation.* Strides shows the cost of having no excused state: years of user pushback. Loop shows the cheap middle ground: one skip state that leaves the score unchanged, and that the user can turn off.

### Gaps
- No published outcome data for any habit-app feature cut or addition outside Duolingo.
- Duolingo's specific results for the Streak Freeze segment (episode chapter at 46:59) and Perfect Streak (58:15) aren't in the show notes. The transcript was not retrieved.

---

## 4. Grace mechanics: evidence and what users ask for (including "excused" days)

### Takeaway
There is solid evidence that broken streaks reduce continuation, and that being able to repair them, or having a pre-armed break, softens that. Effects are modest but consistently positive. Users of many apps explicitly ask for vacation, sick and holiday exclusions, so demand for "excused" states is real. In most apps grace is a single mechanism (skip, pause, freeze or repair), not several layers.

### Cited Findings

#### Experimental and academic evidence
- **Silverman & Barasch (Journal of Consumer Research, Vol. 49 No. 6, April 2023)**: a logged streak becomes a goal in itself, and after a break "people will divert their attention to new things because their record no longer represents them." Messaging that highlights a recent failure, even alongside a nudge to get back on track, "typically does not work." The suggested alternatives are offering a new goal, or adjusting the goal period so there are fewer chances to break. — [CU Boulder Leeds School, Apr 20, 2023](https://www.colorado.edu/business/news/2023/04/20/research-streaks-marketing-tech-barasch)
- The same paper's abstract: the effect of a broken streak "is amplified when consumers attribute a break in the streak to themselves rather than to external factors, and attenuated when consumers can 'repair' a broken streak." — [INSEAD publication page](https://www.insead.edu/faculty-research/publications/journal-articles/or-track-how-broken-streaks-affect-consumer); [UDSpace](https://udspace.udel.edu/items/42ce576b-8e1f-429a-8541-e29e48dbcfbb)
- In one exercise-app study, about 66% continued when the streak was intact versus about 58% when it was broken. (These figures come from a search-result summary of University of Delaware coverage and were not verified by a direct fetch.) — [UDaily, March 2024](https://udel.edu/udaily/2024/march/power-of-streaks-motivation-jackie-silverman)
- **Lally et al. (2010, UCL, 96 participants)**: "missing one opportunity to perform the behaviour did not materially affect the habit formation process", but very inconsistent people did not form habits. Median time to automaticity was 66 days, ranging from 18 to a predicted 254. — [UCL News](https://www.ucl.ac.uk/news/2009/aug/how-long-does-it-take-form-habit); [James Clear summary](https://jamesclear.com/new-habit)

#### Duolingo (company evidence)
- Streak Freeze: equip up to two; +0.38% DAU; no increase in days off (Jan 31, 2022). — [Duolingo Blog](https://blog.duolingo.com/how-duolingo-streak-builds-habit/)
- Weekend Amulet: +4% return a week later, −5% streak loss. Weekend DAU dips "by as much as 5-10%" (May 10, 2017). — [Duolingo Blog](https://blog.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals)
- Streak Wager (a currency bet): +14% day-7 retention (2017). This mechanic is incompatible with Mizan's no-currency rule and is listed for completeness only. — [Duolingo Blog](https://blog.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals)
- Streak Revival (June 2026): 15.4M revived, about 8M of them with no active streak (Aug 5, 2026). — [SEC 8-K](https://www.sec.gov/Archives/edgar/data/0001562088/000162828026053299/q2fy26duolingo6-30x26share.htm)
- The share of DAU with a 7+ day streak grew almost 3x, to more than half of DAU; streak freezes were one of several streak improvements credited (Feb 2023). — [Lenny's Newsletter](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- Unofficial details (fan guide, **not primary**): you can hold at most 2 freezes, reportedly more after 100 days; Super subscribers get 1 free repair a month and others may be offered a paid repair. — [DuolingoGuides](https://duolingoguides.com/tools/streak-calculator/)
- Critique: paid streak repair is described as "a direct source of money for the company for just a digital badge." — [CU Boulder](https://www.colorado.edu/business/news/2023/04/20/research-streaks-marketing-tech-barasch); [Deceptive Design](https://www.deceptive.design/articles/when-a-user-uses-duolingo-on-a-series-of-consecutive-days-this-is-called-a-streak-if-users-miss-a-day-they-can-pay-to-repair-it)

#### What other habit apps offer

| App | Grace mechanism(s) | Source |
|---|---|---|
| Loop | Skip day (score and streak unchanged; can be disabled); forgiving exponential score | [#689](https://github.com/iSoron/uhabits/discussions/689), [README](https://raw.githubusercontent.com/iSoron/uhabits/dev/README.md) |
| Habitify | Skip vs Fail; pause; "mindful pause" reason note (Feb 2026) | [App Store](https://apps.apple.com/us/app/habitify-routine-habit-tracker/id1111447047), [feedback](https://feedback.habitify.me/p/new-habit-logic-grace-optional-days-skip-vs-fail) |
| Finch | Pause Mode (streak preserved, goals hidden); Rainbow Stone streak repair | [Help: Pause Mode](https://help.finchcare.com/hc/en-us/articles/37936144770701-Pause-Mode), [Help: Streaks](https://help.finchcare.com/hc/en-us/articles/37780736136205-Understanding-Streaks) |
| Habitica | Rest in the Inn / Pause Damage (for illness or vacation) | [Wiki](https://habitica.fandom.com/wiki/Rest_in_the_Inn) |
| Way of Life | Skip (keeps streak); vacation mode "planned" | [App Store](https://apps.apple.com/us/app/-/id393159800), [App Store NO](https://apps.apple.com/no/app/way-of-life-habit-tracker/id393159800) |
| Productive | Pause/stop habit | [App Store](https://apps.apple.com/app/id983826477) |
| Streaks | Not stated on listing (uses weekly/monthly goal schedules) | [App Store](https://apps.apple.com/us/app/streaks/id963034692) |
| Strides | None, deliberately (log a reduced version or add a note) | [UserVoice](https://strides.uservoice.com/forums/249947-vote-on-features/suggestions/31798639-skip-pause-habit-without-failing) |
| Duolingo | Freeze (pre-armed), Weekend Amulet (tested 2017), repair, one-off Revival event | see above |

#### Do users ask for "excused" days? (anecdote unless noted)
- Strides users, 2016–2021: "Done / Not done choice is too limited." "The habit is JUST NOT RELEVANT when on vacation, away from work, etc." Requests to exclude vacation and sick days. — [Strides UserVoice](https://strides.uservoice.com/forums/249947-vote-on-features/suggestions/31798639-skip-pause-habit-without-failing)
- A Habitify user asked for a planned-rest "Optional Day": "our streaks shouldn't have to suffer for planned rest." — [Habitify feedback](https://feedback.habitify.me/p/new-habit-logic-grace-optional-days-skip-vs-fail)
- A Way of Life user asked to pause without losing a streak, and the developer promised a vacation mode. — [App Store NO](https://apps.apple.com/no/app/way-of-life-habit-tracker/id393159800)
- Habitica's pause is explicitly framed around being "ill, on vacation". — [Habitica Wiki](https://habitica.fandom.com/wiki/Rest_in_the_Inn)
- A Substack essay titled "Counting sick days against you" criticizes trackers that penalize illness (not fetched). — [The Bumpy Ride](https://thebumpyride.substack.com/p/counting-sick-days-against-you)
- Duolingo manually restored a hospitalized 10-year-old's 301-day streak after a parent's plea (press anecdote). This shows demand for an "excused for illness" outcome that the product didn't offer as a self-serve state. — [Dexerto](https://www.dexerto.com/entertainment/duolingo-restores-301-day-streak-for-hospitalized-10-year-old-after-moms-plea-3397690/)

### Inferences
- *Interpretation.* The evidence maps onto Mizan's four layers unevenly:
  - **Excused / Sick / Travelling state periods** match the most frequently requested feature (vacation and sick exclusions; Strides, Habitify, Way of Life, Habitica) and Silverman & Barasch's attribution finding: breaks caused by outside events hurt less, so labelling them as external should protect motivation. **Strongest case to keep.**
  - **Welcome-back after a gap** matches the research advice against dwelling on the failure and offering a fresh goal instead, and Duolingo's Revival result (8M users with no active streak came back). **Strong case to keep.** It is also cheap because it needs no setup.
  - **Reserves (2 per habit)** are the analogue of Duolingo's freeze: a small measured gain (+0.38% DAU) and no increase in days off. **Weak to moderate case.** If Mizan uses a rolling-consistency score ("21 of last 28"), as Loop's forgiving score does, a missed day already costs little, so reserves are largely redundant. Each mechanism that forgives is another rule users have to understand (Duolingo: "easy to understand at a glance").
  - **Make-up windows** are the analogue of streak repair. Research says repair softens the damage of a break, but every real implementation found ties repair to money or currency (Duolingo, Finch Rainbow Stones). Under Mizan's red lines, a free make-up window is ethically fine, but its job overlaps with both reserves and the rolling window. **Weakest case among the four**, unless the rolling window is dropped.
- *Interpretation.* No app in this set ships more than two grace mechanisms that the user directly sees (Duolingo comes closest: freeze plus repair plus occasional events). Four layers put Mizan well beyond every comparable app, and no app shows evidence that more layers help.

### Gaps
- No published data on how often users actually use skip, pause or vacation features in any habit app.
- No A/B evidence comparing a rolling-window consistency metric with a consecutive streak plus freezes.
- No primary Duolingo documentation of the current freeze cap or repair rules (only a fan guide).
- Duolingo's "how to keep your streak on vacation" blog post was found but not fetched. — [Duolingo Blog](https://blog.duolingo.com/how-to-keep-your-streak-on-vacation)

---

## 5. Streak guilt: does breaking a streak cause quitting, and have apps moved away from streaks?

### Takeaway
Peer-reviewed research confirms that broken streaks reduce continuation, especially when people blame themselves. Evidence that apps *moved away from* streaks is thin and self-reported; I found no major app that publicly replaced streaks with rolling or weekly goals and published results. The large players kept streaks and added forgiveness instead. Loop and Way of Life never centred streaks in the first place.

### Cited Findings
- Broken streaks cause abandonment and a shift of attention elsewhere, and failure-highlighting messages don't win people back (JCR 2023). — [CU Boulder](https://www.colorado.edu/business/news/2023/04/20/research-streaks-marketing-tech-barasch)
- Loop's design rationale explicitly rejects resetting to zero: "Unlike many 'don't break the chain' apps, a short lapse after a long streak doesn't wipe out your progress." — [Loop README](https://raw.githubusercontent.com/iSoron/uhabits/dev/README.md)
- Finch's no-punishment approach (Slate, Sept 2026): it "sends only encouragement", and when a user went quiet it sent a notification that the bird missed her. The critic found that pull itself manipulative ("lull you into spending more time there"). — [Slate](https://slate.com/technology/2026/09/finch-app-self-care-wellness-review.html)
- **Self-reported, uncontrolled (treat as anecdote):** WoW Brain, a cognitive-training app, removed its streak counter after about 8 months and replaced it with a welcome-back message and a "what changed" delta. It reports DAU/MAU went from 0.34 to 0.41, 7-day retention for users returning from a break from 22% to 47%, and WAU up 18%. There was no control group, no sample size, and no date or author. In interviews, "about half" said they avoided the app for one to two weeks after breaking a streak. — [WoW Brain blog](https://wow-brain.com/blog/removed-streaks-dau)
- Anecdote (Product Hunt / Indie Hackers / dev.to): a user hit day 40 out of guilt, then quit and never reopened the app ("it just delayed the uninstall"); a developer quit on day 47 after one missed workout reset the count. These are posts by people promoting competing apps. — [Product Hunt discussion](https://www.producthunt.com/p/general/do-streaks-build-habits-or-just-delay-churn); [Indie Hackers](https://www.indiehackers.com/post/im-removing-the-streak-counter-from-my-habit-app-here-s-why-7d2a6179dd); [dev.to](https://dev.to/skaraz/why-your-habit-tracker-resets-you-to-zero-and-why-thats-psychologically-damaging-5cho)
- Counterpoint: Duolingo reports streaks as its strongest retention lever. 7-day-streak learners are 3.6x more likely to complete a course (correlational). — [Duolingo Blog 2022](https://blog.duolingo.com/how-duolingo-streak-builds-habit/). Mazal notes the 10-day-streak link to lower drop-off is "likely correlation and selection bias". — [Lenny's Newsletter](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)

### Inferences
- *Interpretation.* Mizan's rolling consistency ("21 of the last 28") follows Loop's approach and directly addresses the JCR finding: no single miss resets everything, so there is less of the self-blame that amplifies dropout. It also fits red line 6 (no streak-loss threats). This mechanism alone delivers most of what reserves and make-up windows are meant to deliver.
- *Interpretation.* Duolingo-style streaks work partly through loss aversion (streak-saver notifications, paid repair), which Mizan's red lines forbid. Mizan can't borrow Duolingo's streak *engine*. It can borrow the **simplicity** lesson and the **welcome-back / revival** lesson.

### Gaps
- No peer-reviewed comparison of rolling-window versus consecutive-streak displays.
- Reddit threads (r/getdisciplined, r/habits, r/duolingo) did not surface in search. The guilt anecdotes come from blog and Product Hunt posts, which are weaker and often self-promotional.
- No named major app was found that published results after dropping streaks.

---

## 6. User praise and complaint themes (anecdote, with representative quotes)

### Takeaway
Praise clusters around **simplicity and balance** (Streaks, Way of Life), **no guilt** (Finch), and **guided small steps** (Fabulous, Atoms). Complaints cluster around **billing, paywalls and price** (Fabulous, Atoms, Habitify), **rigid day-binding and no back-logging** (Habitify, Atoms), **upsell and notification pressure** (Finch), and **sync** (Way of Life). Almost no complaint asks for *more* habit-rule depth; the requests are for flexibility (skip, weekly targets, logging past days).

### Cited Findings
- Simplicity praised: "Streaks seems to hit that perfect balance between simplicity and functionality." — [App Store](https://apps.apple.com/us/app/streaks/id963034692)
- Loyalty to a simple app: "I've possibly tried every habit app, and keep coming back to this one." (Way of Life, 2021) — [App Store](https://apps.apple.com/us/app/-/id393159800)
- No guilt praised: "You also don't get penalized/made to feel bad if you don't complete some goals for your day." (Finch) — [App Store](https://apps.apple.com/us/app/finch-self-care-pet/id1528595748)
- Small steps praised: "it starts with baby steps to ensure that you get a feeling of success." (Fabulous, 2022) — [App Store](https://apps.apple.com/us/app/fabulous-daily-habit-tracker/id1203637303)
- Rigid scheduling: "The habits are tied to specific days. That's not great for the neurodivergent brain." (Habitify, 2024) — [App Store](https://apps.apple.com/us/app/habitify-routine-habit-tracker/id1111447047)
- No back-logging: once a day passes, a completed habit can't be logged (Atoms). — [App Store](https://apps.apple.com/us/app/-/id6474421906)
- Price: "steep at $9.99 per month" (Atoms); "completely not worth the cost" (Habitify, 2020). — [Atoms](https://apps.apple.com/us/app/-/id6474421906); [Habitify](https://apps.apple.com/us/app/habitify-routine-habit-tracker/id1111447047)
- Billing traps and cancellation difficulty (Fabulous, BBB Scam Tracker; aggregated Google Play complaints). — [BBB](https://www.bbb.org/scamtracker/lookupscam/1074094); [Kimola](https://kimola.com/reports/unlock-insights-fabulous-app-user-feedback-report-google-play-154052)
- Notification and engagement pressure: "Every time I checked off a goal, I'd be flooded with notifications." (Finch, Slate 2026) — [Slate](https://slate.com/technology/2026/09/finch-app-self-care-wellness-review.html)
- Too easy, no challenge: friends quit Finch because "there's no challenge or is not really growing." — [App Store](https://apps.apple.com/us/app/finch-self-care-pet/id1528595748)
- Counting semantics: "Two times a day should mean two instances…" (Streaks) — [App Store](https://apps.apple.com/us/app/streaks/id963034692)

### Inferences
- *Interpretation.* The flexibility users ask for (skip, not-tied-to-specific-days weekly targets, back-logging) is covered by Mizan's simpler pieces: excused states, rolling consistency, "just mark done". The more elaborate pieces (paths with steps, graduation, if-then setup, floors) don't show up in either praise or complaints across these apps. That neither confirms nor refutes their value, but it means there is no demand signal for them in this dataset.
- *Interpretation.* Finch's "no challenge" complaint is the counter-risk: an app that is too gentle can feel empty. Milestone paths and graduation might fill that role for some users, which argues for **layering** them (progressive disclosure) rather than cutting them outright.

### Gaps
- No systematic sentiment analysis with sample sizes for any app. All quotes are hand-picked store reviews.

---

## 7. Public revenue and download figures (dated)

### Takeaway
Hard, company-reported numbers exist only for Duolingo (SEC filings) and for indie developers who build in public (HabitKit, an early Habitify). Finch and Fabulous figures are estimates or self-claims, and they conflict.

### Cited Findings
| App | Figure | Date | Type | Source |
|---|---|---|---|---|
| Duolingo | DAU 58.7M (+23% YoY); MAU 140.6M; paid subs 12.7M; CURR 84% | Q2 2026 (letter Aug 5, 2026) | Company filing | [SEC 8-K](https://www.sec.gov/Archives/edgar/data/0001562088/000162828026053299/q2fy26duolingo6-30x26share.htm) |
| Duolingo | >50M DAU; >$1B bookings in 2025 | FY2025 (Feb 2026) | Company release | [Duolingo IR](https://investors.duolingo.com/news-releases/news-release-details/duolingo-reports-fourth-quarter-and-full-year-2025-results) |
| Duolingo | DAU grew 4.5x over 4 years; CURR +21% | to early 2023 | Former CPO | [Lenny's Newsletter](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth) |
| Finch | Revenue peak around $550K (early Oct), downloads 153K (Dec), active users around 9.7M (Dec); US; likely weekly series | Q4 2025 | Sensor Tower estimate | [Sensor Tower](https://sensortower.com/blog/2025-q4-unified-top-5-health-and-fitness-units-us-600af518241bc16eb8dce802) |
| Finch | Around $1M/month revenue, 600K/month downloads | undated | Adapty estimate | [Adapty](https://adapty.io/paywall-library/finch/) |
| Finch | 787K ratings, 4.9 | retrieved 2026-12-18 | Store | [App Store](https://apps.apple.com/us/app/finch-self-care-pet/id1528595748) |
| HabitKit | Over $600K lifetime revenue; 272K iOS and 290K Android downloads (period unclear); $28K MRR and 25.1K subs (possibly portfolio-wide) | Dec 31, 2025 | Founder self-report | [Röhl](https://sebastianroehl.substack.com/p/2025-the-year-that-changed-everything) |
| HabitKit | $10K MRR | 2024 | Founder self-report | [Röhl 2024](https://sebastianroehl.substack.com/p/2024-my-indie-app-business-year-in) |
| Habitify | About 1M downloads, $21K/month | 2020 | Company interview | [Habitify blog](https://habitify.me/blog/from-0-in-6-months-to-1m-downloads-and-21-000-month-the-story-of-habitify-the-habit-tracker-app) |
| Habitify | "3M+ people… since 2016"; 7.2K ratings, 4.6 | retrieved 2026-12-18 | Company claim / store | [App Store](https://apps.apple.com/us/app/habitify-routine-habit-tracker/id1111447047) |
| Habitify | Under $10K/month; about 574K Android installs | undated | AppGoblin estimate | [AppGoblin](https://appgoblin.info/apps/co.unstatic.habitify) |
| Fabulous | "30 million" vs "22 million" users (in-app, contradictory) | as of Mar 2023 | Company claim | [Behavioral Scientist](https://www.thebehavioralscientist.com/articles/fabulous-app-product-critique-onboarding) |
| Fabulous | Daily downloads went from about 300 to 5,000 after redesign | c. 2016 | Google case study | [Google Design](https://design.google/library/engagement-is-fabulous-health-app) |
| Fabulous | 90K ratings, 4.4 | retrieved 2026-12-18 | Store | [App Store](https://apps.apple.com/us/app/fabulous-daily-habit-tracker/id1203637303) |
| Streaks | 27K ratings, 4.8 | retrieved 2026-12-18 | Store | [App Store](https://apps.apple.com/us/app/streaks/id963034692) |
| Atoms | About 11K ratings, 4.8 | retrieved 2026-12-18 | Store | [App Store](https://apps.apple.com/us/app/-/id6474421906) |
| Way of Life | 5.4K ratings, 4.8 | retrieved 2026-12-18 | Store | [App Store](https://apps.apple.com/us/app/-/id393159800) |
| Habitica | Kickstarter raised over $40K (2013) | 2013 | Wikipedia | [Wikipedia](https://en.wikipedia.org/wiki/Habitica) |

### Inferences
- *Interpretation.* US iOS rating counts are a rough proxy for reach: Finch (787K) far exceeds Fabulous (90K), Streaks (27K), Atoms (11K), Habitify (7.2K) and Way of Life (5.4K). The companion model reached far more people than any pure tracker. Among pure trackers, the deliberately constrained Streaks has the most ratings, despite being paid upfront and iOS-only.
- *Interpretation.* A solo developer with a simple tracker (HabitKit) reached about $600K lifetime revenue. A small, excellent core is commercially viable without content depth.

### Gaps
- No public revenue for Streaks, Loop (free), Way of Life, Atoms, Productive, Done or Habitica.
- Sensor Tower's Finch units (weekly or monthly) are not explicit. AppGoblin's iOS install figure for Finch (42.1M), seen only in a search snippet, is not credible without methodology and is excluded.
- No Appfigures or AppMagic public figures were retrievable (gated).
