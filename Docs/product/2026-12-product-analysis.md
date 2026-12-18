# Keep the engine, rebuild the front door

**Mizan product analysis and market research, 2026-12-18.** This answers `Docs/product/ANALYST_BRIEF.md`. It feeds the owner's scope decision, then the Claude Design overhaul, then the engineering plan.

**How to read this.**
- **Citations.** Every factual claim links to its source. Internal facts cite repo paths. The research notes live in `Docs/product/research_notes/Mizan product depth analysis/` and are cited by file name (for example `habit_apps.md` §6). "The audit" means `internal_product_audit.md` in that folder. "P06" means `Docs/superpowers/plans/2026-12-15-mizan-06-widgets-platform-release.md`.
- **Evidence and judgment.** Paragraphs that report sources start with **Evidence:**. Paragraphs that interpret them start with **Judgment:**. In the feature tables, the *Reason* column is judgment and the *Evidence* column is what it rests on.
- **Strength tags:**
  - [MA] meta-analysis or systematic review
  - [RCT] randomized trial
  - [Lab] lab or online experiment
  - [Obs] observational or log data
  - [Qual] interviews or surveys
  - [IND] industry dataset, produced by a vendor and not audited
  - [PRAC] first-party post-mortem or expert guidance
  - [VENDOR] a company's claim about itself
  - [REVIEWS] the research team's keyword count of recent App Store reviews: a directional signal, not a survey
  - [ANEC] single store reviews, forum posts or press
- **Effect sizes.** A "d" or "g" of about 0.2 is small, 0.5 is medium and 0.8 is large.
- **Jargon.** *Progressive disclosure* means showing the common options first and putting the rest one step away. An *if-then plan* (also called an implementation intention) is a sentence like "After Fajr, I will read one page". *D30 retention* is the share of installers still active on day 30.

**What user zero told us, and what the evidence says about it.** The owner was interviewed first. The app has never been on the owner's phone, so there is no daily-use data.

