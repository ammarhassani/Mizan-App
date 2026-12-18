# Evidence on feature depth in consumer software (for Mizan: keep, manage, or cut)

Compiled 2026-12-18. Strength tags on every source:
**[MA]** meta-analysis · **[PR]** peer-reviewed study (journal or refereed conference) · **[IND]** large industry dataset (vendor-produced, not independently audited) · **[PRAC]** practitioner guidance or first-party design post-mortem · **[ANEC]** anecdote, press report, or opinion.
Where I read only an abstract, press release, or search summary rather than the full text, the finding says so.

---

## 1. Feature fatigue: capability vs usability before and after use (Thompson, Hamilton & Rust 2005 and follow-ups)

### Takeaway
The core finding holds up and has been extended. Before use, people over-weight capability. After use, they weight usability. So feature-rich products win the first choice and lose satisfaction and repeat choice. The follow-up work points the same way: people overestimate how much they will use features, and learning costs suppress actual use. No direct, independent replication of the 2005 experiments turned up.

### Cited Findings
- **[PR]** Thompson, Hamilton & Rust, "Feature Fatigue: When Product Capabilities Become Too Much of a Good Thing", *Journal of Marketing Research* 42(4):431–442, Nov 2005, DOI 10.1509/jmkr.2005.42.4.431. Consumers "give more weight to capability and less weight to usability before use than after use". So they pick feature-heavy products that do not maximize their satisfaction once used. Experts and novices both showed the effect. The authors suggest firms offer "a wider range of simpler, more specialized products" instead of all-purpose ones. — [MSI working paper page](https://msi.org/working-papers/feature-fatigue-when-product-capabilities-become-too-much-of-a-good-thing); [AcaWiki summary](https://acawiki.org/Feature_Fatigue:_When_Product_Capabilities_Become_Too_Much_of_a_Good_Thing) (abstract-level only; I did not read the full paper)
- **[PRAC/press release about PR]** In the in-store study, 66% chose the model with the most features. In a later study where participants used virtual digital video players, 56% preferred a simpler model. — [UMD Smith School press release, Apr 2006](https://www.rhsmith.umd.edu/news/feature-fatigue-research-proves-simpler-products-are-better-manufacturers-advised-lose-extra) (the release gives no sample sizes)
- **[PRAC]** Popular version: Rust, Thompson & Hamilton, "Defeating Feature Fatigue", *HBR* 84(2):98–107, Feb 2006. It argues that adding features raises initial sales but erodes "customer equity" through dissatisfaction, returns, switching and negative word of mouth, and it proposes a model for weighing the two. — [CBS News reprint/summary](https://www.cbsnews.com/news/defeating-feature-fatigue); citation confirmed in [MIT SMR reference list](https://sloanreview.mit.edu/article/which-features-increase-customer-retention)
- **[PR-derived, summarized in practitioner outlet]** Hamilton, Rust & Dev, "Which Features Increase Customer Retention?", *MIT Sloan Management Review*, Winter 2017 (pub. 30 Nov 2016). Hotel field data covered 18 months of visits before and 18 months after the stay, plus a choice experiment run with Forrester. The features that attract (free internet raised predicted share 3–17%) differ from the features that retain (free bottled water had the largest retention effect). Guests "consistently overestimated" how much they would use features. In the authors' earlier electronics experiments, a 21-feature video player won the initial choice over a 7-feature one, but after use participants were less satisfied with it and less likely to choose it again. — [MIT SMR](https://sloanreview.mit.edu/article/which-features-increase-customer-retention) (no sample sizes in the article)
- **[PR]** Meyer, Zhao & Han, "Biases in Valuation vs. Usage of Innovative Product Features", *Marketing Science* 27(6):1083–1096, 2008. In two experiments with a computer game, buyers paid more for an upgrade with new capabilities but did not fully use them. Purchase is "inflated by optimism about future usefulness"; usage is governed by short-term learning costs. — [INFORMS DOI page](https://pubsonline.informs.org/doi/fpi/10.1287/mksc.1080.0367); [SMU repository](https://ink.library.smu.edu.sg/lkcsb_research/1293) (abstract only)

### Inferences
- The mechanism is a usability cost felt at use, not the mere existence of capability. The research says the problem is depth that the user must confront, not depth as such. That supports managing depth (hide it until needed, good defaults) at least as much as cutting it. My interpretation.
- For an unreleased app, the "before use" bias works on the builder too. Each feature looked valuable when specified; Meyer et al. predict users will under-use the ones with learning costs.
- Mizan has no purchase moment where capability sells, since it has no store shelf and its screenshots show little depth. So the upside of feature richness (winning first choice) is weaker for Mizan than for a gadget, while the downside (post-use dissatisfaction) still applies. Interpretation.

### Gaps
- I found no independent direct replication of Thompson et al. 2005. Hamilton & Thompson (2007, *JCR*, "Is there a substitute for direct experience?") is a known follow-up but I did not verify its content.
- All of this evidence comes from physical devices, games and hotels. I found no peer-reviewed feature-fatigue study on mobile productivity or habit apps.

---

## 2. Feature usage statistics: what Pendo, Standish and others actually measured

### Takeaway
The "80% of features rarely or never used" figure (Pendo 2019) is a vendor aggregate of customer-tagged elements in B2B web software over three months. The "64% rarely or never used" figure (Standish, 2002) comes from four internal corporate applications. Neither measures consumer mobile apps. Both are often over-cited. A stronger caution comes from Microsoft and Evernote: users do use a wide range of features, but each user uses a different subset. So "unused in aggregate" does not mean "safe to cut".

### Cited Findings
- **[IND]** Pendo, *2019 Feature Adoption Report* (Suja Thomas, 5 Feb 2019). Sample: "615 Pendo subscriptions for customers who have used Pendo for more than a year". Data: "an aggregation of anonymized Pendo usage data over a three-month period". A feature is "delineated by a 'tag'", meaning whatever customers chose to tag. Findings: "an average of 12% of features generate 80% of average daily usage volume", and "80% of features are rarely or never used". "Rare" is the features producing the last 5% of usage. The chart splits rarely-or-never into 56% and 24%, but the layout does not clearly say which is which. Verticals include banking, HR tech, education, logistics, healthcare and e-commerce. The $29.5B "wasted R&D" figure multiplies the 80% by Gartner cloud revenue ($175.8B) and a 21% R&D share. Pendo sells in-app guides and reports that customers using ≥25 guides raised daily feature use by 25%, a commercial conflict of interest. — [Pendo 2019 report PDF (read in full)](https://go.pendo.io/rs/185-LQW-370/images/2019%20Feature%20Adoption%20Report%20Digital.pdf); [landing page](https://www.pendo.io/resources/the-2019-feature-adoption-report/); [press release](https://prnewswire.com/news-releases/pendo-data-suggests-29-5-billion-in-global-cloud-rd-investment-squandered-when-software-features-go-unused-300789477.html)
- **[IND]** A later Pendo benchmark uses a different metric: a median 6.4% of features drive 80% of clicks. It is not comparable with the 2019 12%. — [Mind the Product summary](https://www.mindtheproduct.com/users-engage-with-6-of-product-features-product-benchmark-findings.md) (secondary; not opened in full)
- **[ANEC; weak provenance]** Standish Group "64% of features rarely or never used" (often given as 45% never and 19% rarely). Source: Jim Johnson's keynote at XP 2002, Sardinia. Standish confirmed to Mike Cohn that the data came from "four internally developed projects at four companies", all internal-use and "No commercial products". Cohn asks people to "please stop" citing it as general. — [Mountain Goat Software (Mike Cohn)](https://mountaingoatsoftware.com/blog/are-64-of-features-really-rarely-or-never-used)
- **[PRAC, first-party]** Jensen Harris (Microsoft Office UX lead, 2006): "Although conventional wisdom holds that 'everyone only uses the same few features in Office,' the reality is that people use an amazingly wide range of functionality. So, one person's ideal default 'short' menu was exactly the wrong thing for someone else." He also says "the miles-long list of feature requests" showed people wanted more, and that the UI, not the program, felt bloated. — [Harris, "Combating the Perception of Bloat"](https://learn.microsoft.com/en-us/archive/blogs/jensenh/combating-the-perception-of-bloat-why-the-ui-part-3)
- **[PRAC, first-party]** Harris (Feb 2006): Word had "hundreds of options… most people never change any of them… Yet, many top feature requests are things already in Options." — [Harris, "The Expert Mode Misadventure"](https://learn.microsoft.com/en-us/archive/blogs/jensenh/the-expert-mode-misadventure)
- **[ANEC, CEO statement]** Phil Libin (Evernote CEO, Aug 2013) said users each use a small part of Evernote: "it's a different 5 percent for everyone". The product had spread too thin, with no core experience. — [VentureBeat, Jan 2016](https://venturebeat.com/business/evernotes-5-problem-offers-a-cautionary-lesson-to-tech-companies)
- **[PR, PhD field survey]** McGrenere (2002), 53 Microsoft Word users. Only 24.5% agreed "I want only the functions I use" (66.0% disagreed). 45.3% preferred unused functions "tucked away" (39.6% disagreed). 50.9% said it was important to "continually discover new functions". Users differed: some were "feature-shy", some "feature-keen". — [McGrenere PhD thesis, Univ. of Toronto, 2002 (Table 3-5)](https://www.cs.ubc.ca/~ksbooth/PUB/docs/JMcGrenere2002.pdf)

### Inferences
- Aggregate low usage is consistent with each user using a different, small subset (Libin's "different 5%", Harris's "wide range"). So low usage alone does not say which features to cut. Interpretation.
- Users said they prefer "tucked away" over "removed" by about 2:1 (45% vs 24.5%). That supports layering over cutting, but the sample is small and from 2002 desktop software.
- For Mizan's pitch to the owner, cite neither the 80% nor the 64% as "proof most features are useless". At most, Pendo shows usage in B2B web tools is highly concentrated.

### Gaps
- **I found no reliable mobile-specific, consumer-app, per-feature usage dataset.** Analytics vendors (Mixpanel, Amplitude) publish engagement benchmarks, but I found none that measured share of features used in consumer mobile apps.
- The Pendo 56%/24% split between "rare" and "never" cannot be resolved from the PDF layout.

---

## 3. Choice overload: two meta-analyses and what they mean for onboarding questions and settings

### Takeaway
Choice overload is not a general law. The first meta-analysis found a mean effect of about zero, with large variance. The second found a reliable effect under specific conditions: complex choice sets, hard decisions, uncertain preferences, and a goal of minimizing effort. A new user facing onboarding questions meets all four conditions. An experienced user with settled preferences browsing settings meets few.

### Cited Findings
- **[MA]** Scheibehenne, Greifeneder & Todd (2010), "Can There Ever Be Too Many Options? A Meta-Analytic Review of Choice Overload", *Journal of Consumer Research* 37:409–425. 63 conditions from 50 experiments, N = 5,036: "a mean effect size of virtually zero but considerable variance between studies". There were several potential preconditions but "no sufficient conditions could be identified". More choice was beneficial when people had clear prior preferences or expertise. — [Full text PDF](https://abcwest.cogs.indiana.edu/pmwiki/pdf/scheibehenne.options.2010.pdf); [RePEc](https://ideas.repec.org/a/oup/jconrs/v37y2010i3p409-425.html)
- **[MA]** Chernev, Böckenholt & Goodman (2015), "Choice Overload: A Conceptual Review and Meta-Analysis", *Journal of Consumer Psychology* 25(2):333–358, DOI 10.1016/j.jcps.2014.08.002. 99 observations, N = 7,202. Four moderators: choice-set complexity, decision-task difficulty, preference uncertainty, decision goal. Higher levels of each, and "a more prominent effort-minimizing goal", lead to greater overload. "When moderating variables are taken into account the overall effect of assortment size on choice overload is significant." Satisfaction/confidence, regret, choice deferral and switching likelihood are interchangeable measures of overload. — [Kellogg research page](https://www.kellogg.northwestern.edu/faculty/research/detail/2015/when-product-assortment-leads-to-choice-overload-a-conceptual); [Kellogg Insight summary](https://insight.kellogg.northwestern.edu/article/what-predicts-consumer-choice-overload) (abstract-level)
- **[PR, commentary]** The two teams disagreed in print. Chernev et al. published "Choice overload: Is there anything to it?" as a comment. Scheibehenne et al. replied, disputing the critique of their approach. — [Scheibehenne et al. reply, 2011](https://abcwest.cogs.indiana.edu/pmwiki/pdf/scheibehenne.reply.2011.pdf)

### Inferences
- **Onboarding questions:** a new user is uncertain about preferences (they don't yet know what an 8-level priority ladder or a 4-layer grace system means) and wants to minimize effort. That is the high-risk zone on Chernev's moderators. The measured outcomes include choice deferral and switching, which in an app mean abandoning onboarding or leaving. So ask few questions, each easy, each with a preselected answer (see §5 on defaults).
- **Settings screens:** users who open settings usually have a specific preference. Clear preferences are Scheibehenne's condition where more options help, so a fuller settings screen is lower risk, provided it is organized (low complexity) and searchable.
- **Item creation** (the "new item" sheet with timing, repeat rules, priority, kind) is a repeated decision task. Its difficulty and complexity determine overload more than the raw count of fields. Interpretation.

### Gaps
- No meta-analysis tests choice overload in software settings or app onboarding specifically. The application above is extrapolation from consumer-assortment experiments.

---

## 4. Progressive disclosure, layered interfaces, and the risks of "advanced mode" toggles

### Takeaway
Hiding depth behind a stable, visible second level is well supported by expert guidance and some small controlled studies. Hiding it with automatic adaptation, or with a global "expert/advanced mode" switch, has a documented failure record at Microsoft. User-controlled (adaptable) layers beat system-controlled (adaptive) ones in the HCI studies.

### Cited Findings
- **[PRAC]** Nielsen, "Progressive Disclosure" (NN/g, 3 Dec 2006). It defers "advanced or rarely used features to a secondary screen" and claims gains in 3 of 5 usability components: learnability, efficiency, error rate. It needs a correct split, with frequent features up front backed by task analysis and frequency data, and "It must be obvious how users progress from the primary to the secondary disclosure levels." Warning: "designs that go beyond 2 disclosure levels typically have low usability because users often get lost". "It's rarely a good idea to offer multiple ways to progress to secondary options." Staged disclosure (wizards) suits tasks with independent steps and fails when steps are interdependent. The article is mostly expert judgment; it reports no quantitative results of its own. — [NN/g](https://www.nngroup.com/articles/progressive-disclosure/)
- **[PR, small n]** Carroll & Carrithers (1984), "Training Wheels in a User Interface", *CACM* 27:800–806. Blocking error-prone advanced functions for novices produced "substantially faster learning coupled with better learning achievement". The control group spent nearly a quarter of its time recovering from errors the training interface blocked. NN/g's summary reports 21–26% faster time on task across two studies. One summary gives n = 12 (6 per condition), not verified against the paper. — [IBM Research record](https://researcher.watson.ibm.com/publications/training-wheels-in-a-user-interface); [NN/g summary](https://www.nngroup.com/articles/training-wheels-user-interface/)
- **[PR]** McGrenere, Baecker & Booth (CHI 2002), a field study with 20 participants over several weeks. It compared Word 2000 with adaptive menus against a two-interface prototype: a personal interface the user customizes, plus the full interface, one click apart. Participants "felt that they were better able to both navigate through the menus and toolbars and to learn with our multiple-interfaces prototype", with "important differences in satisfaction and control". Rankings differed between feature-shy and feature-keen users; 7 feature-shy participants ranked the personal interface first. Also, 7 of 20 participants did not realize the adaptive menus were adapting. — [McGrenere thesis (full text)](https://www.cs.ubc.ca/~ksbooth/PUB/docs/JMcGrenere2002.pdf); [CHI 2002 citation](https://bibtex.github.io/CHI-2002-McGrenereBB.html)
- **[PR]** Findlater & McGrenere (CHI 2004), a lab study with 27 participants. A static split menu was significantly faster than an adaptive one. The adaptable (user-controlled) menu was preferred by most users, and was faster than adaptive when not shown first. — [Paper PDF](https://www.cs.ubc.ca/labs/edapt/papers/findlater2004.pdf) (abstract and secondary summary)
- **[PRAC, first-party post-mortem]** Office 2000 "Adaptive/Personalized Menus" (auto-hiding rarely used commands) "were not successful… they actually add complexity". The reasons: "There was no way to get the default 'short' menu right"; scanning took two passes; and "Auto-customization, unless it does a perfect job, is usually worse than no customization at all." Users experienced "randomness and unpredictability". "Most customers, especially those in corporate environments, turn both of these features off." Microsoft turned them off by default in Office 2007. Harris called hiding without restructuring cleaning a room by hiding "everything under the bed". — [Harris, "Combating the Perception of Bloat"](https://learn.microsoft.com/en-us/archive/blogs/jensenh/combating-the-perception-of-bloat-why-the-ui-part-3); [Harris, "The End of Personalized Menus"](https://learn.microsoft.com/en-us/archive/blogs/jensenh/the-end-of-personalized-menus)
- **[PRAC, first-party post-mortem]** Office 12 Beta 1 "Expert Mode" in Options, killed after Beta 1. It showed only common preferences until a checkbox revealed advanced settings in place. Harris: "if you need even one Expert Mode setting even once, your user experience is destroyed". The checkbox was hard to find, advanced items flooded every section, and "no one is ever going to do the extra click to turn Expert Mode off again". "We couldn't get the classification of Expert Mode right; more people than we thought needed one or two Expert Mode settings and nearly all of them required assistance to get Expert Mode turned on." The replacement: common preferences on a simple first page, plus one browsable "Advanced" section with group headers and "no 'auto' behavior—everything has a clear, browsable home that remains the same session to session." — [Harris, "The Expert Mode Misadventure"](https://learn.microsoft.com/en-us/archive/blogs/jensenh/the-expert-mode-misadventure)

### Inferences
- The evidence favors **static, predictable, two-level** disclosure, where each advanced option has a fixed home one step away (for example a "More" section inside the item sheet). It does not favor a global "Simple/Advanced mode" switch or automatic hiding based on usage. This maps directly onto Mizan's choice between "keep but layer" and an "advanced mode" toggle.
- A mode toggle also creates two products to test. The Expert Mode post shows the classification problem: the team cannot predict which "advanced" option a given user needs once. That is the same "different 5% for everyone" problem.
- Mizan has five item kinds, rich timing rules and an 8-level priority ladder. These would need a sensible default for each kind, with depth reachable in place, at no more than two levels.

### Gaps
- I found no recent (post-2015) controlled study of progressive disclosure on mobile, nor any A/B data published by a consumer app on "advanced mode" toggles.
- The "two products to maintain" engineering cost of a mode toggle is argued by practitioners but has no quantified source.

---

## 5. Defaults

### Takeaway
Defaults are one of the strongest, best-replicated levers in behavioral science (meta-analytic d ≈ 0.68), and field anecdotes say most software users never change settings. For Mizan, the default configuration effectively is the product most users get.

### Cited Findings
- **[MA]** Jachimowicz, Duncan, Weber & Johnson (2019), "When and why defaults influence decisions: a meta-analysis of default effects", *Behavioural Public Policy* 3(2):159–186. 58 studies, N = 73,675. Pooled d = 0.68 (95% CI 0.53–0.83), with "substantial variation". Effects were larger in consumer domains and smaller in environmental ones. Defaults work more when they operate through endorsement (signal what the designer recommends) or endowment (the status quo feels owned). Some studies found no effect and two found negative effects. Publication-bias checks suggested larger effects, if anything, were underreported. — [RePEc/IDEAS](https://ideas.repec.org/a/cup/bpubpo/v3y2019i02p159-186_00.html); [Columbia Business School page](https://business.columbia.edu/faculty/research/when-and-why-defaults-influence-decisions-meta-analysis-default-effects) (abstract-level)
- **[PRAC, authors' popular write-up]** In two-option decisions, the preselected option is chosen about 27% more often on average. — [Rotman Management, Spring 2020](https://rotman.utoronto.ca/Connect/Rotman-MAG/Issues/2020/Back-Issues---2020/Spring2020-BehaviouralInsights/Spring2020-FreeFeatureArticle-DefaultsAreNotTheSame)
- **[ANEC/PRAC; self-selected sample]** Jared Spool (UIE, 14 Sep 2011): "several hundred" Word users sent in their settings files, and "Less than 5% of the users we surveyed had changed any settings at all" out of "150+ settings". Users assumed Microsoft had chosen the defaults carefully, which "turned out not to be the case". — [UIE Brain Sparks](https://archive.uie.com/brainsparks/2011/09/14/do-users-change-their-settings/)
- **[PRAC]** Office: "most people never change any of them… They open the dialog box, shudder in fear, and then close it." — [Harris](https://learn.microsoft.com/en-us/archive/blogs/jensenh/the-expert-mode-misadventure)
- **[PRAC]** 37signals (2005) argued that preferences push decisions onto users and become a substitute for design decisions. — [Signal v. Noise, "The problem with preferences"](https://signalvnoise.com/archives2/getting_real_the_problem_with_preferences_interface_design_and_the_customer_experience) (title and theme confirmed; text not read in full)

### Inferences
- If more than 95% of users keep defaults, each of Mizan's 19 areas should work fully configured by default. Grace layers, Hijri seasons, digests and the evening review should ship with values chosen by the owner, not left blank or asked for at onboarding. A sensible default lets a feature stay in the product without adding work for the user.
- Defaults work partly through endorsement. A preselected value in a Muslim-first app will be read as a recommendation, and for worship-adjacent items possibly as a religious one. Defaults for worship paths must therefore sit at or below Sunnah ceilings (which matches red line 8). Interpretation.

### Gaps
- I found no study of how often mobile app users change settings. Spool's data is desktop Word, self-selected, and its exact sample size is not given.

---

## 6. Onboarding drop-off, time-to-value, and D1/D7/D30 retention benchmarks

### Takeaway
Most users decide in the first session. Over 80% of subscription trials start on install day. Typical D30 retention for health, lifestyle and productivity apps is in the low single digits to about 10%. Onboarding data shows the steepest loss on the first screen, then small per-screen losses. Longer flows lower trial starts but correlate with higher revenue in health and fitness. All benchmark figures are vendor data with inconsistent definitions.

### Cited Findings
**Retention benchmarks**
- **[IND]** Adjust: all-app average 26% at D1, 13% at D7, 7% at D30 (page undated). — [Adjust retention guide](https://adjust.com/resources/guides/user-retention) (seen via search snippet; the related Adjust blog returned HTTP 429)
- **[IND, secondary aggregation]** Category D30 figures disagree across aggregators. Health & Fitness ranges about 3–8.5% (Business of Apps cites AppsFlyer at about 3% for 2023 and Adjust at about 8%). Productivity ranges about 2.7–9.6%. Lifestyle is about 5.9%, the lowest at D7/D30 in one table. These differences come from method (classic vs rolling Day N), platform and sample. — [Business of Apps, H&F benchmarks](https://businessofapps.com/data/health-fitness-app-benchmarks); [Getstream retention guide](https://getstream.io/blog/app-retention-guide) (secondary; primary tables not verified)
- **[PR]** Baumel, Muench, Edan & Kane (2019), *JMIR* 21(9):e14567, measured objective panel data on 93 Android mental-health apps with ≥10k installs. Median 15-day retention was 3.9% and 30-day retention 3.3%. **Tracker apps** had a median D30 of 6.1%, peer-support 8.9%, mindfulness 4.7%, breathing 0.0%. — [JMIR](https://www.jmir.org/2019/9/e14567)
- **[IND]** RevenueCat, *State of Subscription Apps 2025*: 75,000+ apps, $10B+ revenue. "82% of trial starts occur the same day a user installs an app." Median yearly-plan retention fell from 47.1% to 44.1%, monthly from 18.8% to 17.0%. "Nearly 30% of annual subscriptions are canceled in the first month." For Health & Fitness, median trial-to-paid is 39.9% (top decile 68.3%) and the refund rate 4.71%, the second-highest category. — [RevenueCat 2025](https://www.revenuecat.com/state-of-subscription-apps-2025)
- **[IND]** RevenueCat, *State of Subscription Apps 2026* (115,000+ apps, $16B+, 2025 data), Health & Fitness medians: download-to-trial (D30) 6.9%, trial-to-paid 37.7%, download-to-paid (D35) 2.9%, 82.1% of trials on Day 0. Productivity: 78% of trial starts on Day 0 (the lowest category), 71.9% of paid conversions on Day 0, 77% of subscriptions monthly. — [RevenueCat 2026, Productivity page](https://www.revenuecat.com/state-of-subscription-apps-2026-productivity)

**Onboarding length and drop-off**
- **[IND]** Adapty, *State of Onboarding 2026* (Nov 2025–Oct 2026, App Store, Adapty-built flows; number of apps not stated). 10.2% of onboarding sessions end on the first screen. After screen 3, each screen loses "1.5% or less". Median length: Health & Fitness 12 screens, Utilities and Productivity 4. Completion: Utilities 89.8% (highest), Health & Fitness 65.1% (lowest). Trial starts per open: 4.95% for 1–5-screen flows vs 2.1–2.8% for 11+. Paid per open: 1.20% for 1–5 screens vs 2.33% for 21+. Adapty states that both the length–revenue link and the completion–payment link are correlations, not causes. — [Adapty](https://adapty.io/state-of-onboarding/report/)
- **[IND]** Mobbin, a study of 1,460 onboarding flows: the average app has 25 onboarding screens, ranging from 3 to 187. — [Mobbin](https://mobbin.com/blog/the-long-onboarding-a-study-of-1-460-flows)
- **[IND, B2B web]** Chameleon product-tour data: three-step tours had a 66% completion rate, the best after single-step (2021 report). Five-step tours fall to 21.6% (2024 report). Average completion 33.5% (2024) vs 61% (2019). — [Chameleon blog](https://www.chameleon.io/blog/product-tour-benchmarks-highlights); [Chameleon 2024](https://www.chameleon.io/benchmark-report-24)
- **[IND, B2B SaaS]** Userpilot 2024, 188 companies: onboarding checklist completion averages 19.2% (median 10.1%). — [Userpilot](https://userpilot.com/blog/?p=197841)
- **[ANEC]** A widely repeated rule that "each extra screen cuts completion 10–20%" has no dataset behind it. Adapty's data contradicts it after screen 3. — [Glance](https://thisisglance.com/learning-centre/how-can-i-check-if-my-onboarding-flow-is-too-long)

### Inferences
- The decision window is Day 0 (80%+ of trials, about 72% of productivity paid conversions). Whatever depth Mizan has must not delay the first useful moment: today's prayer times plus one item on Now.
- Productivity and utility apps run short onboarding (median 4 screens, about 90% completion). Health and fitness runs long (12 screens, 65% completion). Mizan sits between them; the first-screen loss (10%) is the main cost to manage.
- A plausible "good" D30 for Mizan is high single digits. Tracker-style apps hit about 6% median in Baumel's data. Do not treat 20%+ as a baseline.
- Mizan is on-device only and collects no data (red line 11), so it cannot measure any of this after launch without an opt-in mechanism. The owner should decide depth with this external evidence, not plan to "learn from analytics". Interpretation.

### Gaps
- I could not access a primary 2025/2026 AppsFlyer or Adjust table of D1/D7/D30 by category; the AppsFlyer report pages did not load the data. Category figures above are secondary.
- No benchmark for Islamic or prayer apps, nor for Arabic-language markets specifically.
- No public "time-to-value" benchmark for consumer mobile apps; existing figures are B2B SaaS.

---

## 7. Focused products vs suites: case studies (kept, hid, or cut depth, and what happened)

### Takeaway
No case shows that cutting depth by itself revived a product. Evernote cut peripheral apps and still stagnated. What the cases do show: (a) splitting a product is risky unless the network effect is overwhelming (Messenger survived it; Foursquare undid it after ten years). (b) Restructuring a habitual product after launch costs usage (Snapchat). (c) Companies merge overlapping products into one core (Google Inbox into Gmail; Messenger back into Facebook). (d) Minimal apps win launch attention, then add depth slowly (Clear). Most of the evidence is press reporting and company statements, not controlled data.

### Cited Findings
| Case | Depth decision | Outcome | Strength |
|---|---|---|---|
| **Evernote** | Breadth sprawl (Food, Hello, Skitch etc.). Libin 2013: "a different 5 percent for everyone". New CEO O'Neill (2015) promised to winnow features; Food was shut down and folded into the main app (Aug 2015); 18% layoffs. | A 2017 review said Evernote had been "stagnant" apart from a Windows refresh. Bending Spoons acquired it (Nov 2022). From 4 Dec 2023 the free plan was capped at 50 notes and 1 notebook; Evernote said "the majority of our Free users" were below that, and 9to5Mac argued that count includes abandoned trials. | ANEC |
| **Facebook Messenger** | Unbundled messaging from the Facebook app (forced, mid-2014). | Heavy 1-star review backlash on iOS, yet it became the #1 free app and passed 500M Android downloads in 2014. In March 2023 Meta began testing putting the Messenger inbox back inside the Facebook app. | ANEC |
| **Foursquare / Swarm** | Split check-ins (Swarm) from discovery (Foursquare), 2014. | Backlash (#hateswarm, 2-star rating). Crowley admitted Swarm lacked "fun and playfulness"; gamification and mayorships were re-added. The company claimed 90% of active check-in users moved to Swarm. In Oct 2024 the Foursquare City Guide app was shut down, reversing the 2014 split and concentrating on Swarm. | ANEC |
| **Google Inbox** | Separate, opinionated email client (bundles, snooze) alongside Gmail. | Announced Sept 2018, shut down end of March 2019 so Google could focus on Gmail alone (paraphrase of the announcement). Smart Reply, snooze and nudges were ported into Gmail; trip bundles were not ported at announcement. | PRAC/ANEC |
| **Wunderlist → Microsoft To Do** | Acquired 2015, replaced by a new app rather than evolved. | Shutdown announced for 6 May 2020. Founder Christian Reber publicly offered to buy it back to avoid user anger; Microsoft declined to comment and nothing came of it. Reber then announced Superlist. | ANEC |
| **Snapchat 2018 redesign** | Restructured navigation (friends and media split). | Petition over 1.2M signatures. Daily active users fell from 191M (Q1) to 188M (Q2 2018); Spiegel attributed it to "a slightly lower frequency of use… due to the disruption caused by our redesign". Parts were rolled back; revenue still grew 44% year on year. | ANEC (company-reported numbers) |
| **Microsoft Office 2000–2007** | Hid depth with adaptive menus (2000) and an Expert Mode (2006 beta), then restructured into the Ribbon plus fixed Options pages. | Adaptive menus: users turned them off, and they were disabled by default in 2007. Expert Mode was cut after Beta 1. | PRAC (first-party) |
| **Basecamp / 37signals** | "Say no" by default; "Make features work hard to be implemented"; watch for "feature loops (features that lead to more features)". | No public retention data. A critic argued the approach yields a "lowest common denominator" product for a broad audience. | PRAC |
| **Things 3 vs OmniFocus** | Things: curated simplicity. OmniFocus: power and customization. | Reviewers recommend Things "for most people" and OmniFocus for those who need its power; AppleInsider says OmniFocus is overwhelming unless you need it. No usage or revenue data public. | ANEC |
| **Notion** | Extreme depth (blocks, databases), managed with an intent question at signup and templates against the "blank page". | Third-party teardowns only. Some template users report prefilled templates overwhelm or make their own pages feel incomplete. | ANEC |
| **Clear (Realmac, 2012)** | Gesture-only, near-featureless to-do list. | 350,000 copies sold in 9 days. Added reminders in 2014 after user demand ("finally supports reminders"). Relaunched in 2024 with in-app purchases. | ANEC |

Sources for the table:
- Evernote — [VentureBeat 2016](https://venturebeat.com/business/evernotes-5-problem-offers-a-cautionary-lesson-to-tech-companies); [TechCrunch, "The feast is over", Aug 2015](https://techcrunch.com/2015/08/26/the-feast-is-over); [The Next Web, Jan 2017](https://thenextweb.com/apps/2017/01/17/evernote-is-still-dead-to-me-but-the-ios-app-looks-better-than-ever/); [TechCrunch, 29 Nov 2023](https://techcrunch.com/2023/11/29/its-official-evernote-will-restrict-free-users-to-50-notes); [Engadget](https://www.engadget.com/evernote-officially-limits-free-users-to-50-notes-and-one-measly-notebook-174436735.html); [9to5Mac](https://9to5mac.com/2023/11/28/evernote-free-users-new-limits/)
- Messenger — [TechCrunch, Jul 2014](https://techcrunch.com/2014/07/28/facebook-moving-messages/); [Engadget, Aug 2014](https://www.engadget.com/2014-08-05-oh-look-everyone-hates-facebook-messenger.html); [Motley Fool, Sep 2014](https://www.fool.com/investing/general/2014/09/02/facebook-messenger-dominates-despite-poor-reviews.aspx); [Global News, 500M](https://globalnews.ca/news/1515355/facebook-messenger-tops-500-million-downloads-on-android); [TechSpot, Mar 2023](https://www.techspot.com/news/97874-meta-bringing-messenger-back-facebook-mobile-app.html)
- Foursquare/Swarm — [NPR, Jul 2014](https://www.npr.org/blogs/alltechconsidered/2014/07/30/336531811/some-loyal-foursquare-users-are-checking-out-after-swarm-spinoff); [Engadget, Jun 2015](https://www.engadget.com/2015-06-24-foursquare-swarm-split.html); [Fast Company](https://www.fastcompany.com/3045975/foursquare-to-swarm-users-wait-come-back); [TechCrunch, Oct 2024](https://techcrunch.com/2024/10/22/farewell-to-foursquares-app)
- Google Inbox — [Google Workspace Updates, Sep 2018](https://workspaceupdates.googleblog.com/2018/09/inbox-by-gmail-shutdown.html); [VentureBeat](https://venturebeat.com/business/google-will-kill-inbox-by-gmail-in-march-2019)
- Wunderlist — [TechCrunch, Dec 2019](https://techcrunch.com/2019/12/09/microsoft-to-finally-shut-down-to-do-list-app-wunderlist-on-may-6-2020); [Fortune, Sep 2019](https://fortune.com/2019/09/09/microsoft-redesigned-to-do-app-wunderlist-founder-buy-back/); [9to5Mac, May 2020](https://9to5mac.com/2020/05/06/wunderlist-founder-superlist-app/)
- Snapchat — [MacRumors, Aug 2018](https://www.macrumors.com/2018/08/07/snapchat-redesign-millions-of-lost-users/); [Android Authority, petition](https://androidauthority.com/snapchat-update-redesign-roll-back-old-version-petition-837317); [Phys.org/AFP, May 2018](https://phys.org/news/2018-05-snapchat-dials-redesign-riled-users.pdf)
- Office — [Harris, bloat](https://learn.microsoft.com/en-us/archive/blogs/jensenh/combating-the-perception-of-bloat-why-the-ui-part-3); [Harris, Expert Mode](https://learn.microsoft.com/en-us/archive/blogs/jensenh/the-expert-mode-misadventure)
- Basecamp — [Getting Real, "Start with No"](https://basecamp.com/gettingreal/05.3-start-with-no); [Getting Real, "Hidden costs"](https://basecamp.com/gettingreal/05.4-hidden-costs); [OnStartups critique](https://www.onstartups.com/tabid/3339/bid/187/Disagreeing-with-37signals-1-Less-Is-Sometimes-Less.aspx)
- Things/OmniFocus — [The Sweet Setup](https://thesweetsetup.com/weve-updated-our-review-of-the-best-gtd-app-suite-for-iphone-ipad-and-mac/); [AppleInsider, Feb 2023](https://appleinsider.com/articles/23/02/22/omnifocus-3-review-exceptionally-powerful-to-do-app)
- Notion — [Onboard Me teardown](https://onboardme.substack.com/p/how-notion-solved-the-blank-page-product-strategy-deepdive); [Candu](https://candu.ai/blog/how-notion-crafts-a-personalized-onboarding-experience-6-lessons-to-guide-new-users)
- Clear — [Engadget, Feb 2012](https://www.engadget.com/2012-02-23-clear-350-000-sales-in-9-days-ipad-and-mac-versions-coming-soo.html); [The Next Web, Apr 2014](https://thenextweb.com/news/simple-list-app-clear-finally-supports-reminders); [TechCrunch, Jan 2024](https://techcrunch.com/2024/01/08/an-original-app-store-innovator-clear-relaunches-its-swipeable-to-do-list-app-with-in-app-perks)

### Inferences
- **Evernote** is the closest analogue to Mizan's risk: many capabilities, no single core loop, each user using a different slice. Cutting peripheral apps did not fix that; the lacking core experience was the problem. The lesson is "define and polish the core loop", not "cut to N features". Interpretation.
- **Snapchat** shows the cost of restructuring after users have formed habits. Mizan is unreleased, so restructuring depth now (layering, defaults, cutting) has near-zero user cost. After launch it will not.
- **Messenger and Foursquare** argue against splitting Mizan into separate apps (for example a habit app and a prayer planner). Without a social network effect, Foursquare's split was ultimately reversed.
- **Clear** shows a minimal app can launch strongly, but users later asked for depth (reminders). Minimalism helped at launch and needed depth later.
- **Office** is the best-documented case of a deep product, and its answer was to restructure the depth into a predictable layout, not to cut it or hide it by usage.

### Gaps
- No case has public retention data before and after a depth change. Outcomes are press-reported downloads, ratings, daily active users or shutdowns, so causal claims are weak.
- I did not verify the reported Bending Spoons-era layoffs (129 in Feb 2023), Evernote v10's feature removals, or one unverified 2026 report that Microsoft To Do is being shut down.
- No Things or OmniFocus usage, retention or revenue figures are public.
- I found no primary source for Notion's activation data.

---

## 8. Kano model (basic needs vs delighters) and jobs-to-be-done

### Takeaway
Kano is a widely used practitioner framework with weak measurement evidence. Reviews find its questionnaire items low quality, its classification unreliable at small samples, and its "delighters become basics over time" pattern only partly confirmed. Use it as a vocabulary, not as evidence. I found no controlled evidence base for jobs-to-be-done.

### Cited Findings
- **[PR, review]** Mikulić & Prebežac (2011) compared five Kano classification methods. Only the Kano questionnaire and direct classification suit the design stage. Penalty-reward contrast analysis is questionable, and the importance grid is not recommended. The critical-incident technique is valid but of questionable reliability. — [Managing Service Quality, Emerald](https://www.emerald.com/insight/content/doi/10.1108/09604521111100243/full/html) (abstract-level)
- **[PRAC/conference, Google researchers]** Chapman & Callegaro (Sawtooth Software Conference 2022), "Kano Analysis: A Critical Survey Science Review". Standard Kano items are "low quality survey items" paired with questionable theory and scoring; validity is "suspect on several counts"; category assignment may be unreliable with N < 200. — [Google Research](https://research.google/pubs/kano-analysis-a-critical-survey-science-review/)
- **[PR]** A test of dynamic Kano (attributes migrating from delighter to basic over time) found the trajectories "partially confirmed". — [Journal of Industrial Engineering and Management](https://doi.org/10.3926/jiem.2591) (abstract-level)

### Inferences
- If the owner sorts Mizan's 19 areas with Kano labels, they should not expect a survey to validate them reliably at the sample sizes an indie pre-launch app can reach (well under 200). Interpretation.
- Hamilton, Rust & Dev's attraction-vs-retention split (§1) is the closest empirical analogue to Kano. Features that win the first choice differ from those that keep users.

### Gaps
- I did not search jobs-to-be-done literature in depth. I know of no peer-reviewed controlled evidence that JTBD-led scoping improves retention. It should be presented as a framework, not evidence.

---

## 9. Complexity and abandonment in personal productivity, habit and health apps

### Takeaway
In health and habit apps, the reasons people give for abandoning are effort (data-entry burden), loss of interest, and confusing interfaces. Dropout is high even in trials (about 43%). One CHI study found that reminder-and-tracking designs support repetition but not habit formation, while cues tied to existing events build automaticity.

### Cited Findings
- **[PR, national survey]** Krebs & Duncan (2015), *JMIR mHealth uHealth* 3(4):e101. A survey of 1,604 US phone owners in June 2015. Of 934 who had downloaded health apps, 45.7% had stopped using some, "primarily due to high data entry burden, loss of interest, and hidden costs". Confusing interfaces were also among the top reasons per a trade summary. These reasons are self-reported. — [JMIR mHealth](https://mhealth.jmir.org/2015/4/e101); [FierceHealthcare summary](https://www.fiercehealthcare.com/mobile/study-mhealth-app-use-not-prevalent-so-developers-must-boost-quality-and-lower-costs)
- **[MA]** Meyerowitz-Katz et al. (2020), *JMIR* 22(9):e20283. Across 17 studies of app-based chronic-disease interventions, pooled dropout was 43% (95% CI 29–57): 49% in observational studies and 40% in RCTs. Heterogeneity was extreme (I² > 99%). — [JMIR](https://www.jmir.org/2020/9/e20283)
- **[PR]** Baumel et al. (2019): median D30 retention 3.3% across 93 mental-health apps; tracker apps 6.1%. — [JMIR](https://www.jmir.org/2019/9/e14567)
- **[PR]** Stawarz, Cox & Blandford (CHI 2015), "Beyond Self-Tracking and Reminders". A 4-week study plus a review of 115 habit apps found "Relying on reminders supported repetition but hindered habit development, while event-based cues led to increased automaticity; positive reinforcement was ineffective." Existing apps "focus on self-tracking and reminders, and do not support event-based cues." — [UCL Discovery](https://discovery.ucl.ac.uk/id/eprint/1468224/)

### Inferences
- **Data-entry burden** is the top reported reason for abandoning. Mizan's rich item-creation options (timing rules, repeat rules, 8 priority levels, 5 kinds) are a direct data-entry cost at each item. The defaults and the fast path for creating an item therefore matter more for retention than the depth of what is available. Interpretation.
- **Event-based cues** have evidence behind them, and Mizan already has the strongest event anchors available to its users: the five daily prayers. Anchoring habits "after Fajr" or "after Asr", instead of clock-time reminders, is the evidence-aligned use of Mizan's timing depth and a reason to keep that capability. The CHI result on positive reinforcement also supports Mizan's red line 2 (no points). Interpretation.
- High dropout (about 43%) even in supported trials means some loss is structural. Depth decisions should be judged against that baseline, not against zero.

### Gaps
- I found no peer-reviewed study that varies the number of features in a productivity or habit app and measures retention. The link from complexity to abandonment rests on self-reports (Krebs & Duncan) and indirect evidence.
- No research found on Muslim or prayer-planner apps specifically.
