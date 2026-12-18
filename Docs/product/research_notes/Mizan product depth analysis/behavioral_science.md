# Behavioral science evidence for Mizan's nudge and habit mechanisms

Notes compiled 2026-12-18. These notes verify the key claims in `reports/Habit app retention psychology.md` (called "the prior report" below), correct what was overstated, and add newer work.

Evidence strength tags used on every finding:
- [MA]: meta-analysis or systematic review.
- [RCT]: randomized trial, including randomized field experiments and micro-randomized trials.
- [Lab]: lab or online experiment.
- [Obs]: observational or log data.
- [Qual]: interviews, surveys or content analysis.
- [Rev]: narrative review or theory.
- [Op]: opinion, industry or press.

Where only an abstract or a secondary summary was available, the finding says so. "Not re-verified" marks claims carried over from the prior report that this pass did not check against the primary source.

## 1. Habit formation timing and lapses (Lally 2010, Singh 2024, Buyalskaya 2023)

### Takeaway
Automaticity takes about 2 to 5 months for simple daily behaviours and longer for effortful ones such as the gym (about 4 to 7 months). The range between people is very wide. A single missed day does not materially set habit formation back. What predicts habit is repeated performance in response to the same cue. A long gap after a miss is the strongest predictor of not coming back.

### Cited Findings
- **Lally et al. 2010** [Obs, within-person modelling; n = 96 volunteers, 84 days, self-chosen eating, drinking or activity behaviour]. Median time to 95% of the automaticity asymptote was 66 days, with a range of 18 to 254. The abstract states: "Missing one opportunity to perform the behaviour did not materially affect the habit formation process." — [Lally et al. 2010, DOI](https://doi.org/10.1002/ejsp.674); [BPS summary](https://bps.org.uk/research-digest/how-form-habit); [abstract wording confirmed via search of indexed copies](https://scienceblog.com/missing-a-single-day-didnt-significantly-set-back-the-forming-of-a-new-habit-in-a-ucl-study-which-found-new-daily-habits-took-an-average-of-66-days-to-become-automatic/)
- A secondary summary notes that participants who missed the behaviour often did not go on to form habits, and that automaticity was self-reported. The "one miss is fine" finding therefore does not extend to frequent misses. — [ScienceBlog summary](https://scienceblog.com/missing-a-single-day-didnt-significantly-set-back-the-forming-of-a-new-habit-in-a-ucl-study-which-found-new-daily-habits-took-an-average-of-66-days-to-become-automatic/) (secondary source)
- **Singh, Murphy, Maher & Smith 2024**, *Healthcare* [MA; 20 studies, n = 2,601, PROSPERO-registered].
  - Only 4 studies measured time to habit. They reported medians of 59 to 66 days, means of 106 to 154 days, and an individual range of 4 to 335 days. The authors summarise this as "two to five months".
  - These times are a narrative summary, **not a pooled estimate**. The pooled meta-analysis is of intervention effects on habit strength: SMD 0.69 (95% CI 0.49 to 0.88), I² = 87%.
  - Morning practice formed habits faster than evening practice: a mean of 106 vs 154 days for stretching.
  - Self-chosen behaviours formed stronger habits.
  - The review reports no findings on missed days. — [Singh et al. 2024, PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC11641623/); [DOI](https://doi.org/10.3390/healthcare12232488)
- **Keller et al. 2021**, *British Journal of Health Psychology* [RCT; n = 192, 84 days of daily diaries].
  - Planning a nutrition behaviour around a daily routine cue and planning it around a clock-time cue both increased automaticity, with **no difference between conditions**.
  - Repeated enactment of the plan was the key predictor of automaticity.
  - Per Singh et al., only 23% of participants in Keller's data reached the habit threshold, with a median of 59 days (range 4 to 335). — [Keller et al. 2021, PubMed](https://pubmed.ncbi.nlm.nih.gov/33405284/); [Singh et al. 2024](https://pmc.ncbi.nlm.nih.gov/articles/PMC11641623/)
- **Buyalskaya, Ho, Milkman, Li, Duckworth & Camerer 2023**, *PNAS* [Obs, machine learning on log data]. Gym data: 60,277 users and more than 12 million check-ins, with an analytic n of 30,110. Hospital handwashing data: 5,246 workers and more than 40 million opportunities, with an analytic n of 3,124.
  - Gym habits took about 4 to 7 months to reach 95% of predictability. Handwashing took weeks (about 9 to 10 shifts). There is "no magic number."
  - For gym attendance, **time since the last visit was the most important predictor, and it was negative for 76% of users**. Day-of-week streaks were positive for 69%.
  - In a randomized gym intervention (StepUp), **less habitual (less predictable) gym-goers responded more to the intervention**: habit strength and intervention response correlated at r = −.48. — [Buyalskaya et al. 2023, PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC10151500); [DOI](https://doi.org/10.1073/pnas.2216115120)
- **Beshears, Lee, Milkman, Mislavsky & Wisdom 2021**, *Management Science* [RCT; n = 2,508 Google employees].
  - Incentives paid only for gym visits inside a fixed daily window ("routine") produced **fewer** visits than flexible incentives paid for any visit. This held both during the incentives and after they were removed.
  - Even at matched visit rates, routine-incentivised people declined more afterwards. Equal frequency delivered more rigidly produced weaker habits. — [Beshears et al. 2021, PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC8734590); [DOI](https://doi.org/10.1287/mnsc.2020.3706)

**Verification of the prior report**
- The prior report's "Lally: median 66 days, range 18 to 254" and "missing a day won't undo progress" are **confirmed**.
- Its description of Singh 2024 as "a 2024 meta-analysis found individual ranges of 4 to 335 days" is **slightly overstated**. The range comes from a narrative summary of 4 studies, not from the pooled analysis.
- Buyalskaya ("gym takes months, handwashing weeks") is **confirmed**.
- New and relevant: habitual users respond less to interventions. The time lag after a miss is the strongest negative predictor of return.

### Inferences
- Mizan's copy line ("most habits take two to five months; missing a day won't undo your progress") is supported. The second half should not be stretched to "missing often is fine."
- Buyalskaya's lag finding supports putting effort into the first 1 to 2 days after a miss: welcome back, make-up windows and reserves. It does not support a heavy weekly review.
- Buyalskaya's r = −.48 result supports two things together. Nudges help the target user most, the person who "doesn't move until nudged". Nudges can also be withdrawn once a habit is predictable. Mizan's "graduation" idea (retire the push once the habit is regular) is consistent with this. No study has tested graduation itself.
- Beshears 2021 argues against forcing a single rigid time per habit. An anchor such as "after Asr" plus the whole prayer window is a flexible window, which fits better than a fixed clock minute.

### Gaps
- No study isolates how many misses, or what miss pattern (for example 21 of 28), still allows automaticity to form. Lally only modelled single misses.
- Habit research mostly measures self-reported automaticity (the SRBAI scale). Objective long-term maintenance after an app is withdrawn is rarely measured.

## 2. Reminders vs habit: do reminders create dependence? (Stawarz 2015, Renfree 2016)

### Takeaway
The evidence that app reminders undermine habit formation is real but thin: one small field study plus qualitative work. Reminders reliably increase short-term repetition, and that effect habituates over weeks. A randomized trial found no difference between time-based and routine-based cue plans. So "reminders are bad" is too strong. "Reminders are a scaffold that should hand over to a contextual cue" is the defensible claim.

### Cited Findings
- **Stawarz, Cox & Blandford 2015, CHI** [RCT-style 4-week field study plus a review of 115 habit apps; sample size not confirmed this pass because the full text was blocked (HTTP 403)].
  - Reminders "supported repetition but hindered habit development". Event-based cues (implementation intentions tied to a daily event) increased automaticity. Positive reinforcement in the app had no effect on habit development.
  - Most apps focused on self-tracking and reminders and did not support event-based cues.
  - This wording is abstract-level only. — [ACM DOI](https://doi.org/10.1145/2702123.2702230); [UCL record](https://discovery.ucl.ac.uk/id/eprint/1468224/)
- **Renfree, Harrison, Marshall, Stawarz & Cox 2016**, CHI Extended Abstracts [Qual; interviews with users of the Lift habit app; small sample; extended abstract, not a full paper]. Users' progress was fragile: when they stopped using the app, they tended to drop the behaviour too. The authors call this "dependency." — [Renfree et al. 2016, DOI](https://doi.org/10.1145/2851581.2892495); [Bristol record](https://research-information.bris.ac.uk/en/publications/dont-kick-the-habit-the-role-of-dependency-in-habit-formation-app/)
- **Keller et al. 2021** [RCT; n = 192]. Time-based and routine-based cue planning produced equal gains in automaticity. This tests cue *planning*, not push reminders, but it weakens a strong reading of "clock cues are inferior". — [PubMed](https://pubmed.ncbi.nlm.nih.gov/33405284/)
- **Klasnja et al. 2019 (HeartSteps)** [micro-randomized trial; n = 44, 6 weeks, 5 decision points a day].
  - Averaged over the study, a suggestion raised steps in the next 30 minutes by **14% (35 steps; p = .06, not significant)**. Walking suggestions specifically raised them by 24% (p = .02).
  - The effect was 66% at the start, and the walking effect was 107% at the start. Both **diminished over time**, and the authors attribute this to habituation or burden. — [Klasnja et al. 2019, PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC6401341); [PubMed](https://pubmed.ncbi.nlm.nih.gov/30192907/)
- **Bidargaddi et al. 2018** [micro-randomized trial; about 1,255 users per the prior report]. A push notification raised the chance of in-app self-monitoring in the next 24 hours by about 3.9%. Not re-verified. — [JMIR mHealth 2018](https://mhealth.jmir.org/2018/11/e10123/)
- **Milkman et al. 2021 gym megastudy** [RCT; n = 61,293]. The baseline condition for comparison was "planning, reminders and micro-incentives". Most of the 53 other conditions were layered on top of it, and only 45% significantly beat placebo. — [Milkman et al. 2021, Nature](https://doi.org/10.1038/s41586-021-04128-4)
- **Pinder, Vermeulen, Cowan & Beale 2018**, ACM TOCHI [Rev]. Most digital behaviour change interventions ignore habit theory. The authors propose a "Habit Alteration Model" from dual-process and habit theory. The abstract did not detail reminders. — [Pinder et al. 2018, DOI](https://doi.org/10.1145/3196830)

**Verification of the prior report**
- Stawarz 2015 and Renfree 2016 are **confirmed at abstract level**. The prior report did not flag that Renfree is a small qualitative extended abstract.
- **Correction:** "Activity suggestions raised step counts over the next 30 minutes by 66%" is **overstated**. 66% was the day-1 effect. The study-average effect was 14% and not significant, and n was 44.

### Inferences
- Mizan's plan of reminders plus if-then anchors plus at most 3 digests is consistent with the evidence. The anchor should be the *primary* cue and the push the *backup*.
- Fading pushes for habits that have become predictable is justified by three findings: reminder effects habituate (HeartSteps), habitual users respond less to nudges (Buyalskaya), and dependency risk (Renfree). It is not proven to improve outcomes.
- Medicine reminders are the exception. Their goal is adherence, not automaticity, so they should not fade.

### Gaps
- No RCT directly compares "push reminders that fade" with "push reminders that persist" on long-term automaticity or maintenance after the app is dropped.
- Stawarz 2015's sample size and effect sizes could not be confirmed because full-text access was blocked.

## 3. Implementation intentions (if-then plans)

### Takeaway
Implementation intentions have the strongest and largest evidence base of any mechanism in Mizan. Effects are small to medium and moderated by motivation and by the plan format. If-then setup should be core, not optional.

### Cited Findings
- **Gollwitzer & Sheeran 2006** [MA; 94 independent tests, more than 8,000 participants]. Implementation intentions improved goal attainment with d = 0.65. — [Gollwitzer & Sheeran 2006, DOI](https://doi.org/10.1016/S0065-2601(06)38002-1)
- **Sheeran, Listrom & Gollwitzer 2024**, *European Review of Social Psychology* [MA; 642 independent tests].
  - Effect sizes ranged from d = 0.27 to 0.66 across cognitive, affective and behavioural outcomes.
  - Effects were larger for contingent "if-then" formats, highly motivated participants, and plans that were rehearsed.
  - The exact pooled estimate was not verified. Only the abstract and a secondary summary were available. — [Sheeran et al. 2024](https://informahealthcare.com/doi/full/10.1080/10463283.2024.2334563?src=exp-la); [DOI](https://doi.org/10.1080/10463283.2024.2334563)
- **Keller et al. 2021** [RCT; n = 192]. Repeated enactment of the planned cue-behaviour pairing was the key predictor of automaticity. Cue type (routine vs time) did not matter. — [PubMed](https://pubmed.ncbi.nlm.nih.gov/33405284/)
- **Judah, Gardner & Aunger 2013** [RCT]. Flossing *after* brushing produced stronger automaticity than flossing before. Not re-verified. — [PubMed](https://pubmed.ncbi.nlm.nih.gov/22989272/)
- **Wood & Rünger 2016** [Rev]. Implementation intentions are less able to override strong competing habits, and they depend on goal motivation. Not re-verified. — [Wood & Rünger 2016](https://dornsife.usc.edu/wendy-wood/wp-content/uploads/sites/183/2023/10/wood.runger.2016.pdf)
- **Milkman et al. 2021** [RCT; n = 61,293]. Planning prompts plus reminders plus micro-incentives was the *baseline* condition in the gym megastudy. Several "planning"-labelled add-on conditions (for example "Planning Workouts Encouraged" and "Planning Benefits Explained") were among the tested arms. Their individual effects were not extracted this pass. — [Milkman et al. 2021](https://doi.org/10.1038/s41586-021-04128-4)

**Verification of the prior report**
- The figures "d = .65 across 94 tests" and "642 tests, d = .27 to .66" are **confirmed** at abstract level.
- The motivation and rehearsal moderators are **added** this pass.

### Inferences
- If-then setup earns a place in onboarding. It should produce a literal "After [anchor], I will [floor]" sentence the user confirms, because the contingent format is a moderator.
- The motivation moderator matters for Mizan's target user. If-then plans amplify existing intentions; they do not create them. Anchoring to prayers the user already keeps matters more than anchoring to aspirational prayers.
- "Rehearsal" suggests that showing the plan sentence back to the user occasionally, for example inside the digest, may help. This is untested in apps.

### Gaps
- There is no meta-analytic estimate specific to app-delivered if-then plans for long-term (more than 3 months) habit maintenance.
- The 2024 synthesis's long-term follow-up subset was not extracted.

## 4. Engagement and retention of health and habit apps

### Takeaway
Real-world retention of health and wellbeing apps is very low, with medians of about 3 to 4% at day 15 to 30. Even in studies, roughly 4 in 10 participants drop out. Usage is dominated by seconds-long glances. Sustained engagement is the exception, so Mizan should be designed to deliver value in a glance and to survive lapses.

### Cited Findings
- **Baumel, Muench, Edan & Kane 2019**, *JMIR* [Obs, panel data; 93 Android mental-health apps with at least 10,000 installs].
  - Median daily open rate was 4.0%.
  - Median **15-day retention was 3.9% and 30-day retention 3.3%**.
  - Active users' median daily use was 13 minutes.
  - Limits: Android only, an anonymous commercial panel, and no feature-level data. — [Baumel et al. 2019, PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC6785720); [DOI](https://doi.org/10.2196/14567)
- **Meyerowitz-Katz et al. 2020**, *JMIR* [MA; 17 studies of chronic-disease apps].
  - Pooled dropout was **43% (95% CI 29 to 57)**.
  - Dropout was 49% in observational studies and 40% in RCTs.
  - Heterogeneity was extreme (I² > 99%).
  - Lower attrition was associated with poorer self-rated health, wanting involvement in care, younger age, higher health literacy, and using several intervention channels. — [Meyerowitz-Katz et al. 2020, PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC7556375); [DOI](https://doi.org/10.2196/20283)
- **Gouveia, Karapanos & Hassenzahl 2015 (Habito)**, UbiComp [Obs plus Qual; n = 256 voluntary installers].
  - Use was dominated by "glances": brief sessions of about 5 seconds to check current activity.
  - Users showed a "true lack of interest in historical data".
  - Textual feedback drove further engagement and activity. — [Gouveia et al. 2015, DOI](https://doi.org/10.1145/2750858.2804290); [open PDF](https://core.ac.uk/download/323277176.pdf)
- **Yardley et al. 2016** [Op, expert consensus]. Proposes "effective engagement": enough engagement to achieve the intended outcome, rather than maximal use. Not re-verified. — [Yardley et al. 2016, DOI](https://doi.org/10.1016/j.amepre.2016.06.015)

**Verification of the prior report**
- **Not verified:** "62% of voluntary installers stopped within the first week" (attributed to Gouveia 2015). The abstract and summaries found this pass do not state it. Treat it as unverified until checked against the full paper.
- **Confirmed:** "5-second glances".
- **Added:** Baumel and Meyerowitz-Katz.

### Inferences
- Retention benchmarks for planning a local-only app: most installers will be gone within weeks whatever Mizan does. So the first-week experience and the return-after-lapse experience carry most of the weight.
- Gouveia's "lack of interest in historical data" directly challenges a "data-driven" headline aimed at Mizan's target user. Stats should be a second layer.

### Gaps
- There are no published retention curves for Muslim prayer or habit apps, and none for habit trackers specifically as opposed to mental-health apps.
- No study found compares retention of minimal vs feature-rich habit trackers head to head.

## 5. Self-tracking burden and abandonment: how "data-driven" can Mizan be?

### Takeaway
Self-monitoring works (d ≈ 0.40 on goal attainment), but adherence to logging falls over time, and people abandon tracking because of effort, low usefulness, poor fit with their identity, and discomfort with what the data shows. Lapsing and resuming are normal phases, not failures. Measurement can also reduce enjoyment of the activity being measured. For Mizan, "data-driven" should mean that the app uses data quietly, not that the user does data work.

### Cited Findings
- **Harkin et al. 2016**, *Psychological Bulletin* [MA; 138 studies, n = 19,951].
  - Interventions that promoted progress monitoring improved goal attainment, with d = 0.40 (95% CI 0.32 to 0.48).
  - The frequency of monitoring mediated the effect.
  - Effects were larger when progress was physically recorded or reported publicly.
  - Monitoring a behaviour affected that behaviour more than its outcome. — [Harkin et al. 2016, DOI](https://doi.org/10.1037/bul0000025); [author manuscript](https://eprints.whiterose.ac.uk/id/eprint/87431/); [APA press release](https://www.apa.org/news/press/releases/2015/10/progress-goals)
- **Michie et al. 2009**, *Health Psychology* [MA, meta-regression; 122 evaluations, n = 44,747].
  - Interventions combining self-monitoring with at least one other control-theory technique (specific goal setting, feedback, review of behavioural goals, intention formation) were more effective: 0.42 vs 0.26.
  - Self-monitoring explained the most heterogeneity. — [Michie et al. 2009, PubMed](https://pubmed.ncbi.nlm.nih.gov/19916637/)
- **Epstein, Ping, Fogarty & Munson 2015**, UbiComp [Qual]. The "lived informatics" model describes tracking as deciding, selecting, collecting and reflecting, with **lapsing and resuming as expected phases**. — [Epstein et al. 2015, DOI](https://doi.org/10.1145/2750858.2804250)
- **Epstein et al. 2016**, CHI [Qual; 193 people surveyed, 12 interviewed].
  - The authors identify six reasons people stop tracking, including the cost and effort of tracking and fatigue.
  - Reflection can surface perceived shortcomings and cause discomfort.
  - People tracking health and wellness felt more guilt about stopping than people tracking location. — [Epstein et al. 2016, PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC5428074); [UW news summary](https://www.washington.edu/news/2016/09/08/life-after-fitbit-appealing-to-those-who-feel-guilty-vs-free/)
- **Lazar, Koehler, Tanenbaum & Nguyen 2015**, UbiComp [Qual; participants bought smart devices for a self-chosen goal and were interviewed after 2 months].
  - Devices were abandoned when they did not fit people's self-conception, the data was not seen as useful, or maintenance became unmanageable.
  - Continued users had built routines around the devices and found them useful. — [Lazar et al. 2015, DOI](https://doi.org/10.1145/2750858.2804288); [PDF](https://thatlab.umd.edu/papers/2015_p635-lazar.pdf)
- **Clawson, Pater, Miller, Mynatt & Mamykina 2015**, UbiComp [Qual, content analysis of more than 1,600 Craigslist ads for used health trackers]. The study catalogues motivations and reasons for abandonment. Later work cites it for the idea that tools should support people who no longer want to track. Specific percentages were not retrieved. — [Clawson et al. 2015, DOI](https://doi.org/10.1145/2750858.2807554); [project page](https://ecl.cc.gatech.edu/node/242)
- **Choe, Lee, Lee, Pratt & Kientz 2014**, CHI [Qual; analysis of Quantified Self meetup talks]. Common pitfalls included tracking too many things, not tracking context and triggers, and lacking scientific rigour. Pitfalls are from the prior report and were not re-verified. — [Choe et al. 2014, DOI](https://doi.org/10.1145/2556288.2557372)
- **Etkin 2016**, *Journal of Consumer Research* [Lab; multiple experiments]. Measuring an enjoyable activity (for example counting pages read) increased output but reduced enjoyment and the likelihood of continuing. Not re-verified this pass. — [Etkin 2016](https://marketing.wharton.upenn.edu/wp-content/uploads/2016/10/Etkin-Jordan-11-12-15-Hidden-Cost.pdf)
- **Digital self-monitoring adherence declines over time** [MA and Obs].
  - A 2023 JMIR mHealth paper on weight-loss maintenance reports that self-monitoring rates fell over time. Only 45% of studies showed self-monitoring rates of at least 50% by 6 months.
  - Lower-burden targets such as physical activity, which can be auto-captured, sustained better than eating or weight logs.
  - These figures come from search-snippet text and need full-text confirmation. — [JMIR mHealth 2023](https://mhealth.jmir.org/2023/1/e45057); [Patel, Wakayama & Bennett review background](https://pmc.ncbi.nlm.nih.gov/articles/PMC8900900)

### Inferences
- The minimum self-monitoring that carries Harkin's and Michie's benefit is a one-tap "done" log per item, plus a short periodic **review of goals**. Michie's control-theory combination is effectively the evening review. Heatmaps and deep stats add little for the target user (Gouveia) and add guilt and discomfort risk (Epstein 2016).
- "Data-driven" positioning carries a risk. It recruits tracking enthusiasts, the Quantified Self profile, rather than the stated target of people who need a nudge. A more accurate claim would be "it learns your rhythm" (predictability, graduation) than "it gives you data".
- Lapse and resume being normal (Epstein 2015) supports Mizan's welcome-back and pause features. A "pause tracking" mode that does not count as failure is justified.

### Gaps
- No study quantifies a sustainable number of daily manual logs. The evidence only shows that lower-burden logging lasts longer.
- There is no direct evidence on heatmaps specifically, for or against.

## 6. Streaks, slack and reserves, fresh starts, the "what-the-hell" effect, and flexible vs rigid goals

### Takeaway
How progress is represented matters as much as the progress itself. Showing a broken streak lowers continuation, especially when people blame themselves. Repair options and external attributions weaken that effect. Built-in slack ("emergency reserves") increases persistence after failure, but the tested dose was 2 skips per week, far more slack than Mizan's planned 2 per habit. Range goals (a floor plus a stretch) increase re-engagement. Flexible goals beat rigid ones for habit persistence. Rewarding the *return* after a miss was the best of 54 gym interventions, but it used money.

### Cited Findings
- **Silverman & Barasch 2023**, *Journal of Consumer Research* [Lab; 7 studies, more than 4,000 participants].
  - Showing an intact rather than a broken streak in a log raised subsequent engagement, independent of actual past behaviour.
  - The effect was **stronger when people blamed themselves** for the break, for example vs an app malfunction.
  - It was **weaker when the streak could be repaired**.
  - The prior report's figures (66.23% vs 57.86%) come from an INSEAD summary and were not re-verified. — [Silverman & Barasch 2023, DOI](https://doi.org/10.1093/jcr/ucac029); [INSEAD Knowledge](https://knowledge.insead.edu/marketing/consumer-streaks-are-motivating-key-keeping-them-alive); [CU Boulder summary](https://www.colorado.edu/business/faculty-research/2023/04/19/or-track-how-broken-streaks-affect-consumer-decisions)
- **Sharif & Shu 2021**, *OBHDP* [1 randomized field study plus 4 lab studies; verified from the full text this pass].
  - **Field study design:** 273 participants completed a baseline week and were randomized to 4 conditions; 28 dropped out. There were 4 goal weeks, with a daily step goal of 120% of baseline.
    - Hard: 7 of 7 days.
    - Easy: 5 of 7 days.
    - Reserve-Weekly: 7 of 7 plus **2 emergency skips per week**, not rolling over.
    - Reserve-Monthly: 7 of 7 plus **8 skips across 4 weeks**.
    - Participants applied skips *manually* with an "Apply Emergency Skip" button.
  - **Field study results:**
    - Days on goal: Reserve-Weekly 4.00 days per week and Reserve-Monthly 3.82, vs Easy 3.11 and Hard 2.83. The authors describe this as "up to forty percent more days".
    - Steps: Reserve conditions averaged about 7,750 to 7,980 a day vs about 6,660 to 6,680 for the other conditions.
    - Persistence on the day after a miss: 0.55 for Reserve-Weekly vs 0.37 for Hard.
    - The persistence benefit appeared **only when a reserve was actually applied**. Without one, people persisted like the Hard and Easy groups.
  - **Mechanism:** perceived progress leads to commitment. Lab Studies 2 and 3 (n = 1,206 and 903, online) replicated this. Studies 4a and 4b found reserves help when applied *after* a failure, not before.
  - **Authors' caveats:** the effect held across 4 weeks, but "may become less effective over the course of months". They "expect" that too many reserves would lower the benefit, which is untested. — [Sharif & Shu full text (UCLA Anderson)](https://anderson-review.ucla.edu/wp-content/uploads/2021/03/Sharif-Shu_EmergencyReserveFailure_OBHDP2019.pdf); [DOI](https://doi.org/10.1016/j.obhdp.2019.01.004)
  - A small thesis replication in a diet context (n = 11 in the reserve group) found no significant benefit. It is underpowered and is a caveat only. — [Utrecht student thesis](https://studenttheses.uu.nl/handle/20.500.12932/44466)
- **Scott & Nowlis 2013**, *Journal of Consumer Research* [field study plus lab experiments].
  - People with **high-low range goals** (for example "lose 2 to 4 lb") were more likely to re-engage than those with single-number goals.
  - In a weight-loss programme, range-goal participants re-enrolled at higher rates with equal weight loss.
  - The mechanism is feelings of accomplishment: the low end gives attainability and the high end gives challenge. — [Scott & Nowlis 2013, DOI](https://doi.org/10.1086/670766); [WashU summary](https://source.washu.edu/2013/06/why-is-it-easier-to-lose-24-pounds-rather-than-3-pounds/)
- **Milkman et al. 2021**, *Nature*, gym megastudy [RCT; n = 61,293, 54 four-week programmes; verified from the full text this pass].
  - 45% of interventions significantly increased weekly visits, by 9% to 27%.
  - The top intervention, a **bonus for returning after a missed workout**, produced 0.40 extra visits per week, a 27% increase over placebo and 16% over the planning, reminders and micro-incentives baseline.
  - It was a **monetary micro-reward**: the bonus was worth cents.
  - **Only 8% of interventions produced significant, measurable change after the 4-week programme ended.**
  - Impartial forecasters failed to predict which interventions would work. — [Milkman et al. 2021, DOI](https://doi.org/10.1038/s41586-021-04128-4); [IDEAS record](https://ideas.repec.org/a/nat/nature/v600y2021i7889d10.1038_s41586-021-04128-4.html)
- **Beshears et al. 2021** [RCT; n = 2,508]. Flexible incentives beat routine-window incentives during and after the intervention. — [PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC8734590)
- **Dai, Milkman & Riis 2014**, *Management Science* [Obs plus field data]. Goal-related behaviour (diet searches, gym visits, commitment contracts) rises after temporal landmarks such as a new week, a new month or holidays: the "fresh start effect". — [Dai et al. 2014, DOI](https://doi.org/10.1287/mnsc.2014.1901); [PDF](https://faculty.wharton.upenn.edu/wp-content/uploads/2014/06/Dai_Fresh_Start_2014_Mgmt_Sci.pdf)
- **Koo et al. 2020**: people slack off ahead of upcoming landmarks. **Beshears et al. 2021 (savings)**: fresh-start framing increased savings take-up, n = 8,251. Both are carried from the prior report and were not re-verified. — [Koo et al. 2020](https://anderson-review.ucla.edu/wp-content/uploads/2021/03/Koo-Dai-Mai0Song_TemporalLandmark2020_SSRN-id3621221.pdf); [Beshears et al. 2021, PubMed](https://www.pubmed.gov/34366557/)
- **"What-the-hell" and goal violation.** Dieters who believed their diet was "blown" overate (Polivy & Herman 1985). Violating a rigid self-set goal can leave people worse off than having no goal (Soman & Cheema 2004). Both are cited by the prior report and were not re-verified this pass. — [Polivy & Herman 1985, DOI](https://doi.org/10.1037/0003-066X.40.2.193); [Soman & Cheema 2004, DOI](https://doi.org/10.1086/383423)
- **Industry streak data** [Op; company-reported A/B tests]. Duolingo reports that streak freezes and streak goals improved retention. — [Duolingo blog](https://blog.duolingo.com/how-duolingo-streak-builds-habit)

**Verification of the prior report**
1. **Sharif & Shu ("up to 20% more steps and 40% more days")** is **confirmed as an upper bound**. Three details were missing:
   - The tested dose was **2 skips per week** (or 8 per 4 weeks).
   - Skips were applied manually.
   - The benefit depended on actually applying the reserve.

   The prior report's design (at most 2 reserves, refilled monthly, applied automatically) is a much smaller dose than anything tested, roughly a quarter of the slack. The tested goal was also a 4-week goal, not an open-ended habit.
2. **Milkman's "27%"** is **confirmed**. The prior report omitted that the incentive was monetary and that only 8% of interventions lasted past the programme. A non-monetary "warm welcome back" is an *untested transfer* of that finding.
3. **Silverman & Barasch** is **confirmed**, including the self-blame and repair moderators.

### Inferences
- **Excused, Sick and Travelling states** map directly onto Silverman & Barasch's external-attribution moderator: a break attributed to an outside cause demotivates less. That is a mechanism-level rationale, not a tested feature.
- **Make-up windows** map onto the "repairable" moderator.
- **Reserves:** the dose matters. If Mizan keeps 2 reserves per habit per month on a daily habit, it is testing a far stingier slack than the evidence covers. Two options are closer to the evidence:
  - Weekly slack ("5 to 7 days a week" shown as a floor plus a stretch).
  - Reserves sized to about 2 per week.

  Sharif & Shu's "Easy" (5 of 7) condition underperformed the reserve framing of the same requirement. So the *framing* "every day, with 2 skips" beat "5 of 7". This bears on how "21 of the last 28" is presented. Showing it as a descriptive history is fine. Presenting it as *the goal* resembles the weaker Easy framing.
- **Floors plus opt-in step-ups** resemble Scott & Nowlis's range goals, a floor for attainability plus a stretch for challenge, which raised re-engagement. This supports keeping floors as a core mechanism.
- **Welcome back after a gap** is supported by Buyalskaya's lag finding and the direction of Milkman's top intervention. Without money, its effect size is unknown.
- **Four grace layers** (excused, make-up, reserves, welcome back) are each individually plausible. Exposing four concepts adds cognitive burden; that is an inference, not tested. The engine can keep all four while the UI shows one idea: "this doesn't break your progress".
- **Fresh starts:** Hijri month and Ramadan landmarks are plausible re-entry moments for *lapsed* users (Dai 2014). The prior report's caution against pre-landmark teasers for active users rests on Koo 2020, which was not re-verified.

### Gaps
- There is no evidence on the optimal number of reserves, or on automatic vs manual application.
- No study compares a rolling-window display ("21 of 28") with a consecutive-day streak display on persistence.
- No study tests non-monetary "return bonuses".
- There is no long-run (more than 3 months) test of reserves.

## 7. Rewards, intrinsic motivation, SDT and gamification decay

### Takeaway
Expected, contingent tangible rewards undermine intrinsic motivation for activities people already value. Informational positive feedback enhances it. Gamification has a small to medium short-term behavioural effect that shrinks after the intervention ends. Mizan's red lines (no points, XP or leaderboards; no rewards for worship) are consistent with this evidence, and the evidence does not suggest they cost Mizan much retention.

### Cited Findings
- **Deci, Koestner & Ryan 1999**, *Psychological Bulletin* [MA; 128 experiments].
  - Engagement-contingent, completion-contingent and performance-contingent tangible rewards undermined free-choice intrinsic motivation, with d = −0.40, −0.36 and −0.28.
  - Unexpected tangible rewards did not (d ≈ 0.01).
  - Positive verbal (informational) feedback enhanced it, d = +0.33.
  - The prior report's "symbolic certificates −0.42 vs toys −0.44" was **not re-verified**. — [Deci et al. 1999, DOI](https://doi.org/10.1037/0033-2909.125.6.627); [PDF](https://depts.washington.edu/techdocs/papers/deciExtrinsicRewardsAndIntrinsicMotivation99.pdf)
  - The undermining claim was contested by Cameron & Pierce 1994 [MA], which found few overall detrimental effects. DKR 1999 was partly a response to it. — [Cameron & Pierce 1994, DOI](https://doi.org/10.3102/00346543064003363)
- **Mazéas et al. 2022**, *JMIR* [MA; 16 RCTs, n = 2,407].
  - Gamified physical-activity interventions had g = 0.42 (95% CI 0.14 to 0.69).
  - Against active non-gamified controls the effect was only g = 0.23.
  - At an average of 14 weeks after the intervention ended it was **g = 0.15 (0.07 to 0.23)**. — [Mazéas et al. 2022, DOI](https://doi.org/10.2196/26779)
- **Sailer & Homner 2020** [MA]. Gamification's effect on behavioural learning outcomes was g = 0.25, the smallest of the outcome types. Game fiction and social interaction moderated effects. Carried from the prior report, not re-verified. — [Sailer & Homner 2020, DOI](https://doi.org/10.1007/s10648-019-09498-w)
- **Hamari, Koivisto & Sarsa 2014** [systematic review; 24 empirical studies]. Gamification generally produced positive effects, but they depended on context and users, and several studies suggested novelty effects. — [Hamari et al. 2014, DOI](https://doi.org/10.1109/HICSS.2014.377)
- **Koivisto & Hamari 2019**, *International Journal of Information Management* [systematic review; 819 studies]. Results lean positive, with a "notable" amount of mixed results and poor theoretical coherence. Points, badges and leaderboards in education and health dominate the literature. — [Koivisto & Hamari 2019, IDEAS](https://ideas.repec.org/a/eee/ininma/v45y2019icp191-210.html)
- **Hanus & Fox 2015** [quasi-experiment; one 16-week course]. Badges and leaderboards lowered intrinsic motivation and exam scores over time. Not re-verified. — [Hanus & Fox 2015, DOI](https://doi.org/10.1016/j.compedu.2014.08.019)
- **Peters, Calvo & Ryan 2018**, *Frontiers in Psychology* [Rev]. The METUX framework applies self-determination theory's autonomy, competence and relatedness to technology design at several levels (interface, task, behaviour, life). — [Peters et al. 2018, DOI](https://doi.org/10.3389/fpsyg.2018.00797)
- **Stawarz et al. 2015** [field study]. In-app positive reinforcement did not affect habit automaticity. — [DOI](https://doi.org/10.1145/2702123.2702230)

### Inferences
- Mizan's "quiet acknowledgement plus one true fact" design matches the informational-feedback route (d = +0.33). XP or points would sit on the contingent-reward route (d ≈ −0.3 to −0.4) for activities users already value, especially worship.
- Cutting gamification costs little. The durable gamification effect is about g = 0.15 after it ends, and in-app reinforcement showed no habit benefit. This supports the red lines on evidence as well as ethics.
- Of SDT's three needs, autonomy (opt-in step-ups, self-chosen habits, flexible windows) and competence (floors, informational feedback) are well served by Mizan's design. Relatedness is largely absent by design, because there is no social layer and data stays on device. This is a known gap in Islamic apps too (see section 12).

### Gaps
- No study tests adult religious practice with in-app badges vs informational feedback.
- No gamification meta-analysis isolates habit trackers.

## 8. Nudge efficacy realism (Mertens 2022, Maier 2022, DellaVigna & Linos 2022)

### Takeaway
Realistic nudge effects are small: about 1.4 percentage points (an 8% relative increase) at scale. Published academic estimates are inflated by publication bias. After correcting for bias, the evidence for information-type and assistance-type nudges, which include reminders, is roughly zero on average. Structural nudges (defaults, effort reduction) hold up best. Mizan's "nudge" identity should promise small, compounding gains, not transformation.

### Cited Findings
- **Mertens, Herberz, Hahnel & Brosch 2022**, *PNAS* [MA; more than 200 studies, more than 440 effect sizes, more than 2 million participants per the paper's abstract].
  - Overall d = 0.43 [0.38, 0.48].
  - By category: decision *information* d = 0.25, decision *structure* (defaults, effort, option range) d = 0.58, decision *assistance* (reminders and commitment devices) d = 0.22.
  - The effect sizes are confirmed via Maier et al.'s Table 1. Participant and study counts are recalled from the Mertens abstract and were not re-verified this pass. — [Mertens et al. 2022, DOI](https://doi.org/10.1073/pnas.2107346118); [figures via Maier et al.](https://pmc.ncbi.nlm.nih.gov/articles/PMC9351501)
- **Maier, Bartoš, Stanley, Shanks, Harris & Wagenmakers 2022**, *PNAS* letter [MA re-analysis, robust Bayesian].
  - After adjusting for publication bias:

    | Category | Bias-adjusted effect | Bayes factor (BF01) | Verdict |
    |---|---|---|---|
    | Overall | 0.04 [0.00, 0.14] | 0.95 | |
    | Information | 0.00 | 33.84 | Strong evidence of no effect |
    | Assistance | 0.01 | 9.05 | Evidence of no effect |
    | Structure | 0.12 [0.00, 0.43] | 1.12 | "Undecided" |

  - The authors conclude that "no evidence remains that nudges are effective as tools for behaviour change". — [Maier et al. 2022, PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC9351501); [DOI](https://doi.org/10.1073/pnas.2200300119)
- **Szaszi et al. 2022**, *PNAS* letter [Op]. Nudges may work under some conditions, but effects vary greatly, so large, consistent effects should not be expected. — [Szaszi et al. 2022, PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC9351519)
- **DellaVigna & Linos 2022**, *Econometrica* [MA of all trials; 126 RCTs from two US nudge units, about 23 million people].
  - Average nudge-unit effect was **1.4 percentage points (8.0% relative)**, vs **8.7 percentage points (33.5% relative)** in academic journals.
  - About 70% of the gap is explained by selective publication combined with low power.
  - Forecasters overestimated effects; practitioners were well calibrated. — [DellaVigna & Linos 2022, DOI](https://doi.org/10.3982/ECTA18709); [NBER abstract](https://www.nber.org/papers/w27594)
- **Milkman et al. 2021** [RCT; n = 61,293]. Only 8% of 54 interventions had significant effects after the programme ended, and expert forecasts did not predict the winners. — [DOI](https://doi.org/10.1038/s41586-021-04128-4)

### Inferences
- A reminder is an "assistance" nudge. Its bias-corrected average effect is near zero across domains. Reminders still have direct evidence in specific contexts (medication, sections 9 and 10), but "nudge" alone is not a moat.
- The mechanisms most likely to matter are *structural*. They reduce effort and change defaults:
  - one-tap logging;
  - floors as the default size;
  - anchors that attach to existing routines;
  - a finite Now queue;
  - grace applied by default.
- Marketing should avoid efficacy claims. Effects at scale are small, and forecasters, practitioners excepted, consistently overestimate them.

### Gaps
- Bias-corrected estimates specific to health or habit apps were not found. Maier's estimates pool all domains.

## 9. Notifications: fatigue, batching and just-in-time adaptive interventions (JITAIs)

### Takeaway
Batching notifications about three times a day improved attention, mood and sense of control in a field experiment. Removing them entirely raised anxiety and fear of missing out. The response to prompts fades over weeks. JITAI meta-analyses report medium effects, but on weak (pre-post) designs. Mizan's cap of 3 digests a day is the best-supported part of its notification plan.

### Cited Findings
- **Fitz, Kushlev, Jagannathan, Lewis, Paliwal & Ariely 2019**, *Computers in Human Behavior* [RCT; n = 237, 2 weeks].
  - Notifications batched 3 times a day (9:00, 15:00, 21:00) improved self-reported attention, productivity, mood and sense of control vs normal delivery, and reduced phone unlocks.
  - Hourly batching gave few benefits.
  - No notifications at all increased anxiety and fear of missing out.
  - Outcomes were mostly self-reported. — [Fitz et al. 2019, DOI](https://doi.org/10.1016/j.chb.2019.07.016); [author PDF](https://static1.squarespace.com/static/57a40c19414fb54f51f8095f/t/614a55faa7b89e25f4e48ad1/1632261627146/2019+Fitz+Batching.pdf)
- **Kushlev, Proulx & Dunn 2016**, CHI [RCT, crossover; n = 221, 2 weeks]. Having notifications on, vs off, increased self-reported inattention and hyperactivity symptoms. Not re-verified this pass. — [Kushlev et al. 2016, DOI](https://doi.org/10.1145/2858036.2858359)
- **Pielot, Church & de Oliveira 2014**, MobileHCI [Obs; small sample]. Participants received dozens of notifications a day, about 60 on average. The prior report cites 56 to 64. Not re-verified. — [Pielot et al. 2014](https://ic.unicamp.br/~oliveira/doc/MHCI2014_An-in-situ-study-of-mobile-phone-notifications.pdf)
- **HeartSteps (Klasnja et al. 2019)** [micro-randomized trial; n = 44]. The effect of prompts declined over 6 weeks (see section 2). — [PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC6401341)
- **JITAI meta-analysis 2023**, *Digital Health* [MA; 21 effect sizes, n = 592]. JITAIs had g = 0.77 (95% CI 0.32 to 1.22) on objectively measured behaviour change. **All included studies were pre-post designs**, so this is weak evidence. — [UvA record](https://dare.uva.nl/id/4c8814cc-b448-46e0-87b1-30ef52385731)
- **Hardeman et al. 2019** [systematic review]. JITAIs for physical activity are at "early stages", and evidence on long-term effectiveness is limited. — [Hardeman et al. 2019, DOI](https://doi.org/10.1186/s12966-019-0792-7)
- **Platform opt-in rates.** The prior report cites an industry benchmark: Android opt-in fell from 85% to 67% once runtime permission was required. [Op; not re-verified] — [Batch benchmark](https://batch.com/blog/case-studies/benchmark-notifications-push-crm-mobile)

### Inferences
- Keep the 3-digest cap. It sits close to the one tested batching schedule (3 per day) that improved outcomes. Anchoring digests after prayers rather than at clock times is a reasonable adaptation, but untested.
- A "JITAI" in Mizan's on-device setting would amount to:
  - timing digests by the prayer window;
  - suppressing pushes for habits already done or graduated;
  - preferring the moment just after the anchor.

  Mizan should not claim adaptive efficacy. The JITAI evidence base is weak.
- Respect the decay: a reminder's marginal effect shrinks with exposure, which supports graduation and fading.

### Gaps
- No peer-reviewed data on notification opt-out rates for habit apps was found. Industry benchmarks only.
- No study tests digests anchored to prayer times.

## 10. Medication reminders and adherence

### Takeaway
Text and app reminders roughly double the odds of *self-reported* adherence in short trials. Higher-quality trials show smaller effects, and evidence certainty is low. Simple reminder devices failed in a 53,480-patient RCT. A medicine mode is justified as a reminder and log utility. It should not be marketed as improving adherence, and it should never be gamified.

### Cited Findings
- **Thakkar et al. 2016**, *JAMA Internal Medicine* [MA; 16 RCTs].
  - Text messaging roughly doubled the odds of adherence. This equates to adherence rising from an assumed 50% to 67.8%, i.e. an OR of about 2.11.
  - In the higher-quality sensitivity analysis the OR was 1.67 (1.21 to 2.29). I² was 62%.
  - Trials were short, adherence was mostly self-reported, and there was no post-intervention follow-up. — [Thakkar et al. 2016, DOI](https://doi.org/10.1001/jamainternmed.2015.7667); [ScienceDaily summary](https://sciencedaily.com/releases/2016/02/160201123038.htm); [AJMC summary](https://www.ajmc.com/view/review-of-trials-finds-text-messages-boost-adherence)
- **Armitage, Kassavou & Sutton 2020**, *BMJ Open* [MA; 9 RCTs, 1,159 participants recruited].
  - Medication-adherence **apps** gave a pooled OR for *self-reported* adherence of 2.12 (95% CI 1.64 to 2.75; n = 988 analysed).
  - Behaviour change techniques did not predict effect size.
  - In 5 studies the effect was small and non-significant (per NIHR). — [Armitage et al. 2020, PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC7045248); [NIHR summary](https://evidence.nihr.ac.uk/alert/apps-to-help-patients-take-medication-on-time-need-to-be-evaluated-in-a-consistent-way)
- **Choudhry et al. 2017 (REMIND)** [RCT; n = 53,480]. Three low-cost reminder devices (pill-bottle strip, digital timer cap, pillbox) did not improve objectively measured adherence. Carried from the prior report and consistent with my knowledge of the trial. — [PubMed](https://pubmed.ncbi.nlm.nih.gov/28241271/)
- **Cochrane review CD012675** [MA]. Mobile-phone interventions for cardiovascular medication adherence have low-certainty evidence. Not re-verified. — [Cochrane](https://www.cochrane.org/evidence/CD012675_interventions-delivered-mobile-phone-help-people-adhere-medication-prevent-heart-and-circulatory)

**Verification of the prior report**
- Thakkar's OR of 2.11 is **consistent**: the published 50% to 67.8% conversion implies OR ≈ 2.11. The OR of 1.67 in higher-quality trials is **confirmed**.
- **Added:** Armitage 2020, the app-specific review.

### Inferences
- Medicine is the one domain with direct evidence for reminders. Reminders here should be reliable and persistent, not faded.
- Self-report inflation plus the risk of false "taken" logs supports the prior report's design: Taken, Skipped and Not sure; no streaks; no "perfect day" credit.
- "Critical medicine mode" is defensible. It is also the mechanism with the most liability exposure. Keep it minimal: reminder, log, last-dose time.

### Gaps
- There are no objective-adherence RCTs of standalone, on-device reminder apps without clinician involvement.

## 11. Reflection and evening review (muhasabah)

### Takeaway
Monitoring progress improves goal attainment (d ≈ 0.40). Self-monitoring works best combined with goal review and feedback. That is the evidence-based core of an evening review. Reflection can also surface uncomfortable shortcomings and cause guilt, a known abandonment driver. The review should be short, optional, and framed to repair rather than to judge.

### Cited Findings
- **Harkin et al. 2016** [MA; 138 studies, n = 19,951]. Monitoring improved goal attainment with d = 0.40. Effects were larger when progress was physically recorded. — [DOI](https://doi.org/10.1037/bul0000025)
- **Michie et al. 2009** [MA; 122 evaluations, n = 44,747]. Self-monitoring combined with another control-theory technique, including "review of behavioural goals", gave 0.42 vs 0.26 for other interventions. — [PubMed](https://pubmed.ncbi.nlm.nih.gov/19916637/)
- **Epstein et al. 2016** [Qual; n = 193 surveyed plus 12 interviewed]. Reflection can highlight perceived shortcomings, causing discomfort. Health trackers felt guilt about stopping. — [PMC](https://pmc.ncbi.nlm.nih.gov/articles/PMC5428074)
- **Self-compassion and self-forgiveness after failure** [Lab and Obs]. Self-compassion after failure increased effort to improve (Breines & Chen 2012). Students who forgave themselves for procrastinating procrastinated less later (Wohl et al. 2010). Carried from the prior report, not re-verified. — [Breines & Chen 2012, DOI](https://doi.org/10.1177/0146167212445599); [Wohl et al. 2010, DOI](https://doi.org/10.1016/j.paid.2010.01.029)

### Inferences
- The muhasabah is the evidence-backed place to combine Michie's control-theory pieces: today's log (self-monitoring), the plan for tomorrow (goal review and intention), and one line of informational feedback. It is not where stats should live in full.
- Keep it to about one screen and make it skippable without penalty. The risks it carries are burden and guilt (Epstein), and Mizan's target user is the person most exposed to both.
- Including "blessings" alongside "lapses to return from" is consistent with the repair and self-compassion framing. Gratitude-specific effects were not verified this pass.

### Gaps
- No study evaluates a nightly structured review in a habit app against plain logging.
- No research was found on muhasabah-style practice and behaviour maintenance.

## 12. Religious practice, motivation and apps

### Takeaway
There is almost no outcome research on Muslim prayer or habit apps; what exists is qualitative or design work. The broader psychology of religion indicates two things. Religiousness correlates with self-control and self-monitoring. Guilt-driven ("introjected") religious motivation is associated with worse wellbeing than identified, valued motivation. Both support Mizan's no-shame and no-reward-for-worship lines.

### Cited Findings
- **Kabir, Kabir & Islam 2024**, arXiv preprint, not peer-reviewed [Qual; a review of 11 popular Islamic lifestyle apps through SDT and technology-as-experience, plus interviews with 10 devoted Muslim app users].
  - Most apps lack features supporting autonomy, competence and relatedness.
  - Users want guided learning, community and scholar consultation, and personalised reminders. — [Kabir et al. 2024](https://arxiv.org/abs/2402.02061)
- **Wyche et al. (Sun Dial)** [Qual; small field deployment]. A Georgia Tech prayer-time app used a sun-position visual rather than text. Users valued that sun-tracking matches the religious way of reckoning prayer times. Users reported a sense of belonging to a larger community. — [Sun Dial paper](https://homes.cs.washington.edu/~shwetak/papers/ubicomp07_isl.pdf); [ScienceDaily](https://sciencedaily.com/releases/2009/04/090406072917.htm)
- **Ryan, Rigby & King 1993**, *JPSP* [Obs; multiple survey samples].
  - *Identified* religious motivation (valued, autonomous) was associated with better mental health.
  - *Introjected* motivation (guilt, approval-seeking) was associated with anxiety, depression and lower self-esteem.
  - These findings are recalled from the abstract and were not re-verified this pass. — [Ryan et al. 1993, DOI](https://doi.org/10.1037/0022-3514.65.3.586)
- **McCullough & Willoughby 2009**, *Psychological Bulletin* [Rev]. Religiousness is associated with higher self-control. Religion may promote self-monitoring and self-regulatory strength. Recalled; not re-verified this pass. — [McCullough & Willoughby 2009, DOI](https://doi.org/10.1037/a0014213)
- **Allport & Ross 1967** [Obs]. Introduced intrinsic vs extrinsic religious orientation. — [Allport & Ross 1967, DOI](https://doi.org/10.1037/h0021212)
- **IJHCI 2025 paper on Islamic apps** [Qual or design]. Cited by the prior report as accepting reflective, spiritually aligned streaks and badges and recommending scholarly validation. **Not re-verified** this pass. — [IJHCI 2025](https://www.tandfonline.com/doi/full/10.1080/10447318.2025.2595545)

### Inferences
- Shame copy and streak-loss pressure on worship would push motivation toward introjection, which Ryan et al. associate with worse wellbeing. This is an evidence-aligned reason for red lines 5 and 6, beyond ethics.
- Prayer anchors are plausibly strong cues. They are frequent, time-windowed and context-stable, and for practising users they are performed with existing self-regulatory support (McCullough & Willoughby). No study tests prayer as a habit anchor.
- Kabir et al. suggest Islamic apps under-serve relatedness. Mizan's no-social, on-device stance leaves this unmet. If anything is layered later, invitational, non-metric sharing is the evidence-aligned form.

### Gaps
- No RCT, retention study or engagement-log study of Muslim prayer, Quran or habit apps was found.
- No study tests whether badges or streaks on worship change motivation quality in adult Muslims.
- The QMUL news item on Kabir et al. (December 2025) returned HTTP 403, so the publication status of a peer-reviewed version is unknown.

## 13. Synthesis: which Mizan mechanisms help, which add burden, and the minimum effective set

### Takeaway
The best-evidenced mechanisms are the cheap, structural ones:
- if-then anchors;
- small floors (range goals);
- one-tap logging;
- batched, capped reminders;
- slack and a warm return after a miss.

The weakest-evidenced, highest-burden mechanisms are deep stats and heatmaps, multi-step reviews, and multiple exposed grace concepts. These suit a second layer. The minimum effective set is smaller than Mizan's current depth. Most of the depth can stay in the engine and be layered in the UI rather than cut.

### Cited Findings
These are drawn from sections 1 to 12, strongest first.
- If-then plans: d = 0.65 across 94 tests, and d = 0.27 to 0.66 across 642 tests [MA]. — [Gollwitzer & Sheeran 2006](https://doi.org/10.1016/S0065-2601(06)38002-1); [Sheeran et al. 2024](https://doi.org/10.1080/10463283.2024.2334563)
- Self-monitoring: d = 0.40 [MA]. Monitoring plus goal review gives 0.42 vs 0.26 [MA]. — [Harkin et al. 2016](https://doi.org/10.1037/bul0000025); [Michie et al. 2009](https://pubmed.ncbi.nlm.nih.gov/19916637/)
- Emergency reserves raised persistence over 4 weeks at a dose of 2 skips per week [RCT plus Lab]. — [Sharif & Shu 2021](https://doi.org/10.1016/j.obhdp.2019.01.004)
- Broken-streak displays demotivate, more so with self-blame and less so with repair [Lab, 7 studies, n > 4,000]. — [Silverman & Barasch 2023](https://doi.org/10.1093/jcr/ucac029)
- Range goals raise re-engagement [Lab plus field]. — [Scott & Nowlis 2013](https://doi.org/10.1086/670766)
- Batching notifications 3 times a day improved wellbeing [RCT, n = 237]. — [Fitz et al. 2019](https://doi.org/10.1016/j.chb.2019.07.016)
- Rewarding the return after a miss was the top of 54 interventions, but it was monetary and short-lived [RCT, n = 61,293]. — [Milkman et al. 2021](https://doi.org/10.1038/s41586-021-04128-4)
- Reminder effects habituate [micro-randomized trial, n = 44]. Reminders may hinder automaticity [field study, small]. Dependency appears [Qual]. — [Klasnja et al. 2019](https://pmc.ncbi.nlm.nih.gov/articles/PMC6401341); [Stawarz et al. 2015](https://doi.org/10.1145/2702123.2702230); [Renfree et al. 2016](https://doi.org/10.1145/2851581.2892495)
- Gamification effects fall to g = 0.15 after the intervention ends [MA]. — [Mazéas et al. 2022](https://doi.org/10.2196/26779)
- Bias-corrected reminder and information nudges are about 0 on average [MA re-analysis]. Nudge-unit effects average 1.4 percentage points [all trials]. — [Maier et al. 2022](https://pmc.ncbi.nlm.nih.gov/articles/PMC9351501); [DellaVigna & Linos 2022](https://doi.org/10.3982/ECTA18709)
- Users glance for about 5 seconds and show little interest in historical data [Obs, n = 256]. Tracking burden and guilt drive abandonment [Qual]. — [Gouveia et al. 2015](https://doi.org/10.1145/2750858.2804290); [Epstein et al. 2016](https://pmc.ncbi.nlm.nih.gov/articles/PMC5428074)
- Less habitual people respond more to nudges [Obs plus RCT]. Time since the last visit is the strongest negative predictor [Obs]. — [Buyalskaya et al. 2023](https://pmc.ncbi.nlm.nih.gov/articles/PMC10151500)
- Medication reminders roughly double the odds of self-reported adherence, with low certainty [MA]. — [Thakkar et al. 2016](https://doi.org/10.1001/jamainternmed.2015.7667); [Armitage et al. 2020](https://pmc.ncbi.nlm.nih.gov/articles/PMC7045248)

### Inferences
This section is interpretation, not evidence. Each verdict cites its basis.

| Mechanism | Evidence strength | Helps or burdens | Verdict |
|---|---|---|---|
| If-then habit setup (anchor) | Strong (MA, 642 tests) | Helps; one-time setup cost | **Keep, core.** Use the literal if-then sentence; offer anchors the user already keeps. |
| Floors (minimum version) | Moderate (range goals; early repetitions; plan enactment) | Helps; low burden | **Keep, core.** Present as floor plus optional stretch (a range goal). |
| One-tap logging | Moderate (monitoring d = 0.40; structural nudges hold up best) | Helps; minimal burden | **Keep, core.** |
| Reminders, at most 3 digests a day | Moderate for batching; weak or mixed for reminders building habit | Helps short-term; fades; dependency risk | **Keep, capped.** Make the anchor primary and the push backup; fade or graduate when predictable. |
| Critical medicine mode | Moderate, low certainty (self-report) | Helps adherence logging; liability | **Keep, minimal.** Persistent reminders, no game elements, no adherence claims. |
| Rolling consistency ("21 of 28") | Indirect (avoids broken-streak display) | Probably helps; low burden | **Keep as display.** Do not frame it as the goal (Sharif & Shu's "Easy" framing underperformed). |
| Excused, Sick and Travelling states | Indirect (external attribution reduces demotivation) | Helps; low burden if one tap | **Keep.** |
| Make-up windows | Indirect (repairability moderator) | Helps | **Keep** for worship where the fiqh allows. |
| Reserves (2 per habit) | Moderate, but at about 4 times the dose (2 per week) | Helps; untested at Mizan's dose | **Keep, but resize** toward weekly slack, or merge with floors. Flag as untested. |
| Welcome back after a gap | Indirect (lag predictor; monetary return bonus) | Likely helps; no burden | **Keep, core.** It costs nothing. |
| Four grace concepts exposed in the UI | None on the combination | Adds conceptual burden | **Layer.** The engine keeps all four; the UI shows one idea: "this doesn't break your progress". |
| Milestone paths with opt-in step-ups | Weak to moderate (goal gradient; autonomy); no step-up rule tested | Neutral to helpful; adds setup | **Layer.** Opt-in after consistency; not in onboarding. |
| Evening review (muhasabah) | Moderate for monitoring plus goal review; guilt risk | Helps if short; burden if long | **Keep short and skippable;** about one screen. |
| Stats and heatmaps | Weak for the target user (lack of interest in history; guilt) | Burden or neutral | **Layer as second level.** Not the headline; not "data-driven" marketing. |
| Points, XP, leaderboards (excluded) | Fades (g = 0.15); undermining risk | Not needed | **Stay cut.** The evidence agrees with the red lines. |

**Minimum effective set.** This is an inference: no study tests it as a package.
1. The user chooses 1 to 3 habits.
2. Each habit gets an if-then anchor sentence and a floor-plus-stretch size.
3. Logging is one tap.
4. Pushes go in at most 3 anchored digests and fade when a habit is predictable. Medicine pushes never fade.
5. A miss never shows as "broken". Excused or skip states, slack and a warm next-day return are applied by default.
6. An optional short evening review.

Everything else, including paths, step-ups, heatmaps, detailed stats and the full grace vocabulary, can be a second layer the user opens. Nothing in the evidence argues for deleting these features. The evidence argues against putting them in front of a user who "doesn't move until nudged".

**On the "data-driven" positioning:** the evidence supports "data-*informed*". The app learns predictability to fade nudges and shows one true fact. It does not support "data-*heavy*" (dashboards as the value proposition) for this audience.

### Gaps
- No study tests any multi-mechanism habit-app package like Mizan's against a minimal version.
- Mizan is local-only, so it cannot run A/B tests. Validating any of the above requires opt-in diary studies or beta cohorts. The prior report also recommended this.
- Muslim-specific evidence is essentially absent. Every mechanism verdict here transfers evidence from secular, mostly Western, samples.