| The owner said | What the evidence says |
|---|---|
| "Pardons" means the excuse system: Excused, Sick, Travelling. | **This is the best-evidenced depth Mizan has, and users ask for it.** Keep it. Shrink the screen around it, not the idea (§4, Streaks and grace). |
| The owner would not name the useless depth because, as the builder, emotion (عاطفة) biases their judgment: things that look proper to them "turn out not proper for most of the guys". | The bias is documented. Before use, people over-weight capability; after use, they weight usability ([Thompson et al. 2005](https://msi.org/working-papers/feature-fatigue-when-product-capabilities-become-too-much-of-a-good-thing)) [Lab]. Buyers overestimate how much they will use new features ([Meyer et al. 2008](https://pubsonline.informs.org/doi/fpi/10.1287/mksc.1080.0367)) [Lab]. The owner's own day uses almost every kind and mode (the audit §F6), so user zero is the least typical user. This report therefore relies on outside data, not on the owner's day. |
| The owner wants "a data-driven life and habit tracker" that leads people forward "within small steps or milestones" and reminds them to do good. | **Small steps: supported.** A small floor with an optional stretch raises re-engagement ([Scott & Nowlis 2013](https://doi.org/10.1086/670766)) [Lab + field]. **"Data-driven": only if the app does the data work.** Users of a tracker mostly glance for about 5 seconds, and showed "a true lack of interest in historical data" ([Gouveia et al. 2015](https://doi.org/10.1145/2750858.2804290)) [Obs, n = 256]. Data-entry burden is the top reason people abandon health apps ([Krebs & Duncan 2015](https://mhealth.jmir.org/2015/4/e101)) [Qual, n = 1,604]. One-tap logging already carries the benefit of monitoring, d = 0.40 ([Harkin et al. 2016](https://doi.org/10.1037/bul0000025)) [MA]. |
| "Mizan is simply a nudge" for people "that don't move until you nudge them". | **Less habitual people do respond more to nudges** (r = −.48; [Buyalskaya et al. 2023](https://pmc.ncbi.nlm.nih.gov/articles/PMC10151500)) [Obs + RCT]. But realistic nudge effects are small: 1.4 percentage points across 126 trials at scale ([DellaVigna & Linos 2022](https://doi.org/10.3982/ECTA18709)) [MA]. Reminder-type nudges average about zero once publication bias is removed ([Maier et al. 2022](https://pmc.ncbi.nlm.nih.gov/articles/PMC9351501)) [MA]. Structural nudges hold up best: defaults, less effort, and cues tied to existing routines. So the nudge must live in the structure of the day, not in more notifications. |
| Success means people use it without friction, and it serves a critical purpose and solves a real problem, not a cosmetic one. First real users are Arabic- and English-speaking Muslims. | **The friction is concentrated in the add flow and onboarding** (the audit §B). **The critical purposes with outside stakes are prayer on time and medicine taken.** Those two lead the core (§5). The Arabic and English markets are led by different apps (§2). |

**Corrections to the brief, briefly.**
- The inventory has 20 rows, not 19.
- There are six kinds, not five: four the user creates, plus system prayer cards and season cards.
- The path library has 13 paths: 9 worship (morning and evening adhkar are separate) and 4 life.
- The old PRD had AI but no points. The points, XP and currency came from the separate Event Horizon design.
- Source: the audit, "Baseline facts" and §D.

## 1. Verdict

**Layer the depth.** Keep the engine as built, put a small prayer-anchored core in front, move the rest one fixed step back, and cut a short list of parts that have no evidence behind them and add rules. Five reasons drive this. First, users punish depth they are forced to face, not depth that exists: feature-rich products win the first choice and lose satisfaction after use ([Thompson et al. 2005](https://msi.org/working-papers/feature-fatigue-when-product-capabilities-become-too-much-of-a-good-thing)) [Lab], and in Muslim apps explicit "too many features" complaints are about 2% of low-star reviews while ads and paywalls dominate (pooled count of 1,500 reviews across 14 apps, `muslim_app_market.md` §4; e.g. [Muslim Pro US review feed](https://itunes.apple.com/us/rss/customerreviews/page=1/id=388389451/sortby=mostrecent/json)) [REVIEWS]; broad but ad-light apps such as Athkar, Ayah and Ameen have among the lowest shares of 1–2★ reviews, 5–6% ([Ameen SA feed](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=6742055838/sortby=mostrecent/json)) [REVIEWS]. Second, Mizan's friction sits in its front door (a six-page add flow on every item, onboarding pages that open the full editors, about 40 settings; the audit §A20, §B), and that is interface work, cheap to change; the two expensive parts, the item model and the prayer engine, do not need to change. Third, the mechanisms with the strongest evidence are already built and cheap: if-then anchors to prayers, small floors, one-tap logging, three capped digests, and grace applied by default. Fourth, no one goes looking for a "Muslim day planner": every prayer-plus-planner app launched in 2025–26 has 0–16 ratings ([Barakah Planner lookup](https://itunes.apple.com/lookup?id=6756063623&country=us)) [Store data], while prayer is the door users walk through, so prayer and the moment after it lead and planning waits one step behind. Fifth, every documented backlash in the research is about losing something users already depend on ([Medisafe forum thread](https://forums.moneysavingexpert.com/discussion/6645234/medisafe-app-no-longer-free-from-january-1st-2026)) [ANEC], so the few doubtful parts should be cut now, before launch, not hidden. Of the 20 inventory rows, 7 are **keep** and 13 are **simplify**, all of it in the interface and none in the engine; the **cuts** are parts inside rows (linked repeats, "make this a habit", axiom-hours and task-history stats, and two onboarding pages). The "pardons" stay, and layering lets the owner keep every piece of their own deep day one step back without making a new user meet it.

## 2. Market scan

**Evidence:** The research team covered four groups of apps:
- **Muslim apps:** 14 apps, using store data plus 1,500 pooled 1–2★ App Store reviews from the US, Saudi and UK storefronts, pulled 2026-12-18.
- **Habit apps:** 11.
- **Planners:** 9.
- **Medication and water apps:** 6.

Review percentages are the team's own keyword coding and are directional. Apple rating counts are per storefront, not downloads. Reddit and Arabic X could not be fetched, so forum sentiment is missing.

### Muslim apps tolerate breadth but punish ads, paywalls and gates

| App | What it ships | How it handles depth | Praise and complaints | Scale |
|---|---|---|---|---|
| **Muslim Pro** | Prayer, Quran, Qibla, Hijri, tracker with streaks, halal finder, community, AI bot, video, and "Stars & Crescents" currency that can be bought ([FAQ](https://support.muslimpro.com/hc/en-us/articles/38833177486617-Quest-Frequently-Asked-Questions-FAQ)) | Everything in one super-app, with ads on top | Ads appear in 61–71% of 1–2★ reviews [REVIEWS]. "now i need to watch 3 adds just to know the next prayer time" ([SA feed](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=388389451/sortby=mostrecent/json)) [ANEC] | 100M+ Play installs ([Play](https://play.google.com/store/apps/details?id=com.bitsmedia.android.muslimpro)). Sold location data via a broker in 2020 ([Vice](https://www.vice.com/en/article/muslim-pro-location-data-military-xmode)) |
| **Athan** (IslamicFinder) | Prayer, daily goals and streaks, infinite-scroll video stories, Quran, Menstrual Mode ([App Store](https://apps.apple.com/us/app/-/id505858403)) | Super-app plus ads | Ads in 58–73% of 1–2★ [REVIEWS]. Women praise the period section [ANEC] | 10M+ Play ([Play](https://play.google.com/store/apps/details?id=com.athan)) |
| **AlMosaly** | Prayer for 250K cities, Qibla, Quran, khatm goals, adhkar, in-flight times, zakat ([App Store SA](https://apps.apple.com/sa/app/-/id438091943)) | Super-app, ads, subscription | Ads in 75% of 1–2★. "it has everything you ever need… The only flaw… a lot of advertisements" [ANEC] | 579,694 Saudi ratings ([lookup](https://itunes.apple.com/lookup?id=438091943&country=sa)) |
| **Athkar** (since 2010) | Athkar, Quran, prayer, Qibla, Friday and White Days reminders | Broad, ad-light, SAR 32.99 a year | Ads in 0–3% of low-star reviews; 6% of all reviews are 1–2★ [REVIEWS] | #1 in Saudi Reference, free and grossing ([chart](https://itunes.apple.com/sa/rss/topfreeapplications/limit=15/genre=6006/json)) |
| **Ameen** (2025) | Quran, adhan, "My Day" tracking of prayer, Quran and tasbeeh, azkar, widgets ([App Store SA](https://apps.apple.com/sa/app/-/id6742055838)) | Broad, free, no ads | "best Islamic app, it's enough that it has no ads" ([SA feed](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=6742055838/sortby=mostrecent/json)) [ANEC] | 16,172 Saudi ratings in under two years ([lookup](https://itunes.apple.com/lookup?id=6742055838&country=sa)) |
| **Pillars** | Prayer, Qibla, tracker, period pause, widgets. 2026 added a 20–40-step questionnaire, a hard paywall, a paywalled widget and a "PrayFirst" phone lock ([App Store](https://apps.apple.com/us/app/-/id1559086853)) | Was focused, then bolted on monetization | Mean of recent US ratings fell from 4.3–4.5 (2025) to 2.9 (2026 H2, n = 31) [REVIEWS]. "They should have just kept their focus on prayer times and qibla". "The lock screen widget is game changer" ([US feed](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1559086853/sortby=mostrecent/json)) [ANEC] | 5,789 US ratings but only 169 in Saudi Arabia ([lookup](https://itunes.apple.com/lookup?id=1559086853&country=sa)) |
| **Quran.com** | Quran | Focused, non-profit, ad-free ([Quran Foundation](https://quran.foundation/)) | "No adds, no distractions, completely free"; 5% of reviews are 1–2★ [REVIEWS] | 50M+ Play ([Play](https://play.google.com/store/apps/details?id=com.quran.labs.androidquran)) |
| **Tarteel** | AI recitation and memorization | Focused; key features paid ([App Store](https://apps.apple.com/us/app/-/id1391009396)) | Paywall in 31–39% of low-star reviews in Saudi and UK [REVIEWS] | #1 top-grossing Book app in Saudi ([chart](https://itunes.apple.com/sa/rss/topgrossingapplications/limit=15/genre=6018/json)) |
| **FivePrayer** (Feb 2026) | Log, streak, app blocker, social circles, creator payouts ([App Store](https://apps.apple.com/us/app/fiveprayer-pray-on-time/id6755536905)) | Focused tracker, plus enforcement and a subscription | "it also made me pray on time". A woman during her period: "I have to swear I prayed". Asks for travel combining and qada ([SA feed](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=6755536905/sortby=mostrecent/json)) [ANEC] | 42,794 Saudi ratings in ten months ([lookup](https://itunes.apple.com/lookup?id=6755536905&country=sa)) |
| **Just Pray** (2025) | Blocker, "on time or late" marking, "garden of deeds", AI coach, circles ([App Store](https://apps.apple.com/us/app/just-pray-track-muslim-prayer/id6747154163)) | Enforcement, gamification, subscription | Paywall in 38–70% of low-star reviews [REVIEWS] | 6,118 US ratings |
| **Mawaqit**, **Greentech** | Mosque prayer times; Quran | Focused, non-profit, no ads. Mawaqit's label says "Data Not Collected" ([App Store](https://apps.apple.com/FR/app/id1460522683)) | 4.7–4.9★ | 5M+ and 10M+ Play ([Greentech](https://play.google.com/store/apps/details?id=com.greentech.quran)) |
| **Muslim day planners** (Barakah Planner, Deen Focused, MyWaqt, Naseej, Jadwal) | Tasks organized around prayers | Bundles | none to speak of | 0–16 ratings each ([Deen Focused](https://apps.apple.com/us/app/deen-focused/id6748287975)); Jadwal has 10+ installs ([Play](https://play.google.com/store/apps/details?id=com.ioq.jadwal)) |

**Evidence: what the complaints add up to.** Across 1,500 pooled low-star reviews, the themes were:
- ads, 30%;
- subscription or paywall, 19%;
- bugs and performance, 7%;
- notification or adhan failure, 6%;
- accuracy, 4%;
- explicit bloat, 2%;
- privacy, 1% (pooled count, `muslim_app_market.md` §4, which lists each app's review feed; e.g. [AlMosaly SA feed](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=438091943/sortby=mostrecent/json)) [REVIEWS].

Once ads are absent, reliability is what gets punished. Salatuk, a paid app, has 52% of its recent Saudi reviews at 1–2★, mostly "paid but adhan/notifications don't work" ([Salatuk SA feed](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=686077611/sortby=mostrecent/json)) [REVIEWS]. On iOS, a notification plays only a short alert; the full adhan needs the app open ([AlMosaly listing](https://apps.apple.com/sa/app/-/id438091943)) [PRAC].

**Evidence: how apps handle the excuse states.**
- **Menstruation:** a pause or "excused" mode is now standard in serious trackers, mostly framed as "don't break my streak". Examples are Athan Pink ([IslamicFinder](https://www.islamicfinder.org/news/unlocking-new-athan-app-feature-for-muslimahs/amp/?language=en)), Pillars, Muslim Habits Tracker ([App Store](https://apps.apple.com/app/id6741549316)) and Niya ([App Store](https://apps.apple.com/app/id1668179563)).
- **Travel:** only one app shortens prayers, Al-Adhan ([App Store](https://apps.apple.com/app/id6475015493)). None handles combining in tracking.
- **Illness:** no app has an illness state. Users ask for it, in Arabic too: "I wish you'd add another reason for qada: illness" ([FivePrayer US feed](https://itunes.apple.com/us/rss/customerreviews/page=1/id=6755536905/sortby=mostrecent/json)) [ANEC].
- **Framing decides reception.** Saudi women objected to "a break from prayer" wording, and to blockers that made them swear they had prayed while excused ([FivePrayer SA feed](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=6755536905/sortby=mostrecent/json)) [ANEC].

**Evidence: streaks and gamification.**
- Streaks come up in 2% of reviews or fewer, for every app [REVIEWS]. The anger is about losing a streak by accident, through a bug or because of a period: "there should be a undo" ([FivePrayer US feed](https://itunes.apple.com/us/rss/customerreviews/page=1/id=6755536905/sortby=mostrecent/json)) [ANEC].
- Heavier gamification is spreading. Examples are Muslim Pro's purchasable currency, Just Pray's garden of deeds, and family leaderboards in HalalYouNeed ([site](https://halalyouneed.com/)).
- The team found no fatwa from Ibn Baz, Ibn Uthaymeen or the Permanent Committee on worship-tracking apps.

### Habit apps that last have one small core and one grace tool

| App | Core and how depth is handled | Grace | What happened |
|---|---|---|---|
| **Streaks** (2015) | Capped at six goals at launch "to constrain users to an achievable number of goals and… reduce complexity"; now up to 24 ([MacStories](https://www.macstories.net/reviews/streaks-3-review/)) | Weekly and monthly goals | Apple Design Award 2016. 4.8★ from 27K ratings ([App Store](https://apps.apple.com/us/app/streaks/id963034692)) |
| **Loop** (2016, open source) | Minimal, unlimited, no account ([README](https://raw.githubusercontent.com/iSoron/uhabits/dev/README.md)) | A forgiving score, and a skip that can be turned off ([FAQ](https://github.com/iSoron/uhabits/discussions/689)) | Maintained 2016–2025 |
| **Way of Life** (2010) | Yes / No / Skip | Skip keeps the streak | 4.8★; "I've possibly tried every habit app, and keep coming back to this one" ([App Store](https://apps.apple.com/us/app/-/id393159800)) [ANEC] |
| **HabitKit** (solo developer, Flutter) | A simple grid; 2025 changes were refinements, not new areas | none noted | About $600K lifetime revenue, self-reported ([Röhl](https://sebastianroehl.substack.com/p/2025-the-year-that-changed-everything)) [VENDOR] |
| **Habitify** | Keeps adding: AI companion, an API for chatbots, an app blocker, challenge leaderboards ([App Store](https://apps.apple.com/us/app/habitify-routine-habit-tracker/id1111447047)) | Skip, pause, "mindful pause" | 4.6★ from 7.2K. "The habits are tied to specific days. That's not great for the neurodivergent brain" [ANEC] |
| **Finch** | Companion pet, journaling, mood ([App Store](https://apps.apple.com/us/app/finch-self-care-pet/id1528595748)) | Pause Mode ([help](https://help.finchcare.com/hc/en-us/articles/37936144770701-Pause-Mode)); streak repair with in-app stones | 4.9★ from about 787K. Friends quit because "there's no challenge". A critic felt she was "performing wellness" ([Slate](https://slate.com/technology/2026/09/finch-app-self-care-wellness-review.html)) [ANEC] |
| **Fabulous** | Content: journeys, coaching, challenges, AI ([App Store](https://apps.apple.com/us/app/fabulous-daily-habit-tracker/id1203637303)) | none noted | Its long onboarding is "filtering out everybody who's not very motivated" ([Hreha](https://www.thebehavioralscientist.com/articles/fabulous-app-product-critique-onboarding)) [PRAC] |
| **Atoms** (2024) | Lessons plus identity-based habits ([App Store](https://apps.apple.com/us/app/-/id6474421906)) | none noted | Price complaints; a day cannot be logged once it has passed [ANEC] |
| **Habitica** | RPG and social | "Pause Damage" when ill or away | Cut the Tavern and guilds in 2023: used by "a disproportionately small percentage" ([wiki](https://habitica.fandom.com/wiki/Tavern_and_Guild_Shutdown_FAQ)) [PRAC] |
| **Strides** | none noted | Declined skip on purpose in 2017 | Users kept asking until 2021 ([UserVoice](https://strides.uservoice.com/forums/249947-vote-on-features/suggestions/31798639-skip-pause-habit-without-failing)) [ANEC] |
| **Duolingo** | Simplified its streak rule from XP to one lesson a day ([Lenny's](https://www.lennysnewsletter.com/p/behind-the-product-duolingo-streaks)) | Freeze; weekend amulet; a one-off revival | Freeze: +0.38% daily active learners ([blog](https://blog.duolingo.com/how-duolingo-streak-builds-habit/)). Amulet: +4% back a week later ([blog](https://blog.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals)). Revival brought back about 8M learners with no active streak ([SEC filing](https://www.sec.gov/Archives/edgar/data/0001562088/000162828026053299/q2fy26duolingo6-30x26share.htm)) [VENDOR] |

**Evidence:** Almost no habit-app complaint asks for *more* rule depth. The requests are for flexibility: skip, weekly targets that are not tied to fixed days, and logging past days. No app in this set shows users more than two grace tools.

### Planners and medication apps win with one strong idea

| App | How depth is handled | Reception |
|---|---|---|
| **Things 3** | Restraint: "making the concepts that we've had in the app even simpler"; no priority field ([App Store story](https://apps.apple.com/ee/story/id1390028519)) | Apple Design Award. Independent since 2007. Early completion of repeating to-dos arrived only in 2026 ([MPU #863](https://talk.macpowerusers.com/t/863-20-years-of-things-with-werner-jainek/46638)) |
| **Todoist** | "Very powerful but… easy to use" ([SaaS Club](https://saasclub.io/podcast/amir-salihefendic-doist-part2/)). Depth sits behind typed phrases such as "every other fri" ([help](https://www.todoist.com/help/articles/introduction-to-recurring-dates)) | A 2023 declutter removed the Home button but kept Home behind a setting ([changelog](https://www.todoist.com/help/articles/whats-new-january-december-2023-PxOOr1WEV)) |
| **OmniFocus 4** | Made "easier than ever for new users to get started" and removed nothing ([Omni](https://www.omnigroup.com/letters/39)) | Still "quite a learning curve" ([TidBITS](https://talk.tidbits.com/t/omnifocus-4-05/27019)) [ANEC] |
| **TickTick** | Feature-rich | Mild clutter complaints ([Capterra](https://www.capterra.com.au/software/170641/ticktick)) [ANEC] |
| **Structured** | One-day timeline; added week and month views and AI over time | "Nearly 9 million users in the past year" ([blog](https://structured.app/blog/structuredfive)) [VENDOR] |
| **Tiimo** | Visual timeline; "abandoned a fair number of features" ([Tiimo](https://www.tiimoapp.com/resource-hub/tiimo-winner-2025-app-store-awards)) | iPhone App of the Year 2025 ([Apple](https://developer.apple.com/app-store/app-store-awards-2025)). It also ships streaks and trophies, which Mizan's red lines forbid |
| **Sunsama, Any.do** | A daily planning ritual | Any.do's morning review is "my favorite feature by far" ([Capterra](https://www.capterra.com/p/173614/Any-do/reviews/Capterra___2933404/)) [ANEC] |
| **Apple Medications, Samsung Health** | A follow-up 30 minutes after an unlogged dose, and optional critical alerts ([MacRumors](https://www.macrumors.com/2023/06/06/ios-17-follow-up-medication-reminders/)). Samsung shows a full-screen alert for critical medicines and a simple pop-up for supplements ([Samsung](https://news.samsung.com/us/samsung-announces-new-medications-tracking-feature-for-samsung-health/)) | Free, built into the phone |
| **Medisafe** | Medicine names hidden on notifications ([help](https://help-center.medisafe.com/en/articles/8103246-can-i-see-the-name-of-my-medications-with-my-notifications)). A "Medfriend" is alerted one hour after a missed dose ([help](https://help-center.medisafe.com/en/articles/8395236-all-about-medfriends)) | Cutting its free tier in January 2026 drew backlash ([forum](https://forums.moneysavingexpert.com/discussion/6645234/medisafe-app-no-longer-free-from-january-1st-2026)) [ANEC] |
| **Water apps** (Waterllama, WaterMinder, Plant Nanny) | Reminders plus logging | Satisfied users turn reminders off and just log ([MacRumors forum](https://forums.macrumors.com/threads/what-if-any-water-reminder-app-do-you-use.2456156/page-2)). Plant Nanny draws "repetitive notifications" complaints ([Product Hunt](https://www.producthunt.com/products/plant-nanny/reviews)) [ANEC] |

**Judgment:** Mizan's critical-medicine design (Taken / Skipped / Not sure, one follow-up, name hidden) already matches what Apple, Samsung and Medisafe converged on. It is not useless depth. The award winners each have one obvious mental model: a calm list, or a single-day timeline. None of them leads with priority settings, complex repeats or stats.

### What the market charges (context only)

**Evidence:** These are prices only. No business model is proposed here.
- **Ads plus a "remove ads" subscription:** Muslim Pro ($34.99/yr), Athan ($17.99/yr) and AlMosaly (SAR 88/yr).
- **Cheap, ad-light subscription:** Athkar (SAR 32.99/yr).
- **Subscription first:**
  - FivePrayer ($9.99–49.99/yr, plus weekly plans);
  - Just Pray ($39.99/yr);
  - Pillars ($49.99–59.99/yr);
  - Tarteel ($99/yr).
- **Donation or waqf:** Quran.com, Mawaqit and Greentech.
- **Planners:** Things is a one-time purchase. Todoist Pro is $60/yr. Sunsama is $17–22 a month ([pricing](https://sunsama.com/pricing)).
- **Medicine tracking:** free in iOS and Samsung Health.
- **Sentiment:** users attack paying for worship: "Pay to pray" (FivePrayer), "Shame on you guys, using religion to make money" ([Pillars US feed](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1559086853/sortby=mostrecent/json)) [ANEC]. The best price sentiment goes to free or very cheap, quiet apps.

### Where the gap is for Mizan

**Evidence: the open space is a calm, prayer-anchored daily companion in Arabic and English, with no ads, no account and all data on the phone.**
- Ad-funded super-apps draw most low-star reviews on ads; subscription-first trackers draw them on paywalls [REVIEWS].
- Most top apps still declare tracking identifiers, and Pillars, the privacy brand, now collects analytics ([Pillars App Store](https://apps.apple.com/us/app/-/id1559086853)).
- Users ask for things Mizan already has:
  - travel combining;
  - illness as a reason;
  - an undo for mis-taps;
  - excused handling with no swearing and no "break from prayer" wording.
- No "Muslim day planner" has broken out.
- No Muslim app bundles medication or water.
- Ramadan multiplies weekly downloads of Muslim apps in the Middle East roughly 3 to 7 times ([Sensor Tower](https://sensortower.com/blog/2024-q1-unified-top-5-lifestyle-units-mid_east-600b3087241bc16eb8090944)) [IND].

**Judgment: the gap is not "a Muslim planner". It is "the prayer app that also moves you forward, quietly".**
- **Prayer first.** Users arrive looking for prayer times. Mizan must win that first, with accurate times, a reliable adhan and a widget. Only then should it show the after-prayer habit, and only after that the planner.
- **Two markets.** Saudi Arabia is led by long-lived Arabic-first apps (Athkar, AlMosaly, Ayah, Golden Quran). The English market is led by Muslim Pro, Athan, Pillars and Quran.com. So Arabic must feel native, not translated.
- **The unproven part.** Can a no-points, no-blocker nudge win people who "don't move until nudged"? The 2025–26 breakouts grew on blockers, streaks and social circles. The evidence shows Mizan's approach is unserved. It does not show that demand for it is high.

## 3. What the evidence says about depth

### Features sell before use and cost after use

**Evidence: feature richness wins the first choice and loses satisfaction after use.**
- In the core study, consumers "give more weight to capability and less weight to usability before use than after use" ([Thompson, Hamilton & Rust 2005](https://msi.org/working-papers/feature-fatigue-when-product-capabilities-become-too-much-of-a-good-thing)) [Lab; read at abstract level]. In store, 66% picked the model with the most features. After using virtual players, 56% preferred a simpler one ([UMD press release](https://www.rhsmith.umd.edu/news/feature-fatigue-research-proves-simpler-products-are-better-manufacturers-advised-lose-extra)) [PRAC].
- A 21-feature video player won the first choice over a 7-feature one, then lost on satisfaction and repurchase. Hotel guests "consistently overestimated" how much they would use features ([Hamilton, Rust & Dev 2016](https://sloanreview.mit.edu/article/which-features-increase-customer-retention)) [PRAC summary of field data].
- No direct replication exists, and none of this was tested on mobile habit apps.

**Judgment:** The cost is the usability burden felt at use, not capability as such. That supports managing depth at least as much as cutting it.

### "80% of features unused" is a B2B number, and each user uses a different slice

**Evidence: the famous usage figures do not apply to Mizan.**
- The "80% of features rarely or never used" figure is Pendo's: customer-tagged elements in B2B web software over three months ([Pendo 2019](https://go.pendo.io/rs/185-LQW-370/images/2019%20Feature%20Adoption%20Report%20Digital.pdf)) [IND, with a commercial conflict of interest].
- The "64%" figure came from four internal corporate systems, and its own popularizer asks people to "please stop" citing it ([Cohn](https://mountaingoatsoftware.com/blog/are-64-of-features-really-rarely-or-never-used)).

**Evidence: individual users use a wide range of features, each a different subset.**
- Microsoft found "people use an amazingly wide range of functionality", so any default "short" menu was "exactly the wrong thing for someone else" ([Harris](https://learn.microsoft.com/en-us/archive/blogs/jensenh/combating-the-perception-of-bloat-why-the-ui-part-3)) [PRAC].
- Evernote's CEO said each user used "a different 5 percent" ([VentureBeat](https://venturebeat.com/business/evernotes-5-problem-offers-a-cautionary-lesson-to-tech-companies)) [ANEC].
- In a survey of 53 Word users, only 24.5% wanted "only the functions I use". 45.3% preferred unused functions "tucked away" ([McGrenere 2002](https://www.cs.ubc.ca/~ksbooth/PUB/docs/JMcGrenere2002.pdf)) [Qual].

**Judgment:** Low use in aggregate does not tell you what to cut. Users prefer "tucked away" to "removed" by about two to one, though the sample is small and old.

### Hiding works when it is fixed and two levels deep; "advanced mode" switches failed

**Evidence: progressive disclosure works with two fixed levels.**
- Progressive disclosure improves learnability, efficiency and error rate when frequent features are up front. It needs an obvious path to the second level. Designs "beyond 2 disclosure levels typically have low usability" ([NN/g](https://www.nngroup.com/articles/progressive-disclosure/)) [PRAC].
- Blocking advanced functions for beginners produced 21–26% faster task times in small studies ([NN/g on Carroll & Carrithers](https://www.nngroup.com/articles/training-wheels-user-interface/)) [Lab, small n].
- A fixed menu was faster than one that adapted itself, and most users preferred controlling the layout themselves ([Findlater & McGrenere 2004](https://www.cs.ubc.ca/labs/edapt/papers/findlater2004.pdf)) [Lab, n = 27].

**Evidence: Microsoft's attempts to hide depth automatically failed.**
- Office's self-hiding "personalized menus" "actually add complexity", and were off by default from Office 2007 ([Harris](https://learn.microsoft.com/en-us/archive/blogs/jensenh/the-end-of-personalized-menus)) [PRAC].
- An "Expert Mode" checkbox in Options was killed after one beta: "if you need even one Expert Mode setting even once, your user experience is destroyed." It was replaced by a simple first page plus one browsable "Advanced" page where "everything has a clear, browsable home" ([Harris](https://learn.microsoft.com/en-us/archive/blogs/jensenh/the-expert-mode-misadventure)) [PRAC].

**Judgment:** For Mizan, "hide as advanced" must mean one fixed "More" place, one step down, on each screen. It must never mean a global simple/advanced switch, or options that hide themselves based on usage.

### Defaults are the product most people get

**Evidence: defaults are among the strongest levers in behavioral science, and most users never change them.**
- Across 58 studies (N = 73,675), defaults shifted choices with d = 0.68 ([Jachimowicz et al. 2019](https://ideas.repec.org/a/cup/bpubpo/v3y2019i02p159-186_00.html)) [MA]. They work partly as *endorsement*: people read the preselected option as the designer's recommendation.
- Fewer than 5% of several hundred Word users had changed any of 150+ settings ([Spool](https://archive.uie.com/brainsparks/2011/09/14/do-users-change-their-settings/)) [ANEC, self-selected].
- Choice overload is not a general law. One meta-analysis found a mean effect near zero ([Scheibehenne et al. 2010](https://doi.org/10.1086/651235)) [MA]. Another found it reliable when choices are complex, the task is hard, preferences are uncertain and the person wants to save effort ([Chernev et al. 2015](https://www.kellogg.northwestern.edu/faculty/research/detail/2015/when-product-assortment-leads-to-choice-overload-a-conceptual)) [MA].

**Judgment:** A new user facing onboarding meets all four of those conditions. A settled user browsing settings meets few. So every onboarding and add-flow choice needs a preselected answer. In a Muslim-first app, a preselected worship setting will be read as a religious recommendation, which is one more reason to keep worship defaults at or below Sunnah limits (red line 8).

### The first screen and the first day decide, and retention is low for everyone

**Evidence: most users decide on the first day.**
- 82% of subscription trials start on install day ([RevenueCat 2025](https://www.revenuecat.com/state-of-subscription-apps-2025)) [IND, 75,000+ apps].
- 10.2% of onboarding sessions end on the first screen, and after screen 3 each extra screen loses 1.5% or less. Productivity and utility flows have a median of 4 screens, and utilities complete 89.8% ([Adapty](https://adapty.io/state-of-onboarding/report/)) [IND].
- The average app has 25 onboarding screens ([Mobbin](https://mobbin.com/blog/the-long-onboarding-a-study-of-1-460-flows)) [IND].

**Evidence: retention is low whatever you do.**
- Median 30-day retention for 93 mental-health apps was 3.3%; for tracker apps it was 6.1% ([Baumel et al. 2019](https://www.jmir.org/2019/9/e14567)) [Obs].
- Even in studies, 43% of participants drop out ([Meyerowitz-Katz et al. 2020](https://www.jmir.org/2020/9/e20283)) [MA].
- People who abandon health apps cite "high data entry burden, loss of interest, and hidden costs" ([Krebs & Duncan 2015](https://mhealth.jmir.org/2015/4/e101)) [Qual].

**Judgment:** Mizan's depth must not delay the first useful moment, which is today's prayers plus one thing on Now. A realistic 30-day retention target is high single digits. The friction that matters most is the cost of entering each item.

### No case shows that cutting alone revived a product

**Evidence: the case studies point the same way.**
- **Evernote** cut side apps and still stagnated; its problem was having no core experience ([TechCrunch](https://techcrunch.com/2015/08/26/the-feast-is-over)) [ANEC].
- **Snapchat** restructured a habitual product in 2018. Daily users fell from 191M to 188M, which the CEO blamed on "disruption caused by our redesign" ([MacRumors](https://www.macrumors.com/2018/08/07/snapchat-redesign-millions-of-lost-users/)) [ANEC, company numbers].
- **Foursquare** reversed its 2014 app split in 2024 ([TechCrunch](https://techcrunch.com/2024/10/22/farewell-to-foursquares-app)).
- **Clear** sold 350,000 copies in nine days as a near-featureless list ([Engadget](https://www.engadget.com/2012-02-23-clear-350-000-sales-in-9-days-ipad-and-mac-versions-coming-soo.html)). Two years later it added reminders after users asked ([TNW](https://thenextweb.com/news/simple-list-app-clear-finally-supports-reminders)) [ANEC].
- **Office** answered its bloat problem by restructuring depth into a predictable layout, not by cutting it ([Harris](https://learn.microsoft.com/en-us/archive/blogs/jensenh/combating-the-perception-of-bloat-why-the-ui-part-3)) [PRAC].

**Judgment:**
- **Define and polish the core loop; don't cut to a number.** That is Evernote's lesson.
- **Restructure now, before users have habits.** That is Snapchat's lesson.
- **Don't split Mizan into separate apps.** That is Foursquare's lesson.

### Mizan's cheap, structural mechanisms have the best evidence

| Mizan mechanism | Best evidence | Strength | What it means |
|---|---|---|---|
| If-then anchors to prayers | d = 0.65 across 94 tests ([NCI summary of Gollwitzer & Sheeran 2006](https://cancercontrol.cancer.gov/brp/research/constructs/implementation-intentions)). d = 0.27–0.66 across 642 tests ([Sheeran et al. 2024](https://doi.org/10.1080/10463283.2024.2334563)). Routine cues and clock cues worked equally ([Keller et al. 2021](https://pubmed.ncbi.nlm.nih.gov/33405284/)) | MA; RCT n = 192 | Strongest evidence in Mizan. Make it the habit default |
| One-tap logging plus a short review | Monitoring d = 0.40 ([Harkin 2016](https://doi.org/10.1037/bul0000025)). Monitoring plus goal review 0.42 vs 0.26 ([Michie 2009](https://pubmed.ncbi.nlm.nih.gov/19916637/)) | MA | Keep. Dashboards are not needed for the benefit |
| Floors plus an optional stretch | Range goals raise re-engagement ([Scott & Nowlis 2013](https://doi.org/10.1086/670766)) | Lab + field | Keep |
| At most 3 digests a day | Batching 3 times a day improved attention and mood; no notifications at all raised anxiety ([Fitz et al. 2019](https://doi.org/10.1016/j.chb.2019.07.016)) | RCT, n = 237 | Keep the cap |
| Reminders for habits | The effect was 66% on day 1 but averaged 14%, not significant ([Klasnja et al. 2019](https://pmc.ncbi.nlm.nih.gov/articles/PMC6401341)). Reminders "hindered habit development" while event cues built automaticity ([Stawarz et al. 2015](https://discovery.ucl.ac.uk/id/eprint/1468224/)) | RCT, n = 44; small field study | Anchor first, push as backup, fade when the habit is steady |
| Medicine reminders | Roughly double the odds of *self-reported* adherence ([Armitage et al. 2020](https://pmc.ncbi.nlm.nih.gov/articles/PMC7045248)); OR 1.67 in better trials ([Thakkar et al. 2016](https://doi.org/10.1001/jamainternmed.2015.7667)). Reminder devices did not help in 53,480 patients ([REMIND](https://pubmed.ncbi.nlm.nih.gov/28241271/)) | MA; RCT | Keep as a reliable utility. Never claim it improves adherence |
| Excused / Sick / Travelling | A broken streak demotivates less when the break is blamed on an outside cause ([Silverman & Barasch 2023](https://doi.org/10.1093/jcr/ucac029)) | Lab, 7 studies, n > 4,000 | Keep |
| Make-up windows | The same study: a repairable streak hurts less | Lab | Keep (automatic) |
| Reserves | About 40% more days on goal, at 2 skips **per week**, applied by hand, over 4 weeks; the benefit appeared only when a skip was actually used ([Sharif & Shu](https://anderson-review.ucla.edu/wp-content/uploads/2021/03/Sharif-Shu_EmergencyReserveFailure_OBHDP2019.pdf)) | RCT, n = 273 | Mizan gives 2 per Hijri month, applied automatically: about a quarter of the tested dose. Make them silent |
| Welcome back | Time since the last visit was the strongest negative predictor of return ([Buyalskaya 2023](https://pmc.ncbi.nlm.nih.gov/articles/PMC10151500)). Rewarding the return topped 54 interventions, but the reward was money ([Milkman et al. 2021](https://doi.org/10.1038/s41586-021-04128-4)) | Obs; RCT, n = 61,293 | Keep. A non-money welcome is an untested transfer |
| Points and XP (excluded) | Contingent rewards undermine intrinsic motivation, d = −0.28 to −0.40 ([Deci et al. 1999](https://doi.org/10.1037/0033-2909.125.6.627)). Gamification fades to g = 0.15 after it ends ([Mazéas et al. 2022](https://doi.org/10.2196/26779)) | MA | The red lines cost little |
| Stats and heatmaps | "A true lack of interest in historical data" ([Gouveia 2015](https://doi.org/10.1145/2750858.2804290)). Reflection can bring guilt ([Epstein et al. 2016](https://pmc.ncbi.nlm.nih.gov/articles/PMC5428074)) | Obs; Qual | Second layer |

### Corrections to Mizan's original evidence base

**Evidence:** `reports/Habit app retention psychology.md` overstated several findings. `behavioral_science.md` checked them against the sources; the verified versions follow.
- **Reserves:** the tested dose was 2 skips **per week**, applied by hand ([Sharif & Shu](https://anderson-review.ucla.edu/wp-content/uploads/2021/03/Sharif-Shu_EmergencyReserveFailure_OBHDP2019.pdf)). Mizan's 2 per month, applied automatically, is far smaller and untested.
- **HeartSteps:** the "66%" step gain was the day-1 effect. The study average was 14% and not significant, with n = 44 ([Klasnja et al. 2019](https://pmc.ncbi.nlm.nih.gov/articles/PMC6401341)).
- **Milkman's "27%":** this came from a **money** bonus for returning. Only 8% of the 54 interventions lasted after the programme ended ([Milkman et al. 2021](https://doi.org/10.1038/s41586-021-04128-4)).
- **Gouveia's "62% stopped in the first week":** this could not be found in the paper ([Gouveia et al. 2015](https://doi.org/10.1145/2750858.2804290)). Treat it as unverified.
- **Singh 2024's "4 to 335 days":** this is a narrative range from 4 studies, not a pooled estimate ([Singh et al. 2024](https://pmc.ncbi.nlm.nih.gov/articles/PMC11641623/)).

### How strong is the case?

**Judgment: the evidence settles the direction, not the dose.**
- **What is missing.** No study varies the number of features in a habit or planner app and measures retention. The feature-fatigue work uses gadgets, games and hotels. The disclosure studies are small and old. There is no retention data for any Muslim prayer or habit app.
- **What is strong.** The direction is consistent across independent sources: keep the core fast, put depth one fixed step back, pre-fill choices, and make the anchored, one-tap mechanisms the default.
- **Why "layer".** Layering is reversible. A hidden option can be promoted later at almost no cost (brief §5). That is the right bet when the evidence gives direction but not dose.

## 4. Feature verdicts

**The cost rule (brief §5).**
- **Two kinds of "simplify".** *Simplify what the user sees* means changing screens, copy and defaults; it is cheap, measured in days. *Simplify the engine model* means fewer kinds, or simpler timing and repeat in the engine; it is the most expensive change on the table.
- **Every verdict below is of the first kind.** This report does **not** recommend fewer kinds or a simpler timing model in the engine. If the owner wants that anyway, it becomes the biggest cost in the engineering plan, and the evidence here does not call for it.
- **What "hide as advanced" means.** One fixed "More" place, one step down on the same screen. Never a global switch.

| Feature | Verdict | Reason (judgment) | Evidence |
|---|---|---|---|
| **Item model** | **simplify** (UI only) | Keep all six kinds in the engine. Stop making "what kind is it?" the first question on "+". Start from a name or a preset, infer the kind, and ask one plain question only for custom names. | Data-entry burden is the top abandonment reason ([Krebs & Duncan](https://mhealth.jmir.org/2015/4/e101)) [Qual]. The kind choice gates every add (audit §A1, §C) [INTERNAL]. The cost rule (brief §5). |
| **Timing** | **simplify** (UI only) | Three first-layer choices: no set time, at a clock time, after a prayer. Windows, offsets, durations, several times a day, and anchors to work or to other items move to "More". Anchors stay the habit default. | If-then plans, d = 0.65 ([NCI](https://cancercontrol.cancer.gov/brp/research/constructs/implementation-intentions)) [MA]. Flexible beats rigid timing ([Beshears et al. 2021](https://pmc.ncbi.nlm.nih.gov/articles/PMC8734590)) [RCT, n = 2,508]. Today, five choices come before the wheels (audit §A2). |
| **Repeat** | **simplify** | First layer: once, every day, chosen days, times a week. Rarer modes go to "More". Cut the linked repeat. See the per-part table. | Todoist forbids combined repeat patterns ([help](https://www.todoist.com/help/articles/introduction-to-recurring-dates)) [PRAC]. Things lived 9 years without early completion of repeats ([MPU](https://talk.macpowerusers.com/t/863-20-years-of-things-with-werner-jainek/46638)) [ANEC]. There is no public data on how much advanced repeats are used. |
| **Priority ladder** | **keep** | Invisible, no settings, and it enforces red lines 1 and 9. The user never pays for this complexity. | Audit §A4. A finite, ordered queue is a structural nudge, the type that holds up best ([Maier 2022](https://pmc.ncbi.nlm.nih.gov/articles/PMC9351501)) [MA]. |
| **Now screen** | **keep** | The hero lives here (§6). Two fixes: (1) the state switch moves to Now's overflow, because the spec says one tap from Now but the build puts it three taps deep; (2) Today's list must close without scrolling on a 375×812 screen. | Use is dominated by 5-second glances ([Gouveia](https://doi.org/10.1145/2750858.2804290)) [Obs]. Spec §6.2, §6.9.1. Audit §B6, §E. |
| **Day view** | **keep** | A second layer, one tap from every card. It is where made-up prayers and moves live. | Timeline planners win top awards: Tiimo ([Apple](https://developer.apple.com/app-store/app-store-awards-2025)) [PRAC]; Structured ([blog](https://structured.app/blog/structuredfive)) [VENDOR]. Users valued a sun-based prayer visual ([Sun Dial](https://doi.org/10.1145/1358628.1358866)) [Qual]. |
| **Prayer** | **keep** | The door users come through, and red line 1. Keep the engine, windows, the neutral "Pray it now", Jumu'ah, travel modes, made-up prayers and private logging. Settings depth moves down a level (Settings row). The adhan gets asked about in onboarding (Notifications row). | Prayer-plus-planner apps have 0–16 ratings ([Barakah](https://itunes.apple.com/lookup?id=6756063623&country=us)). Notification or adhan failure drives low-star reviews once ads are absent ([Salatuk SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=686077611/sortby=mostrecent/json)) [REVIEWS]. `Docs/fiqh/2026-12-14-decisions.md` D1–D9. |
| **Axioms** | **simplify** | Basic work or study hours (name, days, from–until by clock or prayer), set from the Day view or Settings, not in onboarding. Fine-tuning goes to "More". | The axiom editor has 20+ controls (audit §A8). No outside evidence for or against; the owner uses it daily (audit §F6). **Judgment only.** |
| **Intake** | **simplify** | Keep critical medicine exactly as built. Start intake from "Medicine / Supplement / Water or drink", so a typed medicine name is always critical. That fixes a safety trap. Water stays a one-tap quick-add. Not in onboarding. | Matches Apple, Samsung and Medisafe ([MacRumors](https://www.macrumors.com/2023/06/06/ios-17-follow-up-medication-reminders/), [Samsung](https://news.samsung.com/us/samsung-announces-new-medications-tracking-feature-for-samsung-health/)) [PRAC]. Reminders double self-reported adherence ([Armitage](https://pmc.ncbi.nlm.nih.gov/articles/PMC7045248)) [MA]. Today a typed name starts with Critical off (audit §B2). |
| **Habits** | **simplify** | Keep the if-then sentence, floors, "just mark done", pause and the graduation offer. Take the worship/life class and night wird from presets. Cut "make this a habit". | If-then, d = 0.27–0.66 over 642 tests ([Sheeran 2024](https://doi.org/10.1080/10463283.2024.2334563)) [MA]. Range goals ([Scott & Nowlis](https://doi.org/10.1086/670766)) [Lab + field]. Reminder effects fade, which supports graduation ([Klasnja](https://pmc.ncbi.nlm.nih.gov/articles/PMC6401341)) [RCT, n = 44]. |
| **Paths** | **simplify** | Present the library as "habits to start", each with a sentence and a size, not as paths with rungs. Rung and step lines, pace and head start appear only once a path is running. Step-ups stay opt-in, capped at Sunnah limits. | Paths, rungs and graduation draw neither praise nor complaints in habit-app reviews (`habit_apps.md` §6) [ANEC]. "No challenge" is why some quit Finch ([App Store](https://apps.apple.com/us/app/finch-self-care-pet/id1528595748)) [ANEC]. Paths carry six concepts (audit §A11). |
| **Streaks and grace** | **simplify** | Keep the excuse system ("pardons"), make-up windows, welcome back and rolling consistency. Put the excuse switch two taps from Now. Move scope editing and the planned end to "More". Stop showing reserves as a count. The UI says one idea: "this doesn't break your progress". | Excused, sick and vacation states are the most-requested grace feature ([Strides](https://strides.uservoice.com/forums/249947-vote-on-features/suggestions/31798639-skip-pause-habit-without-failing), [Habitica](https://habitica.fandom.com/wiki/Tavern_and_Guild_Shutdown_FAQ)) [ANEC]. External attribution softens breaks ([Silverman & Barasch](https://doi.org/10.1093/jcr/ucac029)) [Lab]. No app shows more than two grace tools. |
| **Rewards** | **keep** | "Alhamdulillah" for worship, one true fact for life habits, a plain tick for everything else. It matches the evidence and costs nothing. | Informational feedback, d = +0.33 vs contingent rewards, −0.28 to −0.40 ([Deci 1999](https://doi.org/10.1037/0033-2909.125.6.627)) [MA]. In-app reinforcement did not help habits ([Stawarz](https://doi.org/10.1145/2702123.2702230)). |
| **Seasons** | **keep** | Year-round content with no setup, and the Ramadan door. Add one off switch, since none exists today. Ship only the cards the scholar review has cleared. | Ramadan spikes ([Sensor Tower](https://sensortower.com/blog/2024-q1-unified-top-5-lifestyle-units-mid_east-600b3087241bc16eb8090944)) [IND]. Fresh starts after landmarks ([Dai et al. 2014](https://doi.org/10.1287/mnsc.2014.1901)) [Obs]. No off switch today (audit §A14). |
| **Tasks** | **simplify** | Keep pick-3, deadlines, the reschedule helper and "never overdue". Choosing "today" must put the task on today's list. Not in onboarding. | The untimed-task trap (audit §B4; `packages/engine/lib/src/now/now_queue.dart:205-206`). A daily pick ritual is a favourite feature ([Any.do](https://www.capterra.com/p/173614/Any-do/reviews/Capterra___2933404/)) [ANEC]. Todoist never stacks overdue repeats ([help](https://www.todoist.com/help/articles/introduction-to-recurring-dates)) [PRAC]. |
| **Muhasabah and stats** | **simplify** | Keep a one-screen, skippable evening review, and per-habit consistency on the habit screen. Stats stay a menu-only second layer. Cut axiom-hours and task-history counts. Keep export and restore. | Monitoring plus goal review ([Michie](https://pubmed.ncbi.nlm.nih.gov/19916637/)) [MA]. Little interest in history ([Gouveia](https://doi.org/10.1145/2750858.2804290)) [Obs]. Reflection guilt ([Epstein 2016](https://pmc.ncbi.nlm.nih.gov/articles/PMC5428074)) [Qual]. |
| **Notifications** | **simplify** | Keep at most 3 digests after prayers, individual critical alerts with one follow-up, and task lead times. Ask about the adhan once in onboarding, with a preselected answer; today it is off and never offered. Keep fading for graduated habits; never fade medicine. | Batching 3 times a day ([Fitz](https://doi.org/10.1016/j.chb.2019.07.016)) [RCT]. Defaults, d = 0.68 ([Jachimowicz](https://ideas.repec.org/a/cup/bpubpo/v3y2019i02p159-186_00.html)) [MA]. Adhan off by default (audit §B9; `notification_plan.dart:92,98`). |
| **Widgets** | **keep** | Build the owed iOS widgets. If the owner agrees it fits red line 4, add an iOS lock-screen widget showing only the next prayer; lock-screen widgets were excluded only to protect medicine names (P06 line 704). Fix touch targets under 48 dp. | Widgets appear in 15–18% of Pillars reviews, mostly positive ([GB feed](https://itunes.apple.com/gb/rss/customerreviews/page=1/id=1559086853/sortby=mostrecent/json)) [REVIEWS]. "The lock screen widget is game changer" [ANEC]. Audit §E. |
| **Onboarding** | **simplify** | At most six screens and four real decisions, every answer preselected, ending on Now with today's prayers. Remove the commitments page and the "anything else" page that open full editors. | 10.2% leave on the first screen; productivity flows have a median of 4 screens ([Adapty](https://adapty.io/state-of-onboarding/report/)) [IND]. Day 0 decides ([RevenueCat](https://www.revenuecat.com/state-of-subscription-apps-2025)) [IND]. An owner-like setup takes about 23 screens (audit §B1). |
| **Settings** | **simplify** | One first page with the common items. One fixed "Advanced" group with headers. No global mode switch, and nothing that hides itself. Keep Calm mode and the helps/pressures check. | Office's Expert Mode and self-hiding menus failed; a fixed Advanced page replaced them ([Harris](https://learn.microsoft.com/en-us/archive/blogs/jensenh/the-expert-mode-misadventure)) [PRAC]. Fewer than 5% change settings ([Spool](https://archive.uie.com/brainsparks/2011/09/14/do-users-change-their-settings/)) [ANEC]. |

### Per-part verdicts

The "Change" column tells the engineer what kind of work each line is:
- **none:** no work.
- **UI:** screens and copy only.
- **default:** a preset value changes.
- **filter:** a small rule, not a model change.

| Row | Part | Verdict | How | Change |
|---|---|---|---|---|
| Item model | Six kinds in the engine | keep | Nothing in the evidence requires fewer | none |
| Item model | Kind as the first question on "+" | simplify | Name or preset first; one plain "What is it?" for custom names | UI |
| Item model | "Can come up during [work]" on every item | hide as advanced | Default: timed and critical items may interrupt; anytime items wait | UI |
| Timing | No set time, a clock time, after a prayer | keep | First layer. Habits default to after the first kept prayer | none |
| Timing | Window ("between two times") | hide as advanced | | UI |
| Timing | Offset (±3 h) and duration wheels | hide as advanced | Offset defaults to 0. Duration appears in appointment details | UI |
| Timing | Anchor to work hours or to another item | hide as advanced | | UI |
| Timing | Several times a day | simplify | Visible only for medicine, as "Add another dose time" | UI |
| Repeat | Once, every day, chosen days, times a week | keep | | none |
| Repeat | Every few days, monthly date, Hijri monthly date, times a month, start and end dates | hide as advanced | Presets set Hijri dates, such as Ayyam al-Beed | UI |
| Repeat | "On days another item happens" | cut | Removed from the editor. Engine support may stay. The owner's protein shake moves to chosen days | UI |
| Prayer | Engine, windows, "Pray it now", Jumu'ah, travel modes, made-up prayers, private logging | keep | | none |
| Prayer | Method (suggested), Asr method, kept prayers | keep | On the first page of prayer settings | none |
| Prayer | High-latitude rule, per-prayer offsets, stay rule, anchors only, Quran while Excused, week start | hide as advanced | Settings → Prayer → Advanced. The rulings themselves don't change | UI |
| Axioms | Name, days, hours by clock or prayer | keep | Offered from the Day view and Settings | UI |
| Axioms | Several blocks, travel buffers, per-prayer breaks, fixed break times, exception periods, start reminder | hide as advanced | | UI |
| Axioms | "Off today" and "different hours today" | keep | Long-press, as now | none |
| Intake | Critical mode: Taken / Skipped / Not sure, one follow-up, name hidden | keep | | none |
| Intake | Start from "Medicine / Supplement / Water or drink"; Medicine means critical | simplify | Fixes the typed-name trap | UI |
| Intake | Water quick-adds and ticks on Today's list | keep | | none |
| Intake | Custom units, targets, quick-add lists | hide as advanced | Presets fill them in | UI |
| Intake | "Make this a habit" | cut | Create the habit directly | UI |
| Habits | If-then sentence, floor, "just mark done", pause | keep | | none |
| Habits | Worship/life class | simplify | Comes from the preset; asked only for a custom habit | UI |
| Habits | Night wird toggle | hide as advanced | Presets set it (Qiyam) | UI |
| Habits | Graduation offer | keep | The thresholds are untested defaults (spec §6.7) | none |
| Paths | Library of 13; enrol with sentence, size and anchor | simplify | Called "habits to start". No "path" or "rung" words before enrolling | UI |
| Paths | Rung and step line, pace, head start | simplify | Only on the habit screen and card subtitle, once a path is running | UI |
| Paths | Opt-in step-ups with Sunnah ceilings | keep | | none |
| Paths | Custom ladder generator | hide as advanced | | UI |
| Streaks and grace | Rolling consistency ("21 of the last 28") | keep | Describes the past. Never shown as the target | UI copy |
| Streaks and grace | Current and longest run | hide as advanced | A best run may still appear as a one-line true fact | UI |
| Streaks and grace | Excused, Sick, Travelling (on the road / staying) | keep | Two taps from Now's overflow. "Staying" asks one question: more than four days? | UI |
| Streaks and grace | Per-item scope, planned-end wheel | hide as advanced | Defaults as in spec §6.9.1 | UI |
| Streaks and grace | Sunnah make-up windows | keep | Automatic | none |
| Streaks and grace | Reserves (2 per habit per Hijri month) | simplify | Still protect the run. Drop the counter and its copy | UI |
| Streaks and grace | Welcome back | keep | | none |
| Seasons | 21 cards, replace not stack | keep | Plus one off switch in Settings | filter |
| Tasks | Pick 3, still open, coming up, deadline, reschedule helper, never overdue | keep | | none |
| Tasks | "Today / this week / this month" for untimed tasks | simplify | "Today" adds it to today's picks. If 3 are already picked, offer a swap | UI (writes a pick) |
| Tasks | Notes, place | hide as advanced | | UI |
| Tasks | Lead-time reminder for timed tasks | keep | | none |
| Muhasabah and stats | Evening review | keep | One screen, skippable. The English label to be decided by the owner (§9) | UI copy |
| Muhasabah and stats | Per-habit consistency and 28-day grid | keep | On the habit screen | none |
| Muhasabah and stats | Stats screen | hide as advanced | Menu only, as now | none |
| Muhasabah and stats | Axiom hours; task and appointment history counts | cut | | UI |
| Muhasabah and stats | Season recaps, wellbeing answers, intake amounts, neutral critical log | hide as advanced | Inside stats | none |
| Muhasabah and stats | Export, import and restore, delete all | keep | | none |
| Notifications | Adhan per prayer | simplify | Asked once in onboarding. A plain note that iOS plays only a short alert | default + UI |
| Notifications | At most 3 digests after prayers; critical alerts; task lead times | keep | | none |
| Notifications | Fading for graduated habits | keep | Never for medicine | none |
| Notifications | Axiom start reminder | hide as advanced | Off, as now | none |
| Notifications | Android reliability guide | keep | Offered when the phone's maker is known to kill alarms | UI |
| Onboarding | Language, location, method, kept prayers | keep | | none |
| Onboarding | Adhan question | simplify | Joins the kept-prayers screen | UI |
| Onboarding | Commitments page | cut | Moves to the Day view and Settings | UI |
| Onboarding | Habits page | simplify | One suggestion after a kept prayer; up to 3; skippable | UI |
| Onboarding | "Anything else to add?" page | cut | The empty Today's list offers medicine, water and tasks later | UI |
| Onboarding | Honest copy and the privacy line | keep | | none |
| Settings | First page: Prayer, Notifications, Location, Language, Numbers, Theme, Hijri adjustment, Calm mode, Haptics, Your data | keep | | UI |
| Settings | Advanced group with fixed headers | hide as advanced | | UI |
| Settings | Helps/pressures check every 28 days | keep | | none |
| Widgets | Next, Today, Prayer (Android); iOS small and medium | keep | iOS is owed (P06 Task 13). Touch targets 48 dp or more | UI + build |

**Fiqh basis for keeping the excuse system.** The existing fiqh-guarded behaviour is unchanged. The rulings cited below come from `Docs/fiqh/2026-12-14-rulings-check.md`; no new worship behaviour is proposed.
- **Illness and travel:** the hadith that the reward of a regular deed continues during illness and travel, Bukhari 2996, is quoted by Ibn Baz ([binbaz.org.sa 12948](https://binbaz.org.sa/fatwas/12948/%D8%AD%D9%83%D9%85-%D9%85%D9%86-%D9%86%D9%88%D9%89-%D8%A7%D9%84%D8%B5%D9%8A%D8%A7%D9%85-%D8%AB%D9%85-%D9%85%D8%B1%D8%B6)).
- **Excused:** for menstruation, Ibn Baz extends it as a hope ([binbaz.org.sa 23550](https://binbaz.org.sa/fatwas/23550/%D9%87%D9%84-%D9%8A%D8%AC%D8%B1%D9%8A-%D9%84%D9%84%D8%AD%D8%A7%D9%89%D8%B6-%D8%A7%D8%AC%D8%B1-%D8%A7%D9%84%D8%B5%D9%84%D8%A7%D8%A9-%D9%81%D8%AA%D8%B1%D8%A9-%D8%B9%D8%A7%D8%AF%D8%AA%D9%87%D8%A7)).
- **Combining while travelling:** it is better on the road and better left once stopped ([Ibn Baz 20808](https://binbaz.org.sa/fatwas/20808/%D8%A7%D9%84%D8%A7%D9%81%D8%B6%D9%84-%D9%84%D9%84%D9%85%D8%B3%D8%A7%D9%81%D8%B1-%D8%AA%D8%B1%D9%83-%D8%A7%D9%84%D8%AC%D9%85%D8%B9-%D8%A7%D8%B0%D8%A7-%D9%83%D8%A7%D9%86-%D9%86%D8%A7%D8%B2%D9%84%D8%A7-%D9%88%D9%84%D9%8A%D8%B3-%D8%B9%D9%84%D9%8A%D9%87-%D8%AC%D9%85%D8%B9%D8%A9); [Ibn Uthaymeen](https://old.binothaimeen.net/content/8375)). This is why the two travel modes stay.
- **Length of stay:** the default is Ibn Baz's four-day rule ([binbaz.org.sa 20701](https://binbaz.org.sa/fatwas/20701/%D8%A8%D9%8A%D8%A7%D9%86-%D8%A7%D9%84%D9%85%D8%AF%D8%A9-%D8%A7%D9%84%D8%AA%D9%8A-%D9%8A%D9%82%D8%B5%D8%B1-%D9%81%D9%8A%D9%87%D8%A7-%D8%A7%D9%84%D9%85%D8%B3%D8%A7%D9%81%D8%B1)), with Ibn Uthaymeen's no-limit view as a setting ([binothaimeen 6943](https://old.binothaimeen.net/content/6943)). This is why "Staying" must ask about length.

**What this costs engineering.**
- **Almost everything is interface work.** Every line above is UI, copy or a default, except the season off switch, which is a small filter.
- **"Today" for a task needs no rule change.** The UI can write a pick through the existing pick rule.
- **Nothing touches the expensive parts.** The item model and the prayer engine stay as built.
- **Cutting and hiding each cost days** (brief §5). The event log keeps history, and removed code stays in git.

## 5. The core

**Judgment, built on §2 and §3:** these seven things make Mizan worth installing and worth keeping for years. Everything else stays, one step back.

1. **Prayer times you can trust from the first day.**
   - **Excellent means:**
     - Times are computed offline from location and a suggested method, and shown during onboarding so the user can check them against the mosque.
     - The adhan or alert fires on every supported phone, with the Android reliability guide offered when the phone's maker is known to kill alarms.
     - The app says plainly that iOS plays only a short alert unless the app is open.
     - The prayer card never says "late". It reads "Pray it now" after the chosen end.
     - Jumu'ah and travel follow the allowed scholars.
   - **Evidence:** once ads are gone, notification failure is what users punish ([Salatuk SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=686077611/sortby=mostrecent/json)) [REVIEWS]. The platform limit is real ([AlMosaly listing](https://apps.apple.com/sa/app/-/id438091943)).
2. **A Now screen that ends.**
   - **Excellent means:**
     - Always one card and one tap.
     - After each prayer, the next card is the thing the user anchored to it.
     - The end card names the next prayer: "Done until Asr".
     - Anytime items never get their own card.
     - No badge counts, no feed.
   - **Evidence:** structural nudges hold up best ([Mertens et al. 2022](https://doi.org/10.1073/pnas.2107346118); [Maier](https://pmc.ncbi.nlm.nih.gov/articles/PMC9351501)) [MA]. Use is glance-sized ([Gouveia](https://doi.org/10.1145/2750858.2804290)) [Obs].
3. **One to three habits anchored to prayers, growing in small steps.**
   - **Excellent means:**
     - Setup is a single sentence the user confirms, "After Fajr, I will read 1 page", with the smallest size preselected and only kept prayers offered as anchors.
     - Step-ups are offered only after steady weeks, take effect only if accepted, and never exceed Sunnah limits.
     - Worship gets "Alhamdulillah"; life habits get one true fact.
     - Graduation is offered, and then the prompts fade.
   - **Evidence:** if-then plans are the strongest mechanism Mizan has ([Sheeran 2024](https://doi.org/10.1080/10463283.2024.2334563)) [MA]. Plans work best for behaviours people already intend, so anchor only to kept prayers (`behavioral_science.md` §3). Range goals help ([Scott & Nowlis](https://doi.org/10.1086/670766)).
4. **Grace that asks for nothing.**
   - **Excellent means:**
     - A miss never shows as "broken".
     - Welcome back has no count of misses.
     - A missed night wird is offered as a make-up the next morning, automatically.
     - Excused, Sick and Travelling are two taps from Now, never ask a reason, never appear in summaries, and are never named on widgets.
   - **Evidence:** external attribution ([Silverman & Barasch](https://doi.org/10.1093/jcr/ucac029)) [Lab]. The time since the last visit predicts not returning ([Buyalskaya](https://pmc.ncbi.nlm.nih.gov/articles/PMC10151500)) [Obs]. Users ask for travel and illness states ([FivePrayer feeds](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=6755536905/sortby=mostrecent/json)) [ANEC].
5. **Reminders that respect attention.**
   - **Excellent means:**
     - At most 3 digests, after prayers.
     - The adhan by the user's choice.
     - Critical doses alerted one by one.
     - No promotional pushes, no late-night rescues, and pushes that fade as a habit steadies.
   - **Evidence:** batching ([Fitz](https://doi.org/10.1016/j.chb.2019.07.016)) [RCT]. Habituation ([Klasnja](https://pmc.ncbi.nlm.nih.gov/articles/PMC6401341)) [RCT].
6. **Medicine you must not miss.**
   - **Excellent means:**
     - Taken / Skipped / Not sure, with the last-taken time.
     - One follow-up after 30 minutes.
     - The name off the lock screen and home widgets by default.
     - No game elements, and no claim that it improves adherence.
   - **Evidence:** platform consensus ([MacRumors](https://www.macrumors.com/2023/06/06/ios-17-follow-up-medication-reminders/); [Medisafe](https://help-center.medisafe.com/en/articles/8103246-can-i-see-the-name-of-my-medications-with-my-notifications)) [PRAC]. Self-report gains only ([Armitage](https://pmc.ncbi.nlm.nih.gov/articles/PMC7045248)) [MA].
7. **A glance away.**
   - **Excellent means:**
     - Next-prayer and next-item widgets on both platforms, with "Done" for habits and tasks (never for medicine).
     - Safe while Excused (the Hijri date only).
     - Touch targets of 48 dp or more.
     - On iOS, a lock-screen next-prayer widget if the owner approves it.
   - **Evidence:** widgets are the most-praised feature among Western prayer trackers ([Pillars GB](https://itunes.apple.com/gb/rss/customerreviews/page=1/id=1559086853/sortby=mostrecent/json)) [REVIEWS].

**Second ring (kept, one step back):**
- the Day view;
- tasks;
- water and supplements;
- work and study hours;
- the evening review;
- seasons;
- the full habit library;
- stats;
- advanced settings.

**Judgment:** seasons are the second-ring feature most likely to matter for "years", because they renew every Hijri year with no setup. The apps that lasted 10–20 years did so on a stable, trusted core, not on content: Things, Way of Life, Streaks ([MPU](https://talk.macpowerusers.com/t/863-20-years-of-things-with-werner-jainek/46638); [Way of Life](https://apps.apple.com/us/app/-/id393159800)).

## 6. The hero

**The after-prayer moment.** You pray Dhuhr and tap **Prayed**. Now shows the one thing you said you would do after Dhuhr: "After Dhuhr: read 1 page". It takes one tap. Then: "Done until Asr, 15:21". The same moment reaches you off-screen in two ways: the after-Dhuhr digest lists what is due, and the widget shows the next prayer and the next item.

**Why this moment (evidence, then judgment).**
- **It is where users already are.** People come to Muslim apps for prayer. Not one prayer-plus-planner app has traction ([Barakah](https://itunes.apple.com/lookup?id=6756063623&country=us)), while prayer apps have hundreds of millions of installs ([Muslim Pro Play](https://play.google.com/store/apps/details?id=com.bitsmedia.android.muslimpro)).
- **It is Mizan's best-evidenced mechanism.** If-then plans tied to an existing cue have the largest and most replicated effect ([Sheeran 2024](https://doi.org/10.1080/10463283.2024.2334563)) [MA]. Event cues build automaticity where reminders do not ([Stawarz 2015](https://discovery.ucl.ac.uk/id/eprint/1468224/)). The five prayers are the most frequent, stable cue a practising Muslim has. Repetition in response to the same cue predicts habit ([Keller 2021](https://pubmed.ncbi.nlm.nih.gov/33405284/)) [RCT].
- **It is the right kind of nudge.** It nudges by structure (right thing, right moment, one tap) rather than by more pushes, the type that survives bias correction ([Maier](https://pmc.ncbi.nlm.nih.gov/articles/PMC9351501)) [MA]. That fits the owner's "Mizan is simply a nudge", and it fits the people who respond most to nudges, those not yet consistent ([Buyalskaya](https://pmc.ncbi.nlm.nih.gov/articles/PMC10151500)).
- **It is glance-sized and it ends** (red line 9). That is the opposite of the infinite video feed in Athan ([App Store](https://apps.apple.com/us/app/-/id505858403)) and the phone locks in FivePrayer ([App Store](https://apps.apple.com/us/app/fiveprayer-pray-on-time/id6755536905)).
- **It survives lapses.** Excused hides prayer names, but prayer times still anchor items (spec §6.9.1), so "after Asr" dhikr still comes up. A missed day ends with "New day. Bismillah.", not a count.

**What the design must make true.**
- The prayer card is always first while its window is open.
- The transition from "Prayed" to the anchored item feels like one motion, not two screens.
- The end card names the next prayer and its time.
- The widget and the digest tell the same story as the screen.
- In Arabic, the moment reads natively (right to left, with Arabic numerals if chosen).
- **What it is not:** not a lock, not a streak, not a score, and never a "late" label.

## 7. Brief for the designer

**For Claude Design.** This section stands on its own.

**What Mizan is.**
- A Muslim-first day companion for iPhone and Android, in Arabic and English, light and dark.
- Prayer is the top of the day. The home screen answers one question, "what do I do now?", one card at a time, and the queue always ends.
- Everything stays on the phone: no account, no servers, no analytics.
- Users are Muslims aged 18–40 who want structure but are not yet consistent. The design must survive lapses.

**What it is built around: the after-prayer moment (§6).**

**Design system and references.**
- The current look, Clay and Sky (`Docs/design/2026-12-14-design-direction.md`, `lib/design/`), is a starting point, not a constraint. The owner wants the whole visual design overhauled, and it may be replaced entirely.
- The owner rejects, unseen, any design that is not grounded in researched work by real designers (cite the references that drove each choice), and anything with a Google Material look.
- `Docs/app/screens/` holds 53 functional screenshots. Judge flows from them, not looks.

**Global rules.**
1. **Two levels only.** Each screen has one fixed "More" place, one step down. There is no global simple/advanced switch, and nothing hides or moves itself based on usage.
2. **Every choice has a preselected answer.** Most people never change a default.
3. **One main action per card, and one tap to log.**
4. **Plain words.** Use the table below.
5. **Red lines that shape the screens:**
   - Prayer first, everywhere.
   - No "late" label inside a prayer window, no red, no "overdue", no shame or streak-loss copy.
   - No points, badges, levels or leaderboards.
   - Worship completions get a quiet "Alhamdulillah" (under one second). Life habits get one true fact. Everything else gets a plain tick.
   - The queue always ends.
   - Excused is never shown on the face of Now, on widgets or on the lock screen, and never asks a reason.
   - Medicine has no game elements, and its name is hidden on the lock screen and home widgets by default.
6. **RTL is first-class.**
   - Arabic is not a translation layer.
   - Respect the known Arabic sign-placement and dark-mode selection-border issues (audit §E).
   - Support the iOS edge-swipe back.
7. **Touch targets are at least 48 dp,** including widgets (today 40 and 36 dp) and the sun band's ticks (19–22 dp).

**Words the interface uses.**

| Internal term | Say in the UI |
|---|---|
| axiom | "work or study hours" (shown as "commitments" today) |
| intake; critical | "Medicine" (always critical), "Supplement", "Water or drink" |
| anchor | "After Fajr", "after work" |
| floor | "Start with" plus a size |
| path, rung, step | "habits to start"; "step 3 of 5" only once a habit plan is running |
| state period | "My state": Excused, Sick, Travelling |
| digest | "Reminders after prayers" |
| muhasabah | "Evening review" with "Muhasabah" beside it in English; "محاسبة" in Arabic (owner to confirm) |
| reserve; priority ladder; occurrence; eligible day; novelty window | never shown |

**Screens and flows, ranked by importance.** Each lists what it must do, what moves to the second layer, and what disappears.

**1. Now (home).**
- **Must do:**
  - **Prayer card.** It leads while its window is open: "Open until 14:47", one action, "Prayed". It has no skip and no snooze. After Asr's chosen end, or after Isha's midnight, it reads "Pray it now": neutral, never "late", never red. On Fridays it shows Jumu'ah. While travelling it notes "2 rak'ahs".
  - **After a prayer is logged.** The next card is what the user anchored to it, with "Done" and quiet "Skip today" and "Snooze" links.
  - **Critical dose card.** "Taken / Skipped / Not sure" plus "Last taken yesterday 20:02". After 30 minutes it becomes the passive "Did you take the 08:00 dose?".
  - **Today's list.** One line ("Today's list, 4 left") that opens to ticks and "+250 ml". It must close without scrolling on a 375×812 screen.
  - **End card.** "Done until Asr, 15:21". Every 28 days it may carry "Is Mizan helping you or pressuring you?".
  - **Other cards and lines:**
    - welcome back after a gap ("New day. Bismillah."), with no count of misses;
    - the make-up card for a missed night wird, the next morning;
    - the status line during work ("Work until 16:00 · Paused for Dhuhr").
  - **Overflow menu.** It holds **My state**, two taps from Now.
- **Second layer:** "See the whole day" (the Day view) and the menu.
- **Disappears:** reserve counts and any streak banner. The excuse switch never sits on the face of Now.

**2. First run (onboarding).** The target is at most six screens and four real decisions, landing on Now with the next prayer.
- **The screens:**
  1. Language, preselected from the phone.
  2. Location: city search in Arabic or Latin letters, or GPS.
  3. Prayer times: the method is preselected and today's times are shown, so the user can check them.
  4. "Which prayers do you already pray regularly?" plus one adhan question, with an answer preselected per the owner's decision (§9).
  5. "One small habit": suggestions anchored to the kept prayers, each as a sentence ("After Fajr, I will read 1 page") with the smallest size preselected. Up to three. Skippable.
  6. "Before you start": "Most habits take two to five months; missing a day won't undo your progress", and "Everything stays on this phone". Begin.
- **Second layer:** work or study hours, medicine, water and tasks. These are offered later, from the empty Today's list and the Day view.
- **Disappears:**
  - the "Do you work, study or go to school?" page;
  - the "Anything else to add?" page;
  - any full editor inside onboarding;
  - the words "path", "rung", "floor" and "axiom".

**3. Add something ("+").** Targets:
- a daily medicine at 08:00 in 6 taps or fewer (today 10–13);
- an errand for today in 4 taps or fewer (today about 11 plus a separate pick);
- these tap counts are judgment targets.

- **Must do:**
  - **Start.** One screen with a name field and suggestions in the user's language: Medicine, Vitamin, Water, Quran, Gym, Walk, Appointment, Errand. A suggestion fills in the kind, timing and repeat.
  - **Custom names.** A custom name gets one plain question: "What is it?", with the answers "Medicine / Supplement / Water or drink / A habit to build / Something to get done". Medicine turns on "must not miss", with the name hidden on the lock screen.
  - **"When?"** It keeps the owner's question "Does this have a time?" as its title. The answers are No set time · At a clock time · After a prayer. For habits, "After" the first kept prayer is preselected.
  - **"How often?"** Once · Every day · Chosen days · Times a week. Then Save.
  - **Choosing "today"** for an errand puts it on today's list. If three are already picked, offer a swap.
- **Second layer**, under a "More options" place on each step:
  - windows, offsets and durations;
  - several times a day (shown directly for medicine as "Add another dose time");
  - anchors to work or to other items;
  - every few days, and monthly dates in Gregorian and Hijri;
  - start and end dates;
  - "Can come up during work";
  - notes and place;
  - units, targets and quick-add lists;
  - night wird.
- **Disappears:**
  - the kind question as the first screen;
  - "Does this have a time?" as a separate page (its words live on as the title of "When?");
  - "On days another item happens";
  - "Make this a habit".

**4. Habits: start one, and the habit screen.**
- **Must do:**
  - **The library.** "Habits to start", grouped Worship and Life, plus "Your own habit".
  - **Enrolling.** One sentence, sizes with the smallest preselected, an anchor from the kept prayers, and Save.
  - **The habit screen shows:**
    - "21 of the last 28 days" as a plain description;
    - a 28-day grid;
    - the plan line ("Juz 12, step 3 of 5"), only once a plan is running;
    - the step-up offer ("Ready for 2 pages?" with "Yes, from today" and "Not now");
    - the modes "Just mark done" and "Pause";
    - the graduation offer after steady weeks.
- **Second layer:** current and longest run, history, custom ladders.
- **Disappears:** the reserve counter and its copy.

**5. Widgets.**
- **Must do on Android:**
  - **Next:** a prayer goes first when it overlaps. "Done" for habits and tasks, never for medicine.
  - **Today:** ticks and "+250 ml".
  - **Prayer:** a countdown and the Hijri date. While Excused, only the Hijri date.
- **iOS:** small and medium versions of the same. Add a lock-screen next-prayer widget (prayer only) if the owner approves it.
- **Disappears:** nothing.

**6. My state (the excuse system).**
- **Must do:**
  - **Opening it.** Two taps from Now's overflow.
  - **Three choices:** Excused · Sick · Travelling.
  - **Travelling** asks "On the road or staying in a city?". "Staying" asks "More than four days?", because the rule on shortening depends on it.
  - **No reason is ever asked.** Ending a state is the same two taps.
  - **The quoted hadith** (Bukhari 2996) appears as a quote, not as a promise in the app's voice. For Excused it is worded as a hope.
- **Second layer:** "What this covers" for each item, the planned end date, and the Quran setting.
- **Disappears:** nothing else. Keep the wording respectful: never "a break from prayer".

**7. Notifications and permission moments.**
- **Must do:**
  - Ask for permission only when first needed: adhan, a medicine or a timed task.
  - Digests go out after Fajr, Dhuhr and Maghrib by default.
  - Medicine is alerted one dose at a time.
  - The adhan setting says plainly what iOS can and cannot play.
  - Offer the Android reliability guide when the phone's maker is known to stop alarms.
- **Second layer:** digest times, and the work-start reminder.

**8. Day view.**
- **Must do:**
  - A timeline from Fajr to Fajr, with prayers as the spine and work cut by prayer breaks.
  - "I prayed it" for a missed prayer.
  - Long-press to move an item ("Just today / From now on").
  - Undo.
  - "Add your work or study hours" when none are set.
- **Second layer:** previous days and editing.

**9. Evening review.**
- **Must do:** one screen with four parts:
  - "Blessings to thank for";
  - "To return to" (never "missed");
  - "Your prayers in their time — only you see this" (Excused days are never shown);
  - "One small step for tomorrow".
- It is skippable. Its reminder after Isha is optional.
- **Disappears:** anything longer than one screen.

**10. Tasks.**
- **Must do:**
  - "For today" (up to 3), "Still open" (no red, never "overdue") and "Coming up".
  - A reschedule helper.
- **Second layer:** notes and place.

**11. Settings.**
- **Must do:** one first page with:
  - Prayer, Notifications, Location, Language, Numbers, Theme, Hijri adjustment;
  - Calm mode, Haptics;
  - Your data.
- **Advanced:** one group with fixed headers for the high-latitude rule, per-prayer adjustments, the stay rule, anchors-only, Quran while Excused and week start.
- **Disappears:** any idea of an expert mode.

**12. Stats and data (second layer, from the menu).**
- **Must do:**
  - per-habit consistency;
  - water and supplement amounts;
  - the neutral medicine log;
  - season recaps;
  - wellbeing answers;
  - export, restore and delete.
- **Disappears:** axiom hours and task-history counts.

**13. Work or study hours editor.**
- **Must do:** name, days, and from–until by clock time or prayer.
- **Second layer:** several blocks, travel buffers, prayer-break lengths, fixed break times and exception periods.

## 8. Risks

**The measurement problem comes first.** Red line 11 means Mizan cannot see how it is used. Every signal below therefore needs one of these:
- the owner using the layered build daily for four weeks and noting each trip to "More";
- a voluntary beta of about 10–20 testers, Arabic- and English-speaking and including women, who share their exports and answer three short interviews;
- store reviews after launch, coded the way §2 coded competitors.

The thresholds below are judgment, not evidence.

| # | Risk | What would show the recommendation was wrong | Response |
|---|---|---|---|
| 1 | The core is too thin to keep people for years: Finch's "no challenge" problem ([App Store](https://apps.apple.com/us/app/finch-self-care-pet/id1528595748)). | Most testers still logging at week 4 say there is "nothing new", or stop opening the app between weeks 4 and 8. | Bring the habit library and seasons forward. They are built and one step back. |
| 2 | Layering hides something many people need: Office's Expert Mode failure ([Harris](https://learn.microsoft.com/en-us/archive/blogs/jensenh/the-expert-mode-misadventure)). | Three or more of ten testers ask for, or fail to find, the same option that exists under "More". Or the owner opens the same "More" for the same reason more than once a week. | Promote that one option to the first layer. Never add a global switch. |
| 3 | The planner depth goes unused, and Mizan is a prayer-and-habit app in practice (§2 planner data). | After four weeks, most testers have no task and no intake item, while prayer and habit logs continue. | Stop investing in tasks and intake. Market Mizan as prayer and habits. |
| 4 | Reminders fail on real phones, and once there are no ads, that dominates reviews ([Salatuk SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=686077611/sortby=mostrecent/json)). | Any missed adhan or medicine alert on a supported phone in the beta. After launch, notification failures in more than the market's ~6% of 1–2★ reviews. | Fix it before any feature work. |
| 5 | A no-points, no-blocker nudge can't compete with FivePrayer-style enforcement and streaks. | Testers or reviewers mostly ask for prayer streaks, blockers or friends. Store installs stay flat through Ramadan. | Do not cross the red lines. Strengthen the after-prayer moment, widgets and seasons, and revisit positioning. |
| 6 | The excuse system's wording or placement misfires, especially for women ([FivePrayer SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=6755536905/sortby=mostrecent/json)). | Any female tester finds the flow uncomfortable or visible to others. Or the scholar review flags the wording. | Reword with the scholar review. Keep it off the face of Now and off the widgets. |
| 7 | The defaults fit user zero, not most users. | Testers' exports show the same default changed by most of them (digest times, adhan, method). | Change the default to what most chose. |
| 8 | Scholar and native-Arabic review (release checklist; audit §E) push launch past Ramadan, the main acquisition window ([Sensor Tower](https://sensortower.com/blog/2024-q1-unified-top-5-lifestyle-units-mid_east-600b3087241bc16eb8090944)). | Reviews still open eight weeks before Ramadan. | Ship the reviewed subset of paths and season cards. Add the rest in updates. |
| 9 | iOS has never run the real app (audit §E). The iOS pass may show limits that weaken the hero on iPhone: the short adhan alert, and the 64-notification budget. | Device testing on iPhone shows missed or late alerts. | Finish the iOS platform pass before the beta. |
| 10 | "Data-driven" positioning attracts dashboard lovers who churn, and pulls the design toward stats ([Gouveia](https://doi.org/10.1145/2750858.2804290)). | Beta requests and reviews are mostly for more charts, and those testers stop logging. | Keep stats as a second layer. Position Mizan as a calm nudge. |

### Evidence that challenges a red line (outside the main recommendation)

**Red line 11: no data leaves the device.** This red line has the clearest measurable costs. **Judgment:** the evidence is weak to moderate, and none of it shows that keeping data on the device lowers retention, so it does not justify changing the rule. The within-rules answer is a voluntary beta with exported files.
- **Mizan cannot learn which depth gets used,** and no public dataset fills that gap: the only large feature-usage dataset covers B2B web software ([Pendo 2019](https://go.pendo.io/rs/185-LQW-370/images/2019%20Feature%20Adoption%20Report%20Digital.pdf)) [IND].
- **A caregiver alert needs a server.** Medisafe says users with a "Medfriend" were 59% more likely to still use it after 90 days ([Medisafe](https://www.medisafe.com/?p=97)) [VENDOR; the source page returned 404, so this is unverified].
- **Islamic apps under-serve relatedness** ([Kabir et al. 2024](https://arxiv.org/abs/2402.02061)) [Qual, preprint]. The 2025–26 breakouts all use social circles.

**Red line 5: no headline prayer streak (and the no-enforcement stance).** **Judgment:** not strong enough to argue against the rule.
- **The case against the rule.** The fastest-growing trackers lead with streaks, blockers and circles ([FivePrayer lookup](https://itunes.apple.com/lookup?id=6755536905&country=sa)). Duolingo calls streaks its strongest lever, though its own former product chief calls the link "likely correlation and selection bias" ([Lenny's](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)) [VENDOR].
- **The case for it.** A broken streak lowers continuation, especially when people blame themselves ([Silverman & Barasch](https://doi.org/10.1093/jcr/ucac029)) [Lab]. Guilt-driven religious motivation is associated with worse wellbeing ([Ryan et al. 1993](https://doi.org/10.1037/0022-3514.65.3.586)) [Obs; not re-verified].

**Red lines 2 and 3: no points, no worship rewards.** The evidence supports them ([Deci 1999](https://doi.org/10.1037/0033-2909.125.6.627); [Mazéas 2022](https://doi.org/10.2196/26779)) [MA].

## 9. Questions for the owner

1. **Do you accept "layer, keep the engine"?** That includes this cut list:
   - linked repeats (your protein shake moves to chosen days);
   - "make this a habit";
   - axiom-hours and task-history stats;
   - the commitments and "anything else" onboarding pages.
2. **Adhan in onboarding.** Should the preselected answer be "Alert me at each prayer" or "Off"? In a Muslim-first app, a preselected answer reads as a recommendation.
3. **iOS lock-screen widget.** Is a widget that shows only the next prayer acceptable under red line 4? It was excluded only to protect medicine names.
4. **Scholar review scope for version 1.** Should all 13 paths and 21 season cards be reviewed before release, or a reviewed subset first, so release can meet Ramadan?
5. **Words.** In English, should "Muhasabah" appear alone or as "Evening review (Muhasabah)"? Should axioms be "commitments" or "work or study hours"? Is "My state" the right name for the excuse system?
6. **Positioning on the store page.** Is Mizan "a calm nudge after every prayer" or "a data-driven life tracker"? The evidence favours the first for the people you want to reach.
7. **Beta.** Will you recruit 10–20 testers, Arabic- and English-speaking and including women, who share exports and answer short interviews? Without them, the risks in §8 cannot be checked, because red line 11 rules out analytics.
8. **Reserves.** Should they be silent (recommended), resized toward the tested 2 per week, or removed?
9. **Seasons default.** On, with an off switch (recommended), or off until the user chooses?

## 10. Owner decisions (2026-12-19)

1. **Verdict and cut list:** accepted in full. Layer the depth, keep the engine, and cut the five parts listed in question 1.
2. **Adhan in onboarding:** preselected to "Alert me at each prayer".
3. **iOS lock-screen widget:** yes, next prayer only. It never shows medicine, and while Excused it shows only the Hijri date.
4. **Words:** all three as proposed.
   - "Evening review (Muhasabah)" in English, "محاسبة" in Arabic.
   - "Work or study hours" for axioms.
   - "My state" for Excused, Sick and Travelling.
5. **Reserves and the seasons default:** the recommended answers stand until the owner says otherwise.
   - Reserves stay silent.
   - Seasons are on, with an off switch.
6. **Still open, not needed before the design:**
   - the scope of the scholar review (question 4);
   - store positioning (question 6);
   - the beta (question 7).
