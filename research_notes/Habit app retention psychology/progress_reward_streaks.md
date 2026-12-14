# Progress, Reward, Streak and Gamification Mechanics for Year-Round Engagement (Mizan)

Evidence grades used throughout: **[Strong]** = multiple well-powered studies or field data, robust; **[Moderate]** = peer-reviewed, a few studies or a single good field study, not independently replicated at scale; **[Weak]** = small, lab-only, or secondary summaries; **[Failed replication]** = meta-analytic or replication evidence against the original claim; **[Industry]** = company blog, talk or anecdote, not peer-reviewed (often correlational or selected A/B wins). Current as of Dec 2026. Each section ends with a "Mizan mapping" sub-heading.

---

## 1. Variable/intermittent rewards and reward prediction error: what is healthy vs slot-machine-like?

### Takeaway
Dopamine tracks *surprise* (reward prediction error), not reward itself, so a fixed, identical "done!" animation loses its punch once it is predictable. Variable-ratio schedules drive persistent responding (the slot-machine principle). The healthy version varies the *content and meaning* of feedback tied to real accomplishments. The unhealthy version varies the *magnitude of a currency or prize*.

### Cited Findings
- **[Strong]** Midbrain dopamine neurons fire to unexpected rewards. They stop responding once a reward is fully predicted by a cue, and their activity dips when an expected reward is omitted. This is the reward-prediction-error signal — [Schultz, Dayan & Montague 1997, *Science*](https://doi.org/10.1126/science.275.5306.1593)
- **[Strong]** Dopamine neurons also code reward *uncertainty*: a sustained activation is largest when reward probability is 0.5, i.e. maximal uncertainty — [Fiorillo, Tobler & Schultz 2003, *Science*](https://doi.org/10.1126/science.1077349)
- **[Strong, classic animal work]** Variable-ratio schedules produce high, steady response rates and the greatest resistance to extinction of the basic schedules. This is the operant basis usually cited for slot machines — [Reinforcement schedules overview (secondary)](https://en.wikipedia.org/wiki/Reinforcement)
- **[Moderate]** "Motivating-uncertainty effect": people invested more effort, time and money for an uncertain reward (50% $1 / 50% $2) than for a certain $2. In one study more participants finished drinking 1.4 L of water in 2 minutes for the coin-flip reward. The effect appears **only when attention is on the process** of pursuit, not on the reward outcome. Mechanism: resolving the unknown is pleasurable and makes the task feel "more like a game and less like work" — [Shen, Fishbach & Hsee 2015, *JCR* (Chicago Booth Review)](https://www.chicagobooth.edu/review/uncertainty-can-improve-motivation); [IDEAS record](https://ideas.repec.org/a/oup/jconrs/doi10.1086-679418.html)
- **[Moderate]** Follow-up (Shen, Hsee & Talloen): people offered uncertain rewards that were *resolved immediately* chose to practise about twice as much as those offered certain rewards or uncertain rewards resolved later — [Chicago Booth Review coverage](https://www.chicagobooth.edu/review/how-offering-random-rewards-can-shape-customer-behavior)
- **[Industry framework, not empirically validated as a model]** Nir Eyal's "Hooked" model runs trigger → action → variable reward → investment. It names three variable-reward types: "tribe" (social), "hunt" (resources or information) and "self" (mastery or completion) — [Nir Eyal](https://www.nirandfar.com). I found no peer-reviewed test of the model as a whole. Its evidence base is the operant and dopamine literature above plus case studies.

### Inferences
- RPE implies that a single canned celebration after every swipe on the Now screen habituates fast, because it is perfectly predicted by the swipe. Some variation is needed just to keep the moment perceptible.
- Shen et al. show that uncertainty helps when the user is focused on the *process* and when uncertainty resolves *immediately*. A swipe-to-reveal moment fits both conditions, so a short reveal of *which* meaningful fact or recognition appears is a legitimate use of uncertainty.
- Healthy vs slot-machine-like is a distinction about *what* varies:
  - **Healthy:** the action is always credited deterministically. What varies is informative content (a progress fact, a sub-milestone tick, a seasonal note, a personal record). Surprises are triggered by *real thresholds*, so they double as feedback.
  - **Slot-machine-like:** random magnitudes of points or currency, mystery boxes or spin wheels, near-miss animations, rewards that can be "chased" by doing more of the logging action, or anything purchasable.
- Of Eyal's types, "self" rewards (mastery, completion) fit a local-only, account-free app. "Tribe" rewards need social infrastructure Mizan deliberately lacks.

### Gaps
- I found no controlled study comparing varied vs fixed *completion feedback* (as opposed to monetary rewards) in habit apps.
- I found no peer-reviewed evaluation of the Hooked model's full loop. The critiques I know of concern ethics and compulsive use, which is out of scope here.
- The Shen et al. studies are short lab tasks. Long-run (months) habituation to uncertain rewards is untested.

### Mizan mapping
**Now screen reward moment:** DO credit every swipe deterministically. Then reveal one item from a large, rotating pool of *true* micro-insights, for example "40th on-time Fajr since Ramadan", "sub-milestone 3/5 of Juz 12 done" or "first Monday fast this month". Reserve rare, unannounced, bigger moments for real thresholds such as a personal best or a path rung. DON'T use random point amounts, loot or mystery boxes, spin wheels, near-miss visuals, or rewards that scale with how many items you log.

---

## 2. Goal-gradient effect and endowed progress effect: replication status and ladder design

### Takeaway
People speed up as a goal gets closer, and an *illusory or endowed head start* increases completion. The goal-gradient effect is a solid, field-tested finding. The endowed-progress effect is well cited but has not been independently replicated at scale. Motivation can also sag in the *middle* of long goals. So ladders should be short-rung, show a visible finish line, and be seeded with *credible* progress.

### Cited Findings
- **[Strong original field evidence; Moderate as to independent replication]** In a real café reward programme, customers bought coffee more often the closer they were to a free coffee. A "goal distance model" fits this: effort depends on the *proportion* of original distance remaining. A 12-stamp card with 2 bonus stamps pre-filled ("illusionary goal progress") produced purchase acceleration compared with an equivalent 10-stamp card — [Kivetz, Urminsky & Zheng 2006, *JMR*](https://business.columbia.edu/faculty/research/goal-gradient-hypothesis-resurrected-purchase-acceleration-illusionary-goal); [PDF](https://business.columbia.edu/sites/default/files-efs/pubfiles/1200/goalgradient.pdf)
- **[Moderate]** Endowed progress (car-wash field experiment): one card needed 8 stamps; the other needed 10 stamps but came with 2 free stamps. The endowed card raised completion and shortened completion time. The widely reported completion rates are about 34% vs 19%. The effect depended on perceived task completion, not on avoiding "wasting" the gift. **Moderators:** the reason given for the endowment, and the currency in which progress is recorded — [Nunes & Drèze 2006, *JCR*](https://msbfile03.usc.edu/digitalmeasures/jnunes/intellcont/Endowed%20Progress%20Effect-1.pdf); [IDEAS abstract](https://ideas.repec.org/a/oup/jconrs/v32y2006i4p504-512.html)
- **[Moderate]** Motivation is not always monotonic. "Stuck in the middle": motivation is higher near the start and near the end, and dips around halfway (a U-shape), because the reference point switches from the start state to the end state — [Bonezzi, Brendl & De Angelis 2011, *Psychological Science*](https://pubmed.ncbi.nlm.nih.gov/21474842/)
- **Replication status:** my searches found no preregistered, large-scale direct replication (successful or failed) of the endowed-progress effect, and none of the goal-gradient field result — [search of endowed-progress literature returned only the original and practitioner summaries](https://ideas.repec.org/a/oup/jconrs/v32y2006i4p504-512.html). Both effects are cited widely as established, for example in [Wikipedia "Goal pursuit"](https://en.wikipedia.org/wiki/Goal_pursuit).

### Inferences
- The goal-distance model is proportional. A rung that is 3/5 done feels much closer than one that is 30/50 done, so **short rungs** produce more frequent "near the goal" acceleration.
- Endowed progress needs a *credible reason*, per the Nunes & Drèze moderator. In Mizan the honest version is crediting real prior behaviour, for example importing the last 7 days of history when a user starts a path. A fake "2 free steps" would be a gimmick.
- The middle slump argues for breaking long arcs such as a khatma (30 juz) into chunks. Each chunk should have its own start and finish, so the user is never far from *some* finish line.
- Post-reward behaviour: once a goal is reached the gradient resets. The next rung should already be visible, and ideally slightly pre-started, at the moment of completion.

### Gaps
- No independent high-powered replication of endowed progress was found. Treat effect sizes as uncertain.
- No study found on goal-gradient effects inside *nested* milestone ladders (sub-milestones within milestones) specifically.
- Bonezzi et al.'s effect sizes were not retrievable in this session.

### Mizan mapping
**Habit paths and sub-milestones:** DO design rungs that can be finished in days to about 2 weeks. Show "proportion remaining" with a clear finish line. Seed a new path with the user's *actual* recent history ("you've already done 3 of 7 days"). Split long arcs (juz → khatma, months of gym visits) so no rung sits in a long "middle". Reveal the next rung at the moment a rung completes. DON'T use open-ended XP bars with no finish line, fake unexplained head starts, or rungs so long that users live in the middle slump.

---

## 3. Small-area hypothesis and progress framing (to-date vs to-go): which framing when

### Takeaway
Early in a goal, show what's done (to-date). Near the end, show what's left (to-go). For people who are already committed, "to-go" framing works better; for uncertain or new commitments, "to-date" works better. Beware that celebrating progress can *license* stopping.

### Cited Findings
- **[Moderate]** Small-area hypothesis: at the beginning of goal pursuit, attention to accumulated progress increases adherence more than attention to remaining progress. Near the end of pursuit the reverse holds. Mechanism: focusing on whichever area is *smaller* makes each action feel like a larger proportional step. Tested with loyalty-card field experiments — [Koo & Fishbach 2012, *JCR*](https://ideas.repec.org/a/oup/jconrs/doi10.1086-663827.html)
- **[Moderate]** Commitment moderates framing. Emphasising to-date accomplishments increases adherence when commitment is uncertain; emphasising to-go increases adherence when commitment is certain — [Koo & Fishbach 2008, *JPSP*](https://doi.org/10.1037/0022-3514.94.2.183); [UCSD summary](https://psychiatry.ucsd.edu/research/programs-centers/instep/tools-resource/definitions/team-processes/action-phase/goal-progress.html)
- **[Moderate]** Goals as excuses: perceived progress on a goal can "liberate" people to pursue *inconsistent* goals (disengagement or licensing). The direction depends on whether people interpret their action as *progress* (which licenses a break) or as *commitment* (which encourages more) — [Fishbach & Dhar 2005, *JCR*](https://ideas.repec.org/a/oup/jconrs/v32y2005i3p370-377.html)
- **[Strong, meta-analysis]** Interventions that increase progress monitoring promote goal attainment. Effects were larger when progress was physically recorded or made public — [Harkin et al. 2016, *Psychological Bulletin*](https://doi.org/10.1037/bul0000025)

### Inferences
- Framing should be *dynamic*, not static. A rung or season card can count up ("done so far") until about the halfway point, then flip to counting down ("4 left").
- Long-time, highly committed users (e.g. 5 daily prayers) respond to to-go framing ("2 prayers left today"). New or wavering habits respond to to-date framing ("you've walked 3 times this week").
- The licensing risk is highest for big "X% complete!" celebrations mid-goal. Copy that frames completion as *identity or commitment* ("you're keeping your Fajr") rather than "enough done" reduces the licensing interpretation, per Fishbach & Dhar's progress-vs-commitment distinction.
- Harkin et al. support having a stats surface at all: monitoring itself helps. But this is the record-keeping benefit, not a gamification benefit.

### Gaps
- No study found that tests the to-date/to-go switch point precisely. "About halfway" is an inference from the small-area logic.
- No habit-app-specific test of licensing from progress celebrations was found.

### Mizan mapping
**Path cards, stats views, widgets:** DO show to-date counts in the early part of a rung or season and switch to to-go near the end. Use to-go for entrenched daily anchors ("2 left today") and to-date for new habits. Use commitment-framed celebration copy. DON'T keep static "75% complete" banners that invite stopping, or big mid-goal celebrations framed as "you've done enough".

---

## 4. Fresh start effect and temporal landmarks: implications for weekly/monthly/Hijri resets

### Takeaway
Temporal landmarks (new week, month, year, birthdays, holidays) reliably coincide with spikes in goal initiation, and fresh-start *framing* has worked in at least one field RCT. However, *anticipating* an upcoming landmark makes people slack off on ongoing goals. Use landmarks to restart lapsed users, and don't reset or advertise resets to people who are mid-run.

### Cited Findings
- **[Moderate-Strong, archival field data]** Google searches for "diet", gym visits, and commitment-contract creation all rise after temporal landmarks: a new week, month, year or semester, birthdays and holidays. Proposed mechanism: landmarks relegate past imperfections to a previous "self" or period and prompt big-picture thinking — [Dai, Milkman & Riis 2014, *Management Science*](https://faculty.wharton.upenn.edu/wp-content/uploads/2014/06/Dai_Fresh_Start_2014_Mgmt_Sci.pdf)
- **[Moderate]** Landmarks spur goal initiation specifically when they are *framed* as new beginnings. The same date can be presented as a fresh start or as an ordinary date — [Dai, Milkman & Riis 2015, *Psychological Science*](https://doi.org/10.1177/0956797615605818)
- **[Moderate, field RCT]** Retirement-savings mailing (N = 8,251 employees): framing a future savings increase as starting after a fresh-start date (e.g. a birthday) increased take-up of the future increase. It did not reduce immediate increases. One summary reports roughly 25% more effect than other mailings. Described as the first experimental field demonstration of fresh-start framing — [Beshears, Dai, Milkman & Benartzi 2021, *OBHDP*](https://www.pubmed.gov/34366557/); [UCLA Anderson brief](https://anderson-review.ucla.edu/fresh-start-framing-boosts-retirement-plan-participation/)
- **[Moderate, counter-effect]** Anticipated landmarks undermine ongoing goals: people reduce effort in anticipation of an upcoming temporal landmark ("intrapersonal loafing") — [Koo, Dai, Mai & Song 2020, *OBHDP*](https://anderson-review.ucla.edu/wp-content/uploads/2021/03/Koo-Dai-Mai0Song_TemporalLandmark2020_SSRN-id3621221.pdf); [UCLA brief](https://www.anderson-review.ucla.edu/fresh-start)
- **Replication status:** I found no independent preregistered replication of the 2014 archival findings, and no failed replication either — [search result set](https://anderson-review.ucla.edu/wp-content/uploads/2021/03/Dai-Milkman-Riis_FreshStartEffect_2014_Mgmt_Sci.pdf).

### Inferences
- The Hijri calendar supplies culturally meaningful landmarks every week (Jumu'ah, Mon/Thu), every month (new moon, Ayyam al-Beed) and every year (Ramadan, Dhul Hijjah, the Hijri new year). That is a denser and more *meaningful* landmark set than the Gregorian one, and the 2015 framing result suggests meaningfulness matters.
- Fresh-start messaging is most valuable for **lapsed** users, giving them permission to restart without facing a broken record.
- The Koo et al. counter-effect means landmark resets should not be *pre-announced* to users who are mid-run. Something like "Ramadan is in 3 weeks — reset then" invites postponement.
- Landmarks should *add* (open a new chapter or season track) rather than *wipe* ongoing streaks or path progress for active users.

### Gaps
- No study found on Islamic or Hijri landmarks as fresh-start triggers. The applicability is inferred.
- Effect sizes from the 2014 archival studies were not retrieved in this session.

### Mizan mapping
**Hijri seasons, notifications, Now screen:** DO use landmark moments (start of a Hijri month, Jumu'ah, first night of Ramadan, 1 Dhul Hijjah) to show a "new chapter" card with a re-commitment offer, especially to lapsed users, and clear the visible "missed" history from the default view. Keep active paths continuous across landmarks. DON'T reset active users' streaks or paths at landmarks, and don't send "restart at X" messages weeks ahead to people who are mid-run.

---

## 5. Zeigarnik effect / open loops: replication status

### Takeaway
The popular claim that unfinished tasks are *remembered* better (Zeigarnik) failed a 2025 meta-analysis. The tendency to *resume* interrupted tasks (Ovsiankina) held up. Design for resumption, not for nagging open loops.

### Cited Findings
- **[Failed replication — memory effect]** Ghibellini & Meier (Univ. of Bern) meta-analysed interrupted-task recall and resumption. They found "no memory advantage for unfinished tasks" but a general tendency to resume interrupted tasks. They conclude Ovsiankina's resumption effect is a general tendency, while the Zeigarnik effect "lacks universal validity". They suggest it may depend on situational factors (experimenter authority, task demands, involvement) that were more common in older studies — [Ghibellini & Meier 2025, *Humanities & Social Sciences Communications* 12, DOI 10.1057/s41599-025-05000-w](https://ideas.repec.org/a/pal/palcom/v12y2025i1d10.1057_s41599-025-05000-w.html); [author PDF](https://www.kog.psy.unibe.ch/e48276/e1785865/s41599-025-05000-w1_ger.pdf)
- **[Weak — secondary]** One summary states the analysis covered 59 publications — [Wikipedia, Zeigarnik effect](https://en.wikipedia.org/wiki/Zeigarnik_effect)
- **[Moderate]** A 2026 meta-analysis links unfinished work tasks to work-related thoughts during off-job time, with stronger associations between persons (ρ = .382) than within persons (ρ = .247). Open loops are associated with intrusive rumination — [Univ. of Groningen record](https://research.rug.nl/en/publications/unfinished-work-tasks-and-work-related-thoughts-during-off-job-ti/)

### Inferences
- "Leave the ring unclosed so they remember to come back" is not supported as a memory mechanism. The resumption tendency *is* supported, so making it frictionless to pick up where you left off is evidence-aligned.
- Many unresolved items may contribute to rumination or stress, which matters for an app meant to feel calm. Visible open items should be bounded and easy to close or skip.

### Gaps
- Pooled effect sizes and CIs from the 2025 meta-analysis could not be retrieved (paywall/redirect). The number of studies is from a secondary source.
- No app-context studies of Ovsiankina-style resumption prompts were found.

### Mizan mapping
**Now screen, paths, widgets:** DO save partial progress (e.g. read 3 of 5 pages) and surface "resume at page 4" as the next card or widget state. Keep the number of open items visible at once small, and allow explicit "skip/close for today". DON'T engineer artificial cliffhangers or permanently half-filled rings to create pull, or pile up unresolved "overdue" items.

---

## 6. Streak psychology: loss aversion, Duolingo data, broken-streak dropout, and grace mechanics

### Takeaway
Streaks motivate because they become a goal in themselves and their loss looms large. The flip side is that a *salient* broken streak measurably reduces persistence, especially when people blame themselves. Pre-defined, limited slack ("emergency reserves"), repair options, and rewarding the *return after a miss* are the best-supported counter-measures.

### Cited Findings
- **[Strong theory; Moderate magnitude debate]** Loss aversion: losses loom larger than equivalent gains — [Kahneman & Tversky 1979, *Econometrica*](https://doi.org/10.2307/1914185). A 2024 meta-analysis estimates the mean loss-aversion coefficient at about 1.96 (95% probability between about 1.82 and 2.10) — [Brown, Imai, Vieider & Camerer 2024, *JEL*](https://doi.org/10.1257/jel.20221698). Its generality is contested, and many effects attributed to loss aversion may have other explanations — [Gal & Rucker 2018, *JCP*](https://doi.org/10.1002/jcpy.1047)
- **[Moderate]** Silverman & Barasch (*JCR* 2023; 7 experiments, >4,000 participants; streak = behaviour repeated ≥3 consecutive times):
  - With identical behaviour, an intact streak *highlighted in the log* increased continuation: 66.23% vs 57.86% chose another strength exercise when the streak was intact vs broken.
  - Highlighting a broken streak reduced persistence (language-app study). The effect was stronger when people felt personally responsible than when the break was blamed on an external cause (e.g. app malfunction).
  - Offering a chance to repair the streak reduced the effect.
  - Mechanism: the streak becomes a goal in itself, and breaking it disrupts the sense of momentum and self-efficacy.
  - Authors' recommendations: don't highlight or notify broken streaks, consider weekly or broader units, offer repair.
  - Sources: [INSEAD Knowledge](https://knowledge.insead.edu/marketing/consumer-streaks-are-motivating-key-keeping-them-alive); [CU Boulder](https://www.colorado.edu/business/faculty-research/2023/04/19/or-track-how-broken-streaks-affect-consumer-decisions)
- **[Moderate]** "What-the-hell"/disinhibition: dieters who believe they have already broken their diet go on to overeat (counter-regulation). This is the classic finding that a perceived violation of an all-or-nothing rule triggers abandonment — [Polivy & Herman 1985, *American Psychologist*](https://doi.org/10.1037/0003-066X.40.2.193)
- **[Moderate]** Emergency reserves: goals with pre-defined, costly slack (e.g. 2 "emergency skip" days) were preferred *and* produced greater persistence than goals without slack. People tend to *hold* reserves rather than spend them — [Sharif & Shu 2017, *JMR* (UCLA Anderson Review)](https://anderson-review.ucla.edu/emergency-reserves/); [eScholarship dissertation](https://escholarship.org/uc/item/3vm2h8gj). A follow-up shows reserves nudge persistence *after* subgoal failure — [Sharif & Shu 2021, *OBHDP*](https://econpapers.repec.org/RePEc:eee:jobhdp:v:163:y:2021:i:c:p:17-29). **[Weak counter-evidence]** A small student replication in a dietary context found no significant persistence effect — [Utrecht thesis](https://studenttheses.uu.nl/handle/20.500.12932/44466)
- **[Strong, field megastudy]** Across dozens of 4-week interventions tested on more than 60,000 gym members, the top performer gave a tiny bonus (125 points, about $0.09) for *returning after a missed workout*: +27% weekly gym visits. 45% of interventions raised visits by 9–27% — [Milkman et al. 2021, *Nature*](https://ideas.repec.org/a/nat/nature/v600y2021i7889d10.1038_s41586-021-04128-4.html); [Penn Today](https://penntoday.upenn.edu/news/wharton-study-best-ways-boost-workout-habits)
- **[Industry — Duolingo, mostly correlational or selected A/B wins]**
  - Learners who reach a 7-day streak are "3.6 times more likely to complete their course" (correlational, with selection).
  - A streak milestone animation raised the chance a new learner was still active at day 7 by +1.7%.
  - Allowing up to **two** Streak Freezes equipped raised daily active learners by +0.38%.
  - Source: [Duolingo blog, Mansur 2022](https://blog.duolingo.com/how-duolingo-streak-builds-habit)
- **[Industry]** Duolingo's share of DAU with a 7+ day streak grew almost 3x, to more than half of DAU. The author cautions that the 10-day-streak/drop-off association is partly selection bias — [Lenny's Newsletter, Mazal](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- **[Industry]** Duolingo has run 600+ streak experiments:
  - **Tying streaks to XP confused users;** simplifying to "one lesson a day" made streaks more effective.
  - Letting users pick their streak goal (ownership) and "commit to my goal" copy "significantly increased retention" (no effect sizes given).
  - Streaks can't rescue a product users don't value.
  - Source: [Lenny's Podcast, Behind the product: Duolingo streaks](https://www.lennysnewsletter.com/p/behind-the-product-duolingo-streaks)
- **[Industry, unverified]** Duolingo reportedly says 7-day-streak learners are 2.4x more likely to return the next day — [making.duolingo.com (via search snippet, not fetched)](https://making.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals). A third-party portfolio claims Streak Freeze cut at-risk churn 21%. No Duolingo primary source was found, so treat it as **unverified**.

### Inferences
- Streak power and streak danger are the same mechanism. Once the streak is the goal, a break reads as a loss of self-efficacy (Silverman & Barasch) and can trigger all-or-nothing abandonment (Polivy & Herman). The design job is to keep the motivating salience of intact runs while making breaks (a) rarer through slack, (b) less salient, (c) repairable, and (d) followed by a *rewarded return*.
- Sharif & Shu suggest slack works best when it is **pre-defined, limited, and slightly costly**, so it is valued and conserved. That argues for a small grace allowance that refills on a landmark (e.g. each Hijri month), not unlimited forgiveness. Unlimited forgiveness would make the streak meaningless, which Silverman & Barasch also warn against ("don't define so loosely it stops being challenging").
- The Milkman result suggests the highest-leverage moment is the *first action after a miss*. Most streak systems punish that moment, by showing a reset to 0, when it should get the warmest celebration.
- Natural units matter. A daily streak makes sense for prayer; gym or Ayyam al-Beed fasts need weekly or monthly units, or they are broken by design.
- Duolingo's XP-coupling lesson directly matches the previous Mizan attempt's failure (see section 9).

### Gaps
- No peer-reviewed study isolating the retention effect of streak freezes or grace days in a live app was found. Duolingo's +0.38% DAU is the only primary industry number.
- No study comparing automatic vs manual grace-day use was found.
- Duolingo numbers are self-reported, selected wins, and partly correlational.

### Mizan mapping
**Streaks, Now screen, notifications, stats:** DO:
- Count streaks in each habit's natural unit: daily for anchors, weekly for gym, monthly for Ayyam al-Beed.
- Give 1–2 pre-set grace days that refill at each Hijri month start, plus a short repair window.
- Make the *first completion after a miss* a special "welcome back" reward moment on the Now screen.
- Show "longest run" and "total completions" beside the current streak, so a break never zeroes the record.
- Let users choose their streak target.

DON'T:
- Show "streak lost" banners, red broken-chain graphics, or push notifications about a broken streak.
- Couple streaks to points or XP.
- Make the streak count the headline metric for prayer.

---

## 7. Gamification effectiveness: meta-analyses, novelty decay, and which elements hold up long-term

### Takeaway
Gamification has small-to-medium positive effects on average. Effects are context-dependent and decay. Behavioural effects are the least stable, and physical-activity gains shrink to very small at follow-up. Points, badges and leaderboards (PBL) give a novelty bump that fades. Elements tied to meaning (progression, fiction or narrative, social interaction) moderate effects upward. There is a U-shaped "novelty then familiarisation" curve.

### Cited Findings
- **[Moderate]** A review of 24 empirical studies found gamification "mostly" produces positive effects, but effects depend heavily on context and users. Many studies had methodological limitations such as short durations and novelty confounds — [Hamari, Koivisto & Sarsa 2014, HICSS](https://doi.org/10.1109/HICSS.2014.377)
- **[Moderate, meta-analysis]** Gamification of learning:
  - Cognitive outcomes g = .49 [.30, .69], k = 19, N = 1,686
  - Motivational outcomes g = .36 [.18, .54], k = 16, N = 2,246
  - Behavioural outcomes g = .25 [.04, .46], k = 9, N = 951
  - Motivational and behavioural effects were less stable. **Game fiction and social interaction** were significant moderators of behavioural effects.
  - Source: [Sailer & Homner 2020, *Educational Psychology Review*](https://link.springer.com/article/10.1007/s10648-019-09498-w)
- **[Moderate, meta-analysis of RCTs]** Gamification and physical activity: 16 RCTs, N = 2,407. Overall effect g = 0.42 [0.14, 0.69]. At follow-up (mean about 14 weeks after the intervention ended) it fell to g = 0.15 [0.07, 0.23], "very small to small" — [Mazéas et al. 2022, *JMIR*](https://www.jmir.org/2022/1/e26779)
- **[Moderate]** Novelty effect in a 14-week longitudinal study with 7 measurement points: gamification's positive impact declined as novelty wore off, then partially recovered between weeks 6 and 10 (the "familiarisation effect"), giving a U-shape — [Rodrigues et al. 2022, *IJETHE*](https://link.springer.com/article/10.1186/s41239-021-00314-6)
- **[Moderate]** A large systematic review of gamification research (819 studies) found mostly positive but mixed results, many methodological weaknesses, and recurring concern about novelty effects — [Koivisto & Hamari 2019, *Int. J. Information Management*](https://doi.org/10.1016/j.ijinfomgt.2018.10.013)
- **[Moderate]** In a gamified exercise service, perceived benefits of gamification (e.g. enjoyment, usefulness) declined the longer people had used the service — [Koivisto & Hamari 2014, *Computers in Human Behavior*](https://doi.org/10.1016/j.chb.2014.03.007)
- **[Moderate, mixed]** Badges in a peer-to-peer trading service:
  - The first study found that the "mere implementation" of badges did not automatically increase activity. Only users who actively checked badges were more active — [Hamari 2013, *ECRA*](https://doi.org/10.1016/j.elerap.2013.01.004)
  - A later year-long field comparison (N = 1,410 pre vs 1,579 post) found badges increased all four activity measures — [Hamari 2017, *Computers in Human Behavior*](https://research.utu.fi/converis/portal/detail/Publication/27336812?lang=en_US)
- **[Industry]** Duolingo:
  - Leaderboards raised learning time 17% and tripled highly engaged learners.
  - A "moves counter" borrowed from a puzzle game left retention and DAU unchanged, because it did not fit the context.
  - Source: [Lenny's Newsletter](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)

### Inferences
- Average effects are real but modest. Behavioural effects (the ones Mizan cares about) are the smallest and least stable, and they shrink after novelty and after the intervention ends. Gamification can't be the engine; at most it amplifies a behaviour the user already values.
- What holds up is what carries *information or meaning*:
  - progression toward a meaningful goal (paths),
  - mastery and consistency over months,
  - narrative or fiction, which in Mizan's case is the real Hijri-year story rather than invented fiction (supported as a moderator by Sailer & Homner).
- What decays: decontextualised points, generic badges, and borrowed mechanics that don't fit the behaviour (Duolingo's moves counter).
- Leaderboards worked for Duolingo but need a social graph. For local-only Mizan, the only honest "competitor" is the user's past self (e.g. "this Ramadan vs last Ramadan").
- The U-shape suggests planning for a dip at weeks 2–6 after onboarding. New path rungs and seasonal content should arrive *during* that dip rather than front-loading everything.

### Gaps
- I found no rigorous long-term (>6 months) study isolating "collections" or "narrative" as retention drivers in habit or health apps. Their durability is inferred from moderator analyses and game-design practice.
- No meta-analysis specific to religious or spiritual habit apps was found.
- The Koivisto & Hamari 2014 effect sizes were not retrieved in this session.

### Mizan mapping
**Paths, stats, seasons:** DO make meaningful progression (hand-authored path rungs), mastery signals (months-long consistency, personal bests) and the real calendar narrative the core, and compare the user only with their past self. Time new rungs and seasonal unlocks to land in the week 2–6 novelty dip. DON'T rely on generic points, badges or leaderboards as the retention engine, or bolt on mechanics borrowed from games that don't fit worship and health behaviours.

---

## 8. Live-ops / seasons / battle-pass cadence: what sustains year-round engagement, adapted ethically

### Takeaway
Long-lived games sustain engagement with a steady, *trusted* cadence of fresh content layered on stable core loops. Examples: Candy Crush grew from 65 to more than 22,000 levels, and Minecraft has shipped 17 years of free updates. Season tracks ("battle passes") give bounded, time-boxed arcs. The ethical adaptation for Mizan is a calendar-driven, free, non-expiring season structure: the Hijri year *is* a ready-made live-ops calendar.

### Cited Findings
- **[Industry]** Candy Crush Saga grew from 65 levels at launch to 22,000+. Minecraft has shipped free updates for about 17 years ("we've never charged for an update"). Both studios stress protecting player *trust* and balancing familiarity for veterans with novelty. Mojang treats its free-update policy as a trust commitment. King calls engagement "the ultimate retention driver" — [Microsoft Game Dev, "The Art & Science of Evergreen Games", May 2026](https://developer.microsoft.com/en-us/games/articles/2026/05/art-and-science-of-evergreen-games-minecraft-candy-crush/)
- **[Industry]** Deep Rock Galactic built a **free** "Seasons" mode, with a per-season level track rewarding currency and cosmetics, as its battle-pass alternative. Pacing ("progression, pace and rarity of the events") was tuned through community feedback and an experimental branch, and designed to balance newcomers and veterans — [Game Developer, GDC 2023 recap](https://www.gamedeveloper.com/marketing/developing-a-live-game-that-never-truly-left-early-access-with-deep-rock-galactic)
- **[Industry]** GDC 2020 (Crystin Cox): plan progression design, retention design and monetisation together, and put community first — [GameDaily](https://gamedaily.biz/?p=841)
- **[Design literature]** Daniel Cook's "loops and arcs": loops (repeatable systems) can be replayed indefinitely. Arcs (authored content consumed once) burn out when exhausted, and long-lived games pair loops with a steady supply of new arcs — [Lost Garden, "Loops and Arcs"](https://lostgarden.com/2012/04/30/loops-and-arcs/)
- **[Industry, unverified]** A non-GDC article claims a "48-hour critical window" of churn risk after a player completes a battle pass if no alternate goals exist. Its attribution could not be verified — [search result, unverified](https://www.epam.com/insights/blogs/live-games-keeping-players-engaged)

### Inferences
- In loops-and-arcs terms:
  - **Loops** are the daily anchors (prayers, meds) and weekly or monthly rituals. They never exhaust.
  - **Arcs** are path ladders and season tracks.
  - The previous attempt was all arcs (a fixed achievement list) with no renewal, so it was consumed in a week.
- The Hijri calendar gives a natural, *non-manufactured* cadence:
  - weekly beat: Jumu'ah, Mon/Thu fasts
  - monthly beat: Ayyam al-Beed on the 13th–15th, plus the new month
  - annual seasons: Ramadan, the first 10 days of Dhul Hijjah, and others
  
  Each recurrence can be a *re-run of an arc* with year-over-year comparison. This gives the "new season" feeling without inventing artificial scarcity.
- Ethical adaptation of the battle pass, avoiding FOMO and pay mechanics (harms are covered by another researcher):
  - season tracks are free,
  - they can be completed with normal (not maximal) engagement, and grace applies,
  - nothing exclusive is lost forever,
  - the season ends with a recap and a bridge to the next goal (addressing the post-completion churn window).
- Because Mizan is local-only with no servers, "live-ops" must be **calendar-computed and shipped in-app**: content packs keyed to Hijri dates, authored in advance, refreshed via app updates. The Minecraft "free updates build trust" principle applies.

### Gaps
- I found no peer-reviewed study of battle-pass or season structures' effect on long-term retention. Evidence is practitioner talks and recaps.
- No GDC talk was found specifically on non-monetised, calendar-driven seasons.
- No data was found on how often season content must refresh before repetition fatigue sets in for annual re-runs.

### Mizan mapping
**Hijri seasons, paths, notifications, stats:** DO build a layered cadence:
- daily loop: 5 anchors
- weekly beat: Jumu'ah card, Mon/Thu fast cards
- monthly beat: Ayyam al-Beed mini-track and a monthly recap
- annual seasons: e.g. a 30-step Ramadan track and a 10-day Dhul Hijjah track

Each season ends with a recap plus the next goal, and offers "this Ramadan vs last Ramadan" comparison. Ship new arcs in app updates.

DON'T use time-limited exclusive rewards, paid passes, tracks that need daily grinding to finish, or a single finite achievement list.

---

## 9. Diagnosis: why the previous attempt (XP for everything, cosmetic-only currency, speed combo multipliers, fixed achievement list) likely failed

### Takeaway
Each of the four mechanics contradicts a specific finding:
- XP everywhere invites medium maximisation and has no goal-gradient.
- Cosmetic currency is a decontextualised PBL element that decays.
- Speed combos reward the *logging* behaviour, not the target behaviour, and clash with time-anchored acts.
- A fixed achievement list is a finite arc that is exhausted within days.

### Cited Findings
- **Medium maximisation [Moderate]:** when an intermediate "medium" (points) stands between effort and outcome, people maximise the medium even when it doesn't maximise the real outcome — [Hsee, Yu, Zhang & Zhang 2003, *JCR*](https://doi.org/10.1086/374701)
- **XP coupling confuses [Industry]:** Duolingo found tying streaks to XP confused users. Simplifying to "one lesson a day" made streaks work better — [Lenny's Podcast](https://www.lennysnewsletter.com/p/behind-the-product-duolingo-streaks)
- **Unbounded goals give no gradient [Strong/Moderate]:** acceleration depends on the proportion of distance remaining to a defined goal — [Kivetz et al. 2006](https://business.columbia.edu/faculty/research/goal-gradient-hypothesis-resurrected-purchase-acceleration-illusionary-goal). Endowed progress depends on the "currency" in which progress is recorded — [Nunes & Drèze 2006](https://ideas.repec.org/a/oup/jconrs/v32y2006i4p504-512.html)
- **PBL decays [Moderate]:** novelty-driven decline — [Rodrigues et al. 2022](https://link.springer.com/article/10.1186/s41239-021-00314-6); the mere addition of badges does not automatically raise use — [Hamari 2013](https://doi.org/10.1016/j.elerap.2013.01.004); perceived benefits decline with use time — [Koivisto & Hamari 2014](https://doi.org/10.1016/j.chb.2014.03.007); behavioural effects shrink at follow-up — [Mazéas et al. 2022](https://www.jmir.org/2022/1/e26779)
- **Mechanics that don't fit the behaviour fail [Industry]:** Duolingo's moves counter left retention unchanged — [Lenny's Newsletter](https://www.lennysnewsletter.com/p/how-duolingo-reignited-user-growth)
- **Rewarding A while hoping for B [Moderate, classic organisational analysis]:** reward systems reliably produce the rewarded proxy behaviour, not the hoped-for one — [Kerr 1975, *Academy of Management Journal*](https://doi.org/10.5465/255378)
- **Predictable rewards lose signal [Strong]:** fully predicted rewards stop eliciting dopamine responses — [Schultz et al. 1997](https://doi.org/10.1126/science.275.5306.1593)
- **Finite arcs burn out [Design literature]:** [Cook, Loops and Arcs](https://lostgarden.com/2012/04/30/loops-and-arcs/)

### Inferences
1. **XP for everything.**
   - XP is a medium with no intrinsic link to "read Quran" or "pray on time". Users optimise XP (logging) rather than the behaviour (Hsee).
   - Because XP has no finish line, there is no goal-gradient acceleration.
   - Equal XP for a prayer and a trivial task tells users the app doesn't understand what matters, so it loses informational value.
   - Duolingo hit the same confusion.
2. **A currency that only bought cosmetics.**
   - The reward was disconnected from the user's actual goals: it was a PBL element with no informational or mastery value.
   - Once desired cosmetics are bought, the currency becomes worthless, a finite arc again.
   - Inflation also makes each award predictable, so the RPE fades.
3. **Combo multipliers for speed ("5 tasks in 5 minutes").**
   - This rewards *rapid logging*, a proxy, not doing (Kerr).
   - It actively conflicts with Mizan's anchor structure: prayers are time-bound and spread across the day and can't legitimately be batched. Rewarding speed incentivises back-filling and mass-ticking, which corrupts the stats and data surfaces.
   - It structurally disadvantages users with few tasks.
   - It is a mechanic borrowed from games that doesn't fit the behaviour, the same failure as Duolingo's moves counter.
4. **A fixed list of achievements.**
   - A fixed list is a finite arc, consumed in about a week, with nothing to replace it and no renewal tied to landmarks or seasons.
   - The novelty decay (Rodrigues) then hits with no new content arriving in the dip.
5. **What to replace them with:**
   - per-habit bounded ladders (goal-gradient, small-area framing),
   - deterministic credit plus varied *meaningful* reveals (RPE without slot mechanics),
   - streaks in natural units with reserves, repair and return rewards,
   - a Hijri-calendar season layer that re-runs arcs every year (loops plus renewable arcs).

### Gaps
- No direct post-mortem data from the previous Mizan attempt (usage logs) was available. The diagnosis is inferred from the literature, not measured.
- I found no study directly testing speed-based combo multipliers in habit apps. The critique rests on general incentive-misalignment evidence and on practitioner experience.

### Mizan mapping
**All surfaces:** DO replace global XP with per-habit, bounded path rungs in the habit's own units (pages, juz, visits, fasts). Make rewards informational. Credit actions at the time they are done relative to their anchor. Make seasonal arcs renewable each Hijri year. DON'T reintroduce a universal points currency, cosmetic-only shops, speed or combo multipliers, or a one-time achievement list as the primary progression.
