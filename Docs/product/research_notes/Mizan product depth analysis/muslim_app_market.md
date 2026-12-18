# Muslim mobile app market (prayer, Quran, worship-habit, Muslim planner/tracker apps), as of 2026-12-18

Method note (applies to every section):
- **Store numbers were pulled live on 2026-12-18.** Google Play install bands, review counts, "Contains ads" and update dates come from the public listing pages (`play.google.com/store/apps/details?id=…&hl=en&gl=US`). App Store rating counts come from Apple's public lookup API (`itunes.apple.com/lookup?id=…&country=xx`), which returns `userRatingCount` per storefront. Saudi, UAE and Egypt charts come from Apple's public top-chart RSS (`itunes.apple.com/{cc}/rss/{topfree|topgrossing}applications/limit=15/genre={id}/json`).
- **Review-complaint frequencies are my own count.** I pulled up to the 500 most recent App Store reviews per app per storefront (US, SA, GB) from Apple's public customer-review RSS (`itunes.apple.com/{cc}/rss/customerreviews/page=N/id=…/sortby=mostrecent/json`) and keyword-coded the 1–2★ reviews in English and Arabic. That is 1,500 low-star reviews pooled across 14 apps. This is a crude keyword method: it is a directional signal, not a survey. Each app's review window differs (shown per app).
- **Apple rating counts are per storefront.** They are not downloads, and they are not global.
- **Prayminder is excluded.** It surfaced in "prayer tracker" searches but is a Christian prayer app.

---

## 1. The major apps: what they ship, how deep they are, how they make money, scale, praise/complaints, events

### Takeaway
The big incumbents (Muslim Pro, Athan, AlMosaly, Athan Pro, WeMuslim) are super-apps: prayer times plus Quran, dhikr, Qibla, video, community, AI and halal finders. They are funded by ads plus a subscription to remove the ads. Their low-star reviews are dominated by ad complaints. The apps that are praised for focus (Pillars, Quran.com, Athkar, Ayah, Mawaqit, Greentech) are either donation-funded or ad-free. Pillars is the cautionary tale of 2026: a focused, privacy-first darling added a long questionnaire, a hard paywall and a phone-lock feature, and its recent review average collapsed.

### Cited Findings

**Muslim Pro (Bitsmedia, Singapore)**
- **Scale:** Google Play 100M+ downloads, 1.92M reviews, 4.2★, "Contains ads" + in-app purchases, updated Dec 16 2026 — [Google Play](https://play.google.com/store/apps/details?id=com.bitsmedia.android.muslimpro). App Store: 602,754 ratings (US, 4.70), 238,022 (GB), 65,906 (UAE), 51,266 (SA, 4.63) — [iTunes lookup US](https://itunes.apple.com/lookup?id=388389451&country=us), [SA](https://itunes.apple.com/lookup?id=388389451&country=sa).
- **Claimed reach:** company officials say 170M users in 190 countries — [Programming Insider](https://programminginsider.com/muslim-pro-app-reaches-170-million-users-expands-features-to-serve-global-community/). The third-party estimate is 162.6M installs, ~11.1M MAU and $1M+ monthly revenue — [AppGoblin](https://appgoblin.info/apps/388389451). Both are unverified, and AppGoblin's figures are modeled.
- **Feature depth:**
  - The US listing covers prayer times/Athan, full Quran with audio and memorization tools, Qibla, Hijri calendar, prayer and fasting tracker with streaks, Ramadan times, duas/dhikr/tasbih, halal restaurant and prayer-space finder, journaling, Ummah community, "gamified quests (Stars & Crescents)", and Premium. The app is 366.6 MB and rated 13+ for "advertising, messaging, user-generated content" — [App Store US](https://apps.apple.com/us/app/muslim-pro-quran-prayer-times/id388389451).
  - It also ships "Ask AiDeen", an AI bot answering from hadith, and Qalbox, a video streaming platform — [App Store VN listing](https://apps.apple.com/vn/app/muslim-pro/id388389451). The Series A was earmarked for "AI capabilities" and Qalbox content — [Bridge Club](https://thebridgeclub.beehiiv.com/p/muslim-pros-parent-company-bitsmedia-raises-20m-global-expansion-enhancing-ai-capabilities).
- **Prices (US):** Premium $12.99/month or $34.99/year. The legacy IAP list includes "No Ads (Yearly) $14.99", tiers from $0.99/month to $49.99/year, and an "MP + QB" (Muslim Pro + Qalbox) bundle at $13.99/month or $34.99/year — [App Store US](https://apps.apple.com/us/app/muslim-pro-quran-prayer-times/id388389451).
- **Privacy label:** the developer declares Location and Identifiers "used to track you" — [App Store US](https://apps.apple.com/us/app/muslim-pro-quran-prayer-times/id388389451).
- **Gamification:** "Quests" pay out virtual currencies. The FAQ says: "virtual currencies in the App called Stars and Crescents", earned "by completing tasks, checking in daily, and joining special events". 500 Stars = 1 Crescent, and "you can purchase additional Crescents directly within the App". Crescents are redeemable for Premium content and access, and for in-app donations — [Muslim Pro Help Center FAQ](https://support.muslimpro.com/hc/en-us/articles/38833177486617-Quest-Frequently-Asked-Questions-FAQ), [Quest and Stars](https://support.muslimpro.com/hc/en-us/articles/32820406551577-Quest-and-Stars). The App Store copy says "Earn Stars & Crescents by completing daily acts of practice" — [App Store](https://apps.apple.com/us/app/muslim-pro-quran-athan/id388389451).
- **Events:**
  - **Nov 2020 — data sale.** Vice/Motherboard reported that Muslim Pro sent granular location data to the broker X-Mode, whose data reached US military contractors. Muslim Pro then terminated its "data partners" relationships and denied selling personal data — [Vice](https://www.vice.com/en/article/muslim-pro-location-data-military-xmode), [Al Jazeera](https://www.aljazeera.com/news/2020/11/17/report-us-military-buying-location-data-on-popular-muslim-apps).
  - **Dec 2023 — funding.** Bitsmedia raised a US$20M Series A to fund AI and Qalbox — [Business Today MY](https://www.businesstoday.com.my/2023/12/07/muslim-community-app-secures-us20-million-funding-including-from-gobi/).
  - **Feb 2025 — partnership.** An MoU with Durioo+ for Ramadan 2025 — [Gobi Partners](https://www.gobi.vc/news/bitsmedia-and-durioo-forge-strategic-alliance-to-transform-the-digital-muslim-experience-for-ramadan-2025).
- **Recent reviews:** across 1,500 recent reviews (US/GB/SA), ads appear in 61–71% of 1–2★ reviews (my coding; see §4). Example (anecdote): "now i need to watch 3 adds just to know the next prayer time, also the app itself is heavy now" (SA storefront, 1★, 2026-06-28) — [review feed SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=388389451/sortby=mostrecent/json).

**Athan (IslamicFinder; seller Wasat Alnaseej Trading Est.)**
- **Scale:** Google Play 10M+ downloads, 335K reviews, 4.9★, Contains ads + IAP, updated Nov 30 2026 — [Google Play](https://play.google.com/store/apps/details?id=com.athan). App Store: 51,636 ratings (US, 4.81), 9,388 (SA, 4.76) — [lookup US](https://itunes.apple.com/lookup?id=505858403&country=us).
- **Feature depth:** prayer times/alarm, "Daily Goals, Tasks and Streaks", "Athan Stories (short Islamic videos with infinite scrolling)", Quran, dua/athkar, tasbih, Qibla, Hijri calendar, Hajj/Umrah guides, and Menstrual Mode.
- **Prices:** Premium $2.99/month or $17.99/year, Remove Ads $3.99 — [App Store US](https://apps.apple.com/us/app/-/id505858403).
- **Gamification:** punctuality and streak badges. A 2022 "Athan Pink" post advertised a "monthly Prayers Streak Badge" kept intact by excusing prayers — [IslamicFinder](https://www.islamicfinder.org/news/unlocking-new-athan-app-feature-for-muslimahs/amp/?language=en).
- **Complaint (anecdote):** "I should not have to battle so many ads when trying to read the Qur'an" (US, 2★, 2026-11-27) — [review feed US](https://itunes.apple.com/us/rss/customerreviews/page=1/id=505858403/sortby=mostrecent/json).

**Pillars (The Pillars Group Ltd, UK)**
- **Origin:** founded by two UK students, Tariq Jamal and Abdul-Rahman Abbas, after the 2020 Muslim Pro report. Times are computed on device, the founders said they collect no analytics or personal info, and there are no ads — [BuzzFeed News](https://www.buzzfeednews.com/article/ikrd/pillars-app), [The Muslim Vibe](https://themuslimvibe.com/western-muslim-culture/meet-the-founders-of-the-pillars-app-the-young-muslim-duo-behind-an-innovative-new-islamic-app).
- **Scale:** Google Play 500K+ downloads, 9.64K reviews, 4.9★, no ads flag — [Google Play](https://play.google.com/store/apps/details?id=com.pillars.pillars). App Store: 5,789 (US, 4.82), 6,662 (GB, 4.80), only 169 (SA) — [lookup US](https://itunes.apple.com/lookup?id=1559086853&country=us), [SA](https://itunes.apple.com/lookup?id=1559086853&country=sa). Adapty estimates ~5K monthly downloads and ~$5K monthly revenue (third-party) — [Adapty paywall library](https://adapty.io/paywall-library/pillars/).
- **Features:** no ads, Qibla, madhab Asr choice, calculation methods, widgets, prayer tracker, fasting tracker (log missed fasts with a reason, then mark made up), and a menstruation "pause" button that keeps the streak.
- **Prices:** Premium $11.99/month, $49.99–$59.99/year, Family $87.90–$104.99.
- **Privacy label:** it now declares Identifiers, Usage Data and Diagnostics collected (not linked) — [App Store US](https://apps.apple.com/us/app/-/id1559086853).
- **2026 event (my review analysis):**
  - Starting with v3.1–3.2 (Jan–Mar 2026), reviewers report a mandatory 20–40-step onboarding questionnaire ("highly personal questions", "my age and what motivates me"), a hard paywall at the end of onboarding, a paywalled widget, and a premium "PrayFirst" phone-lock until you pray.
  - Mean rating of recent reviews: US 4.3–4.5 in 2025 → 3.4 (2026 H1, n=89) → 2.9 (2026 H2, n=31). GB 4.4–4.6 → 3.9 → 3.0 — [review feed US](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1559086853/sortby=mostrecent/json), [GB](https://itunes.apple.com/gb/rss/customerreviews/page=1/id=1559086853/sortby=mostrecent/json).
  - Representative quotes (anecdotes):
    - "This is an example of how a great app gets bad over time. They started copying some other apps from other niches. They should have just kept their focus on prayer times and qibla" (US 1★, 2026-12-09).
    - "Used to be a simple qibla and prayer app. Then had to of course add way too many features no one asked for… I'll even pay u $5 to just do it right" (US 1★, 2026-11-15).
    - "gives off an incredibly weird energy with the guilt tripping in the questions… all this for prayer times?" (GB 1★, 2026-11-06).
    - "The feature where it locks your whole phone until you pray is making me not miss any prayer" (US 5★, 2026-08-31).

**Quran.com (Quran Foundation, US 501(c)(3) non-profit)**
- **Scale:** "Quran for Android – Quran.com" on Google Play has 50M+ downloads, 614K reviews, 4.7★, no ads flag — [Google Play](https://play.google.com/store/apps/details?id=com.quran.labs.androidquran). The iOS "Quran – by Quran.com" has 34,476 ratings (US, 4.86) — [lookup](https://itunes.apple.com/lookup?id=1118663303&country=us).
- **Claimed reach:** "82M+ active users on Quran.com web and mobile apps (last 12 months, Feb 2025–Feb 2026)" and "95M+ across Quran Foundation platforms". The site is donation-funded and "ad-free" — [Quran Foundation](https://quran.foundation/). Earlier claim: "5 Million+ monthly users on native Quran mobile (since 1/2025)", and a 2026 goal of 15M monthly users — [Year in review 2025](https://quran.foundation/year-in-review/2025). The metric definitions shift between pages, so these numbers are not comparable.
- **Praise in reviews (anecdote):** "No adds, no distractions, completely free" (US 5★, 2026-11-27) — [review feed](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1118663303/sortby=mostrecent/json).

**Tarteel (AI Quran memorization)**
- **Scale:** Google Play 10M+ downloads, 127K reviews, 4.7★, IAP, no ads flag — [Google Play](https://play.google.com/store/apps/details?id=com.mmmoussa.iqra). App Store 11,377 (US), 14,256 (SA) — [lookup SA](https://itunes.apple.com/lookup?id=1391009396&country=sa). #1 top-grossing Book app in Saudi Arabia and #2 in the UAE on 2026-12-18 — [SA Book grossing RSS](https://itunes.apple.com/sa/rss/topgrossingapplications/limit=15/genre=6018/json).
- **Free vs Premium:** the claim is "15+ million Muslims". Follow-along, listening and voice search are free. Mistake detection, hidden-verse mode, goals/analytics and mistake history are Premium. IAPs: $12.99/month, $99/year, plus a $19.99/month and $239.99/year tier. Streaks and heatmaps are included — [App Store US](https://apps.apple.com/us/app/-/id1391009396).
- **Funding:** data is thin and conflicting. Caplight lists a seed round in Dec 2020; Tracxn lists a 2019 grant — [Caplight](https://www.caplight.com/company/tarteel), [Tracxn](https://tracxn.com/d/companies/tarteel/__0EYCFu9t7pvXZMSUrFEZroYSP1ZJ3qfYhdmWc6xG2h8).
- **Complaints:** price/paywall appears in 31–39% of low-star reviews, and performance/bugs in 27–35% (SA/GB) — my coding. Example: "هنا كل شي بفلوس وأنا مقدر ادفع" ("everything here costs money and I can't pay", SA 2★, 2026-12-02) — [review feed SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=1391009396/sortby=mostrecent/json).

**Saudi / Gulf / Arabic-market leaders (traction measured by SA App Store rating counts, 2026-12-18)**
- **Arabic-first apps with very large rating counts in Saudi Arabia:**
  - Golden Quran | المصحف الذهبي: 659,666 SA ratings — [lookup](https://itunes.apple.com/lookup?id=852497554&country=sa)
  - AlMosaly (المصلي): 579,694 — [lookup](https://itunes.apple.com/lookup?id=438091943&country=sa)
  - Ayah – Quran App: 549,731 — [lookup](https://itunes.apple.com/lookup?id=706037876&country=sa)
  - Athkar – أذكار (Fares Fares): 408,103 — [lookup](https://itunes.apple.com/lookup?id=374050672&country=sa)
  - Khatmah ختمة: 109,423; Azkar – اذكار (Hamza Oqbah): 77,229; برنامج الاذان: 74,989; Moatheni: 74,090; مؤذن السعودية: 54,126 — [iTunes Search API, SA](https://itunes.apple.com/search?term=%D8%A3%D8%B0%D9%83%D8%A7%D8%B1&country=sa&entity=software)
  - For comparison, Muslim Pro has 51,266 SA ratings.
- **Saudi chart positions on 2026-12-18:**
  - **Reference top free:** #1 Athkar, #2 Ayah, #5 FivePrayer, #6 Quran Majeed, #7 Muslim App, #11 Qaf: Islamic AI, #15 Azkar. **Reference top grossing:** #1 Athkar, #4 Quran Majeed, #5 Qaf: Islamic AI, #6 Ayah, #11 FivePrayer — [SA Reference free](https://itunes.apple.com/sa/rss/topfreeapplications/limit=15/genre=6006/json), [SA Reference grossing](https://itunes.apple.com/sa/rss/topgrossingapplications/limit=15/genre=6006/json).
  - **Lifestyle top free:** #4 AlMosaly — [SA Lifestyle free](https://itunes.apple.com/sa/rss/topfreeapplications/limit=15/genre=6012/json).
  - **Book top free:** the offline Quran app, Tarteel, Khatmah, Golden Quran, Madinah Mushaf and Ameen are all in the top 7 — [SA Book free](https://itunes.apple.com/sa/rss/topfreeapplications/limit=15/genre=6018/json).
- **AlMosaly:**
  - Features: 250K-city prayer times, Adhan, five-method Qibla, mosques, Quran, Khatm goals, adhkar, "Ibadah", daily goals, a "Traveler" in-flight prayer-times feature, a Zakat calculator, and a Saudi-only charity bank.
  - Monetization: ads, plus subscriptions at SAR 7/week, SAR 25/month, SAR 49.99/3 months and SAR 88/year, sold as "full ad-free access". Identifiers and Usage Data are "used to track you" — [App Store SA](https://apps.apple.com/sa/app/-/id438091943).
  - Ads appear in 75% of its 1–2★ reviews (US and SA; my coding). Example: "مسوي تطبيق لوجه الله تقرف المستخدم بالاعلانات ليش؟؟" ("you made an app for God's sake, why disgust the user with ads?", SA 1★, 2026-12-16) — [review feed SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=438091943/sortby=mostrecent/json).
- **Athkar – أذكار (Fares Fares, since 2010):**
  - Features: athkar, Quran, prayer times/Adhan, Qibla, ruqyah, travel prayers, Friday/White-Days reminders, Hajj/Umrah, Watch/iPad/Mac, iCloud sync.
  - Subscription: SAR 3.99/month or SAR 32.99/year. The privacy label shows no tracking (analytics and location not linked) — [App Store SA](https://apps.apple.com/sa/app/athkar-أذكار/id374050672).
  - Only 0–3% of its low-star reviews mention ads (my coding). It is #1 both free and grossing in SA Reference, so a cheap, ad-light subscription works at scale.
- **Ameen (TAKLEEMA CO, launched 2025-02-26):**
  - Traction: 16,172 SA ratings in under two years — [lookup](https://itunes.apple.com/lookup?id=6742055838&country=sa).
  - Features: Quran with tafsir and khatmas, adhan/iqama reminders, "My Day" tracking (prayer, Quran, tasbeeh) with Apple Health integration, a community tasbeeh total, azkar, a library and widgets. No IAP is listed — [App Store SA](https://apps.apple.com/sa/app/-/id6742055838).
  - Reviews praise "بدون اعلانات ومجاني" (no ads and free), fatwas from senior scholars, and Ehsan (Saudi national charity platform) integration (SA 5★, 2026-10-25) — [review feed SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=6742055838/sortby=mostrecent/json).
  - Its privacy label still declares third-party advertising identifiers.
- **Salatuk – صلاتك (Masarat):**
  - Scale: Google Play 50M+ downloads, 1.87M reviews, 4.7★ — [Google Play](https://play.google.com/store/apps/details?id=com.masarat.salati).
  - The iOS version is paid upfront: SAR 12.99 / $2.99. It has 2.77 average across 284 recent SA reviews, with 52% at 1–2★, mostly "paid but adhan/notifications don't work" (my coding) — [lookup SA](https://itunes.apple.com/lookup?id=686077611&country=sa), [review feed SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=686077611/sortby=mostrecent/json).
  - On iOS the full Athan plays only with the app open; otherwise a short alert plays — [App Store](https://apps.apple.com/us/app/salatuk-%D8%B5%D9%84%D8%A7%D8%AA%D9%83/id686077611).
- **Other large MENA players:**
  - **WeMuslim (Wemu):** Google Play 100M+ downloads, 758K reviews, 3.8★, ads + IAP — [Google Play](https://play.google.com/store/apps/details?id=com.fyxtech.muslim).
  - **Prayer Now:** 10M+, 1.51M reviews, 4.7★, ads — [Google Play](https://play.google.com/store/apps/details?id=com.AppRocks.now.prayer).
  - **Muslim App (com.hundred.qibla):** 10M+, 1.04M reviews, 4.7★, ads — [Google Play](https://play.google.com/store/apps/details?id=com.hundred.qibla).
  - **Athan Pro (Quanticapps):** 82,498 US / 40,369 SA ratings. Low-star reviews cite ads (54–58%) and paywall (29–36%), including lifetime purchases no longer honoured (anecdote, US 1★, 2026-11-17) — [lookup](https://itunes.apple.com/lookup?id=743843090&country=sa), [review feed US](https://itunes.apple.com/us/rss/customerreviews/page=1/id=743843090/sortby=mostrecent/json).
- **Mawaqit:** mosque-connected prayer times, run as a non-profit/waqf. "100% Free and without any Ads, no subscription needed", with donations to mosques and an App Store label of "Data Not Collected". Google Play 5M+ downloads, 177K reviews, 4.7★ — [App Store](https://apps.apple.com/FR/app/id1460522683), [Clubic](https://www.clubic.com/telecharger-fiche555681-mawaqit.html), [Google Play](https://play.google.com/store/apps/details?id=com.kanout.mawaqit).
- **Greentech Apps Foundation (charity):** Al Quran (Tafsir & by Word) has 10M+ downloads, 407K reviews, 4.9★, no ads, no IAP. Dua & Zikr (Hisnul Muslim) has 500K+ downloads and 4.9★ — [Google Play](https://play.google.com/store/apps/details?id=com.greentech.quran), [Google Play](https://play.google.com/store/apps/details?id=com.greentech.hisnulmuslim).
- **Hisnul Muslim | حصن المسلم:** 1M+ downloads, 49.3K reviews, 4.9★, no ads — [Google Play](https://play.google.com/store/apps/details?id=com.admads.android.HisnulMuslim_Google_JQM).
- **Dhikr & Dua – ذكر و دعاء:** 1M+ downloads, 129K reviews, 4.9★ — [Google Play](https://play.google.com/store/apps/details?id=com.alifewithallah.app).

**Ramadan seasonality (Middle East, Sensor Tower)**
- In Q1 2024 (Ramadan began ~Mar 11), weekly downloads rose as follows — [Sensor Tower Q1 2024](https://sensortower.com/blog/2024-q1-unified-top-5-lifestyle-units-mid_east-600b3087241bc16eb8090944):
  - Quran Majeed: from 15.6K to a peak of 113.2K (mid-March)
  - Muslim Muna: from 36.4K to 156.4K
  - WeMuslim: from 61.6K (late Feb) to 192.9K
  - AlMosaly: peaked at 117.9K
- Q1 2025 Middle East iOS Books peaks — [Sensor Tower Q1 2025](https://sensortower.com/blog/2025-q1-ios-top-5-books-units-mid_east-6042071f241bc16eb8c33b77):
  - Offline Quran app: ~83.7K/week (early March)
  - Khatmah: 81.1K
  - Tarteel: 46.7K
  - Golden Quran: 46.3K

### Inferences
- **Two distinct markets.** The Saudi/Arabic market is led by Arabic-first, long-lived apps (Athkar, AlMosaly, Ayah, Golden Quran, Khatmah, Moatheni) with 50K–660K SA ratings each. The English/Western market is led by Muslim Pro, Athan, Pillars and Quran.com. Pillars, the Western "privacy darling", is nearly absent in Saudi Arabia (169 SA ratings).
- **Ads drive low-star reviews.** Breadth itself rarely appears as the complaint; ads layered on top of breadth do. The best-rated broad apps (Athkar, Ayah, Quran.com, Ameen) are ad-free or ad-light.
- **Monetization is what breaks focus.** Pillars shows that bolting on monetization (questionnaire, paywall, lock feature) can collapse sentiment faster than feature count alone. Users read it as "monetize so hard that they had to copy everything".
- **Ramadan multiplies downloads** for Muslim apps in MENA, roughly 3–7x weekly at peak, based on the Sensor Tower figures above.

### Gaps
- Muslim Pro MAU is only available as an AppGoblin model (11.1M). Athan, AlMosaly and Athkar user counts are not public. I found no official figure for any of them.
- I found no Tarteel funding round after 2020 in public sources. Tracxn and Caplight conflict on the details.
- I found no Sensor Tower or data.ai Ramadan 2026 report for Muslim apps. The 2024/2025 numbers above are the latest public ones I found.
- Google Play has no public Saudi-specific chart data, so I used only App Store charts.

---

## 2. Muslim habit/worship trackers: which have real traction

### Takeaway
The "Muslim habit tracker / salah tracker / qada tracker" niche is flooded with 2025–2026 launches that have essentially no traction (0–40 ratings). The trackers that broke out in 2025–2026 are FivePrayer and Just Pray. They pair a prayer log and streak with an app/phone blocker, social "circles", and aggressive subscription onboarding.

### Cited Findings
- **FivePrayer (Fiveprayer LLC):**
  - Launched on iOS 2026-02-08. It has 42,794 SA ratings, 16,001 US, 12,165 EG and 4,147 AE — [lookup SA](https://itunes.apple.com/lookup?id=6755536905&country=sa), [US](https://itunes.apple.com/lookup?id=6755536905&country=us), [EG](https://itunes.apple.com/lookup?id=6755536905&country=eg). Google Play: 1M+ downloads, 233K reviews, 4.8★ — [Google Play](https://play.google.com/store/apps/details?id=com.fiveprayer.app). It was #5 in SA Reference top free on 2026-12-18 — [RSS](https://itunes.apple.com/sa/rss/topfreeapplications/limit=15/genre=6006/json).
  - Subtitle: "Muslim Prayer & App Blocker". Features: overlay reminders, one-tap log, streak counter, stats, articles, "Prayer App Block controls", Circles with "prayer nudges", and a "Creator Program paying $1 per 1,000 views".
  - IAPs: weekly $2.99–5.99, annual $9.99–49.99, lifetime $99.99. Identifiers are "used to track you" — [App Store US](https://apps.apple.com/us/app/fiveprayer-pray-on-time/id6755536905).
- **Just Pray (Ihsan Studios FZ-LLC, UAE):**
  - Launched 2025-08-14. It has 6,118 US, 2,420 EG, 2,274 GB and 1,042 SA ratings — [lookup US](https://itunes.apple.com/lookup?id=6747154163&country=us). Google Play: 100K+ downloads, 40.5K reviews — [Google Play](https://play.google.com/store/apps/details?id=com.justprayapp.justpray). It was #3 in Egypt Reference top free on 2026-12-18 — [EG RSS](https://itunes.apple.com/eg/rss/topfreeapplications/limit=15/genre=6006/json).
  - Features: app blocking "until you've prayed", marking each prayer "on time or late", streaks, a Fajr alarm dismissed by scanning an object, learn-to-pray, an "AI prayer coach", a "Garden of deeds", prayer circles with nudges, and contacts-based friends.
  - IAPs: $8.99/month, $39.99/year, $3.99/week, $99.99 lifetime. Location, Identifiers and Usage Data are "used to track you" — [App Store US](https://apps.apple.com/us/app/just-pray-track-muslim-prayer/id6747154163).
- **Lumo ("Make Quran a habit"):** launched 2026-01-02, 1,927 ratings across 10 storefronts (738 US) — [lookup US](https://itunes.apple.com/lookup?id=6757131632&country=us).
- **Wagiff: Quitting for Muslims:** launched 2026-06-16, 4,017 SA ratings and 1,287 US — [lookup SA](https://itunes.apple.com/lookup?id=6779910923&country=sa).
- **Rating counts summed across 10 storefronts (US, SA, GB, AE, EG, PK, ID, MY, TR, CA)**, taken from [iTunes lookup](https://itunes.apple.com/lookup?id=6741549316,6748613025,6760217832,1668179563&country=us):
  - Muslim Habits Tracker (launched 2025-02): 2 ratings in total
  - Sajdah: Muslim Prayer Tracker: 387 (365 of them in Turkey)
  - Qalb Habit: 41
  - Niya: Muslim prayer tracker (2024): 40
  - Tqwa: 4
  - Daily Deeds: Muslim Tracker: 1
  - Deen Tracker: 2
- **Recent "Muslim habit tracker" launches** (Rooted, PrayPals, Tazkiy, Suhba, Tevbe, Muhasaba, Ajr Pro, Hidaya, Amal) show 0–5 ratings each — [iTunes Search "muslim habit" US](https://itunes.apple.com/search?term=muslim+habit&country=us&entity=software), [SA](https://itunes.apple.com/search?term=muslim+habit&country=sa&entity=software).
- **Android trackers:**
  - Everyday Muslim – Pray tracker: 100K+ downloads, 5.65K reviews — [Google Play](https://play.google.com/store/apps/details?id=com.everydaymuslim.app)
  - Daily Deeds: 100K+ (last updated Jan 2024) — [Google Play](https://play.google.com/store/apps/details?id=com.akmal.dailydeeds)
  - Muslim Tracker: Pray & Fasting: 10K+ — [Google Play](https://play.google.com/store/apps/details?id=com.deenindietech.sunnahtracker)
  - Salah Streak: 5K+ — [Google Play](https://play.google.com/store/apps/details?id=com.ahmaddioxide.salah_streak)
  - Qada: Missed Prayer Tracker: 5K+ — [Google Play](https://play.google.com/store/apps/details?id=com.kazatakip.namaztakip)
  - Istiqamah: 100+ — [Google Play](https://play.google.com/store/apps/details?id=com.salattracker)
  - Muslim Habits: 100+ — [Google Play](https://play.google.com/store/apps/details?id=app.muslimhabits.org)
- **Older focused trackers with modest traction:**
  - 5te5 Prayer Tracker: 370 US ratings — [iTunes Search](https://itunes.apple.com/search?term=prayer+tracker&country=us&entity=software)
  - Salah Diary: positive reviews for stats and its qada tracker — [App Store](https://apps.apple.com/us/app/salah-diary/id1448145730)
- **A new "lock until you pray" sub-genre** has appeared in 2025–2026. Examples: Siratum: Salah Times & Lock (375 SA ratings since 2026-08), DeenLock, Prayer Pause — [lookup](https://itunes.apple.com/lookup?id=6770241325&country=sa), [DeenLock](https://apps.apple.com/app/id6753090394), [Prayer Pause](https://apps.apple.com/us/app/-/id6757287456). Pillars added "PrayFirst" (Premium) in 2026, as described in its reviews (see §1).

### Inferences
- **What breaks out is enforcement, not tracking depth.** Every 2025–26 Muslim tracker with real traction (FivePrayer, Just Pray, and Pillars' 2026 push) leads with a phone/app blocker plus streaks plus social nudges. They are monetized by subscription behind long onboarding, a pattern that resembles the general "quit porn / screen-time" app playbook. Pure checklists with qada counters, Hijri calendars and women's modes (Muslim Habits, Sajdah, Niya, Tqwa) are well specified but have no visible distribution.
- **Several breakout trackers cross Mizan's red lines.** Just Pray marks prayers "on time or late" and has a "Garden of deeds". FivePrayer runs streak resets and a creator payout program. Both have social circles. So the space Mizan wants (no points, no worship rewards, no shame) is under-served, though nothing shows whether that is because demand is low or because no one has done it well.

### Gaps
- Retention or MAU data for FivePrayer and Just Pray is not public. FivePrayer's high review counts may partly reflect in-onboarding rating prompts: a Just Pray reviewer says onboarding forced a rating ([review feed GB](https://itunes.apple.com/gb/rss/customerreviews/page=1/id=6747154163/sortby=mostrecent/json)). I found no equivalent evidence for FivePrayer.
- I could not access Reddit (it blocked automated requests), so r/islam and r/MuslimLounge sentiment on these trackers is not captured here.

---

## 3. Do any Muslim apps combine prayer with general life planning (tasks, medication, water, routines)? How did they do?

### Takeaway
Yes, several exist, but almost all launched in 2025–2026 and have near-zero traction: 0–16 App Store ratings across 10 storefronts, and Android installs in the tens. I found none that combines prayer with medication or water tracking. Incumbents bolt on worship-only "daily goals/tasks", never general tasks or health intake. I found no documented shutdown of a Muslim planner, but most of these apps are too small to have been reported on.

### Cited Findings
- **Barakah Planner** (iOS, launched 2026-05-01): tasks, reminders, recurring events, subtasks, prayer alerts, Quran goals, adhkar, Sunnah fasts, and a niyyah field on tasks. Pro is $2.99/month. It has **0 ratings** across 10 storefronts — [App Store](https://apps.apple.com/us/app/-/id6756063623), [lookup](https://itunes.apple.com/lookup?id=6756063623&country=us).
- **Deen Focused** (2025-07): tasks linked to the five prayers, Apple Reminders sync. **16 ratings** in total — [App Store](https://apps.apple.com/us/app/deen-focused/id6748287975), [lookup GB](https://itunes.apple.com/lookup?id=6748287975&country=gb).
- **MyWaqt Muslim Productivity** (2026-01): calendar sync with Google, Apple and Outlook. **13 ratings** — [App Store](https://apps.apple.com/us/app/id6757172384).
- **Naseej: Muslim Life Planner** (2026-06), aimed at working mothers, with an AI assistant: **0 ratings** — [App Store](https://apps.apple.com/app/id6774931703).
- **Muslim Life Checklist** (2026-02), a habit tracker and planner with "milestone points": **0 ratings** — [App Store](https://apps.apple.com/us/app/-/id6758489960).
- **Tarteeb: Muslim Productivity:** habits, goals, journaling and prayer — [App Store](https://apps.apple.com/app/id6744073360). I found no rating data for it.
- **Jadwal: Muslim Day Planner** (Android): tasks planned "from Fajr to Isha instead of hour by hour", with data on device. **10+ installs**, updated Dec 17 2026 — [Google Play](https://play.google.com/store/apps/details?id=com.ioq.jadwal).
- **TaskSal: Islamic habits Qada** (Android): 1K+ installs — [Google Play](https://play.google.com/store/apps/details?id=com.app.tasksal).
- **Muslima365 Habit Building App** (Android): 50K+ installs, 448 reviews, 4.1★, last updated Mar 2026 — [Google Play](https://play.google.com/store/apps/details?id=com.androiddev.muslim).
- **Incumbents' worship-only planning:**
  - Athan ships "Daily Goals, Tasks and Streaks" — [App Store](https://apps.apple.com/us/app/-/id505858403).
  - AlMosaly ships "Ibadah, daily goals", Khatm goals and a traveler mode — [App Store SA](https://apps.apple.com/sa/app/-/id438091943).
  - Ameen ships "My Day" tracking of prayer, Quran and tasbeeh with Apple Health integration — [App Store SA](https://apps.apple.com/sa/app/-/id6742055838).
  - None of these listings mention medication, water or general to-dos.
- **Academic framing:** a 2024 review of 11 popular Islamic lifestyle apps plus 10 user interviews found that "most applications lack features that foster autonomy, competence, and relatedness" — [arXiv 2402.02061](https://arxiv.org/abs/2402.02061v1).

### Inferences
- **The "Muslim day planner" niche is crowded with supply but has shown no demand pull.** Many builders, no breakout. This could mean the job is weakly felt, or that discovery is hard: "planner" is not what users search for, and the winners use prayer as the hook. Users go looking for a prayer app, not a day planner.
- **Bundling may be unproven rather than rejected.** Medication and water inside a Muslim app appear to be untested. Mizan would be first, with no evidence either way. The only evidence on bundling is indirect: reviews punish perceived bloat when it arrives with monetization (Pillars 2026; "unnecessary things" in AlMosaly reviews).

### Gaps
- I found no Muslim app combining prayer with medication or water intake, and no shutdown or post-mortem of a Muslim planner/productivity app. Searches for "shut down/discontinued" returned only privacy-driven removals (see §4).
- I could not check Product Hunt or Indie Hackers for revenue disclosures by Muslim planner makers. None surfaced in searches.

---

## 4. What users complain about most, and how common each complaint is

### Takeaway
Ads are the dominant complaint by far: they appear in 50–75% of 1–2★ reviews for every ad-supported incumbent. Next come subscriptions and paywalls, especially for the newer subscription-first apps (Pillars, Just Pray, Tarteel, FivePrayer, Athan Pro). Then bugs and performance, and notification/adhan failures. Inaccurate prayer times and explicit "too many features" bloat each show up in under ~5% of low-star reviews pooled, though bloat spikes for Pillars in 2026 (~10%). Privacy is rarely raised in reviews (~1% pooled), even though the 2020–2022 data-sale scandals were real.

### Cited Findings
**My keyword coding of the most recent ≤500 reviews per app/storefront, 1–2★ only (pulled 2026-12-18)**
- **Sources:** Apple customer-review RSS, e.g. [Muslim Pro US](https://itunes.apple.com/us/rss/customerreviews/page=1/id=388389451/sortby=mostrecent/json), [AlMosaly SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=438091943/sortby=mostrecent/json), [Pillars GB](https://itunes.apple.com/gb/rss/customerreviews/page=1/id=1559086853/sortby=mostrecent/json), [Just Pray US](https://itunes.apple.com/us/rss/customerreviews/page=1/id=6747154163/sortby=mostrecent/json), [Tarteel SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=1391009396/sortby=mostrecent/json).
- **Pooled across 1,500 low-star reviews:** ads 30%, subscription/paywall/price 19%, bugs/performance 7%, notification/adhan failure 6%, accuracy 4% (inflated by Tarteel's recitation-detection "incorrect"), explicit bloat 2%, privacy 1%.
- **Share of 1–2★ reviews by app** ("Paywall" covers subscription, paywall and price; "Perf" covers bugs and performance):

  | App (storefront, n low★) | Ads | Paywall | Perf | Notif | Bloat | Privacy |
  |---|---|---|---|---|---|---|
  | Muslim Pro US (52) | 67% | 15% | 8% | 4% | 4% | 2% |
  | Muslim Pro GB (65) | 71% | 26% | 5% | 3% | 0% | 2% |
  | Muslim Pro SA (101) | 61% | 19% | 8% | 2% | 2% | 2% |
  | AlMosaly US (81) / SA (36) | 75% / 75% | 14% / 8% | 2% / 3% | 2% / 6% | 1% / 3% | 2% / 0% |
  | Athan US (15) / SA (47) / GB (48) | 73% / 62% / 58% | 13% / 6% / 23% | 0 / 13% / 15% | 13% / 6% / 10% | 7% / 0 / 4% | 0–2% |
  | Athan Pro US (112) / GB (108) | 58% / 56% | 34% / 29% | 4% / 2% | 4% / 9% | 0–1% | 0% |
  | Pillars US (73) / GB (52) | 8% / 4% | 40% / 40% | 5% / 13% | 11% / 4% | 10% / 10% | 7% / 6% |
  | Just Pray US (24) / GB (10) | 4% / 0 | 38% / 70% | 17% / 20% | 0 | 0 | 12% / 10% |
  | FivePrayer US (23) / SA (30) | 0 / 3% | 17% / 17% | 9% / 23% | 9% / 0 | 0 | 4% / 0 |
  | Tarteel US (62) / SA (49) / GB (23) | 2% / 2% / 0 | 15% / 31% / 39% | 11% / 27% / 35% | 2–6% | 0–4% | 0–3% |
  | Salatuk SA (149, paid iOS) / US (62) | 0 | 13% / 10% | 2% | 11% / 19% | 0 | 0 |
  | Quran.com US (25) / GB (23) | 8% / 0 | 0 | 4% / 9% | 0–4% | 0–4% | 0 |
  | Athkar SA (29) / Ayah SA (24) / Ameen SA (29) | 3% / 0 / 3% | 7% / 17% / 3% | 0–3% | 3–7% | 0–3% | 0 |

- **Share of all reviews that are 1–2★:**
  - Highest: Salatuk SA 52%, Pillars US 23%, Athan Pro 22%, Muslim Pro SA 20%, Tarteel SA 20%
  - Lowest: Quran.com 5%, Ayah SA 5%, Athkar SA 6%, Ameen SA 6%

**Representative complaints (anecdotes, quoted from the feeds above)**
- **Ads during worship:** "We are reading Quran and while reading ads shows up" (Athan SA 1★, 2026-01-28); "it's an Islamic app why is it so commercial now??" (AlMosaly US 1★, 2025-07-20); "Very greedy app if you touch any button an ad comes first" (Muslim Pro GB 1★, 2026-12-13).
- **Inappropriate ads:** "Terrible inappropriate ads while trying to look up prayer times. Why is music blasting from the app when I open it at Fajr?!" (Athan Pro US 1★, 2026-10-01).
- **Paywalls and onboarding:**
  - "Pay to pray… Subscription for prayer may Allah punish you" (FivePrayer US 1★, 2026-09-09).
  - "You cannot access the app without signing up for a free trial and entering your credit card information" (FivePrayer US 1★, 2026-11-10).
  - "They make you fillout many many questions then ask you to pay $40 a year" (Just Pray US 1★, 2026-06-09).
  - "If you're making an app about prayer tracking I'm pretty sure you'd want to make it free. And teens who have no money…" (Just Pray GB 1★, 2026-02-22).
- **Blockers misfiring:** "Locked all my apps and won't open… I NEED THEM" (FivePrayer SA 1★, 2026-11-30). "now I can't even skip a prayer for emergency situations, I don't want to lie about praying by swearing!" (FivePrayer SA 2★, 2026-10-03).
- **Bloat (mostly Pillars 2026, plus one AlMosaly review):** "Dont like the app and full of ads and very cluttered with lots of unnecessary things" (AlMosaly SA 1★, 2026-12-15). "معقد وفي خيارات كثيرة ويتطلب تسجيل دخول" ("complicated, too many options, requires login", AlMosaly US 1★, 2026-01-14).
- **Notifications/adhan:** "How i pay for a program for Azan with no Azan sound?" (Salatuk SA 1★, 2026-12-08). "I have all the alerts turned off… I still regularly get unwanted announcements about giving sadaqa or news items" (Athan US 4★, 2026-11-19).
- **iOS adhan limit:** apps say the platform limits it. AlMosaly's developer replied that "Apple limits how long alert sounds can play, so the full Adhan can only be heard by opening the app" — [App Store SA](https://apps.apple.com/sa/app/-/id438091943). Salatuk states the same limit — [App Store](https://apps.apple.com/us/app/salatuk-%D8%B5%D9%84%D8%A7%D8%AA%D9%83/id686077611).
- **Privacy:** "uses anti-patterns to make you enable 'Always On' location tracking" (Pillars US 1★, 2026-05-15). "Why do you keep asking to enable my location always? I like my privacy" (Pillars GB 1★, 2026-02-21).

**Privacy incidents (documented)**
- **Muslim Pro → X-Mode → US military contractors (Nov 2020).** Apple and Google reportedly banned X-Mode afterwards — [Vice](https://www.vice.com/en/article/muslim-pro-location-data-military-xmode), [Al Jazeera](https://www.aljazeera.com/news/2020/11/17/report-us-military-buying-location-data-on-popular-muslim-apps).
- **Salaat First (Jan 2021).** Reported "recording and selling delicate location data to a third-party data broker". The app was pulled from both stores — [ABC7, 2021-01-14](https://abc7news.com/salaat-first-prayer-app-pulled-privacy/9633765/).
- **Al-Moazin Lite, Qibla Compass and other prayer apps (Mar–Apr 2022).** Removed from Google Play over the Measurement Systems SDK, which harvested precise location, phone numbers and emails. Reported reach was ~10M+ downloads; some apps returned after removing the SDK — [TechRadar](https://www.techradar.com/news/us-defense-contractor-planted-dozens-of-malicious-apps-on-google-play), [Tempo](https://en.tempo.co/read/1582040/google-drops-11-apps-for-stealing-users-data-muslim-prayer-apps-included).
- **2026 privacy labels.** Many top apps still declare tracking: Muslim Pro (location + identifiers), Just Pray (location, identifiers, usage), FivePrayer (identifiers), AlMosaly (identifiers + usage), Ameen (advertising identifiers) — [Muslim Pro](https://apps.apple.com/us/app/muslim-pro-quran-prayer-times/id388389451), [Just Pray](https://apps.apple.com/us/app/just-pray-track-muslim-prayer/id6747154163), [FivePrayer](https://apps.apple.com/us/app/fiveprayer-pray-on-time/id6755536905), [AlMosaly](https://apps.apple.com/sa/app/-/id438091943).

### Inferences
- **Users accept breadth when it is free and quiet.** The complaint hierarchy is "commercial intrusion > reliability > everything else". Athkar, Ayah, Ameen and Quran.com are all broad, and their complaint rates are low. Bloat becomes salient when it gates the core job (Pillars' questionnaire and paywall before prayer times).
- **Privacy is a values-driven switch trigger, not a common review topic.** It mattered enough to found Pillars and to appear in "switched because Muslim Pro sold data" comments ([Athan Helper review via AlternativeTo/App Store](https://apps.apple.com/us/app/athan-helper/id1267520042)). But it rarely appears in day-to-day star ratings. On-device and no-account is a credible differentiator for the minority who care, not a mass hook.
- **Notification reliability is a recurring technical failure point** across apps and is partly platform-constrained on iOS. A planner whose value depends on timely nudges inherits this risk.

### Gaps
- Reddit and Arabic X threads could not be fetched (Reddit blocks unauthenticated requests), so forum sentiment is missing. All quotes here are App Store reviews.
- Battery complaints were too rare to measure separately; they are merged into "performance".
- Google Play reviews were not sampled. Android users, the majority in many Muslim markets, may differ.

---

## 5. What users praise most

### Takeaway
The most consistent praise is for **no ads / free**, followed by **simplicity/clean design**, **widgets (especially lock-screen next-prayer)**, **accuracy**, and the **motivational effect of tracking/streaks**. In Saudi reviews, "بدون اعلانات" (no ads) is itself a headline reason for 5★.

### Cited Findings
- **Pillars:** "simple/clean/no ads"-type words appear in 26–31% of all reviews. Widgets are mentioned in 15–18% of reviews, mostly positively (my coding) — [review feed GB](https://itunes.apple.com/gb/rss/customerreviews/page=1/id=1559086853/sortby=mostrecent/json). Example: "NO ADS. Saves your streaks. Prayer times have been accurate so far" (GB 5★, 2026-07-07). "The lock screen widget is game changer" (US 5★, 2026-06-14).
- **Quran.com:** "Clean, Simple, Easy… No adds, no distractions, completely free" (US 5★, 2026-11-27); "people are making apps for business purposes even Quran apps. This app is nice and clean, with no ads" (US 5★, 2026-10-31) — [review feed US](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1118663303/sortby=mostrecent/json).
- **Ameen (SA):** "افضل تطبيق اسلامي يكفي انه بدون اعلانات" ("best Islamic app, it's enough that it has no ads", 5★, 2026-09-08). Another review praises Quran, athkar, prayer times, fatwas from senior scholars and Ehsan charity "بواجهة سهله… بدون اعلانات ومجاني" ("in an easy interface… no ads and free", 5★, 2026-10-25) — [review feed SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=6742055838/sortby=mostrecent/json).
- **Athkar:** "It's free there's no ads or in app payment that annoy you and it works with out internet" (GB 4★, 2023-11-10) — [review feed GB](https://itunes.apple.com/gb/rss/customerreviews/page=1/id=374050672/sortby=mostrecent/json).
- **Users switching apps over ads:**
  - "ad free alternatives like Sadiq are much better" (Muslim Pro GB 2★, 2026-12-11).
  - "فيه تطبيق مناراتي بدون اعلانات وممتاز" ("there's the Manarati app, no ads, excellent", AlMosaly SA 1★, 2026-12-14).
  - Feeds: [Muslim Pro GB](https://itunes.apple.com/gb/rss/customerreviews/page=1/id=388389451/sortby=mostrecent/json), [AlMosaly SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=438091943/sortby=mostrecent/json).
- **Breadth praised when free:** "it has everything you ever need all in one place… The only flaw… a lot of advertisements" (AlMosaly 2025-04-02) — [App Store SA](https://apps.apple.com/sa/app/-/id438091943). "Other apps have… fewer features so that you need several apps, but this has most of what I need" (Athan US 5★, 2026-12-09) — [review feed US](https://itunes.apple.com/us/rss/customerreviews/page=1/id=505858403/sortby=mostrecent/json).
- **Pro-focus voice:** "A prayer app should be simple and shouldn't have everything related to Islam in one app" (Pillars 2024-03-10) — [App Store US](https://apps.apple.com/us/app/-/id1559086853).
- **Accountability/enforcement praised by those who choose it:** "it helps create accountability" (Just Pray) — [App Store](https://apps.apple.com/us/app/just-pray-track-muslim-prayer/id6747154163). "it also made me pray on time" (FivePrayer) — [App Store](https://apps.apple.com/us/app/fiveprayer-pray-on-time/id6755536905).

### Inferences
- **Users hold two coherent views at once.** "All-in-one is convenient" (Athan, AlMosaly) and "a prayer app should be simple" (Pillars) are both common. What unites them is low friction to the core job: next prayer time visible instantly (widget), no ads, no forced steps. Depth hidden behind a fast core seems tolerated; depth in front of the core does not.
- **The lock-screen/home-screen widget is the single most-praised feature** in the Western tracker segment, and paywalling it triggered backlash.

### Gaps
- I did not quantify praise themes for Arabic-language reviews as finely as complaints. The Arabic regex coverage of praise words was limited.

---

## 6. How apps handle menstruation (excused), travel (qasr/jam'), illness, and missed (qada) prayers, and how users react

### Takeaway
A menstruation "pause/excused" mode is now standard in serious trackers (Athan, Pillars, Muslim Habits, FivePrayer, Niya, Deen Tracker), mostly framed as "don't break my streak". Qada handling is common in small trackers and rare in incumbents. Travel modes exist mostly as prayer-time-location features or in-flight times, with only one shortening (qasr) feature found. Illness is almost never modeled; users ask for it. Women react positively to period modes but object to (a) streak framing, (b) wording like "a break from prayer", and (c) blockers that force them to swear they prayed while excused.

### Cited Findings
**Menstruation**
- **Athan ("Athan Pink", 2022):** "Mark your Prayers 'Excused' during periods". Users can set a start date and period length so that "all your prayers will be marked 'excused'". It is pitched as keeping the "monthly Prayers Streak Badge without obstruction" — [IslamicFinder](https://www.islamicfinder.org/news/unlocking-new-athan-app-feature-for-muslimahs/amp/?language=en).
- **Pillars:** "Menstruation (pause) button that pauses tracking without breaking your streak" — [App Store US](https://apps.apple.com/us/app/-/id1559086853).
- **Muslim Habits Tracker:** a free "Women Mode", where "Period days pause prayer and fasting goals so they aren't marked as missed, and streaks are protected" — [App Store](https://apps.apple.com/app/id6741549316).
- **Other apps:**
  - Niya lets users "pause Niya during menstruation" — [App Store](https://apps.apple.com/app/id1668179563).
  - Deen Tracker offers "privacy-first period tracking", kept on device — [App Store](https://apps.apple.com/app/id6756148134).
  - Dedicated Muslim period trackers exist: Niswah, Nisaa, Sila, Afifa, MyHayd — [Nisaa](https://apps.apple.com/us/app/id6756938661), [Sila](https://apps.apple.com/app/id6760947127), [MyHayd](https://apps.apple.com/us/app/myhayd-app/id6739942459).
- **User reactions (anecdotes):**
  - **Positive:**
    - "as a woman, the menstrual on feature to pause prayers" (Pillars US 5★, 2026-04-06).
    - "it has an option for women who cannot pray during menstruation… it helps women track their prayers honestly" (FivePrayer US 5★, 2026-06-23).
    - Athan has "a section for those on their period", which the reviewer "found in no other app" (2024) — [App Store US](https://apps.apple.com/us/app/-/id505858403).
  - **Negative or requests:**
    - "it makes it seem like I miss prayers regularly but I'm actually just on my period… Would be nice to not lose a streak because of nature" (Athan GB 4★, 2022-04-01).
    - "There should be a way we can mark that we are excused" (Athan US 2021) — [App Store](https://apps.apple.com/us/app/-/id505858403).
    - "It forces you to click off a prayer that you have offered, but it is not giving me the option to say I can't pray today" (Just Pray US 5★, 2026-02-15).
    - **FivePrayer, Saudi Arabia:**
      - "طفشني وانا في فترة الحيض وكل ما احط يرجع يقفل علي لازم احلف اني صليت" ("I'm fed up: during my period it keeps locking me out and I have to swear I prayed", 1★, 2026-05-19).
      - "لاتكتبو استراحة من الصلاه وقت الحيض… لما نبغى نستريح بنصلي مو العكس" ("don't write 'a break from prayer' for menstruation… when we want rest we pray, not the reverse", 5★, 2026-05-12).
      - Feed: [review feed SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=6755536905/sortby=mostrecent/json).
    - An Athan reviewer disputed the app's menstruation FAQ content on fiqh grounds (via search summary of the App Store page) — [Athan App Store](https://apps.apple.com/app/apple-store/id505858403).

**Qada (missed prayers/fasts)**
- **Small trackers that ship qada:**
  - Muslim Habits Tracker: free Qada tracker for make-up fasts — [App Store](https://apps.apple.com/app/id6741549316).
  - Istiqamah: a qaza balance with a daily target and an estimated clear date — [Google Play](https://play.google.com/store/apps/details?id=com.salattracker).
  - Salah Journal "automatically adds unchecked prayers to your Qada list" — [App Store](https://apps.apple.com/us/app/-/id6747736982).
  - Tqwa auto-adds missed prayers and fasts — [App Store](https://apps.apple.com/app/id6757415815).
  - Qadaa Tracker — [App Store](https://apps.apple.com/us/app/id6749168559).
  - Pillars has a fasting tracker that logs "missed fasts with a reason, then mark them off when made up" — [App Store US](https://apps.apple.com/us/app/-/id1559086853).
- **Requests (anecdotes):**
  - "Can there be an option for us to still click that we did Qada?" (FivePrayer, 2026-07-04) — [App Store](https://apps.apple.com/us/app/fiveprayer-pray-on-time/id6755536905).
  - A Saudi user is confused about "missed" vs "made up": "احيانا اضيع ما بين فاتتني صلاة او قضيتها" ("sometimes I get lost between 'I missed a prayer' and 'I made it up'", FivePrayer SA 5★, 2026-09-30) — [review feed SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=6755536905/sortby=mostrecent/json).
- **Traction:** dedicated qada apps on Android sit at 1K–5K installs — [Qaza Tracker](https://play.google.com/store/apps/details?id=com.codehunktechnology.qazatracker), [Qada: Missed Prayer Tracker](https://play.google.com/store/apps/details?id=com.kazatakip.namaztakip).

**Travel**
- **Shortening:** Al-Adhan has a "Traveling Mode" that shortens prayers, automatic by distance from home or manual — [App Store](https://apps.apple.com/app/id6475015493). I found no app that explicitly handles combining (jam') in tracking.
- **Travel-time features:** AlMosaly has a "Traveler" feature with in-flight prayer times — [App Store SA](https://apps.apple.com/sa/app/-/id438091943). Salah OnBoard has a Flight Mode — [App Store](https://apps.apple.com/app/id6758308214). Simple Prayer removed its travel mode ("travel mode is gone for now") — [Google Play](https://play.google.com/store/apps/details?id=app.simpleprayer).
- **Requests:**
  - "لو يضيفو ميزة للسفر (الجمع)" ("if only they'd add a travel feature (combining)", FivePrayer SA 5★, 2026-08-17).
  - "for the summer it would have been cool to have a travel mode" (FivePrayer US) — [App Store](https://apps.apple.com/us/app/fiveprayer-pray-on-time/id6755536905).
- **Praise:** users praise travel-time accuracy (Athan GB, Salatuk US) — [review feed GB](https://itunes.apple.com/gb/rss/customerreviews/page=1/id=505858403/sortby=mostrecent/json).

**Illness**
- I found no app with an explicit sick/illness state. One user asks for it: "أتمنى إضافة سبب آخر للقضاء، وهو المرض" ("I wish you'd add another reason for qada: illness", FivePrayer US 4★, 2026-07-29) — [review feed US](https://itunes.apple.com/us/rss/customerreviews/page=1/id=6755536905/sortby=mostrecent/json).

### Inferences
- **Mizan's Excused/Sick/Travelling states are unusually complete** next to the market. Menstruation handling is table stakes; travel and illness states are rare and explicitly requested, in Arabic too.
- **Users reward excused states that remove pressure; how a mode is framed decides its reception.** Streak-preserving pause modes, "break from prayer" wording and swear-to-unlock blockers each drew objections. This supports Mizan's rule of never asking a reason and keeping excused states out of summaries.

### Gaps
- I found no app documentation describing how any tracker treats prayers during travel in its streak/summary logic, beyond Al-Adhan's shortening.
- I found no data on how many users enable period modes.

---

## 7. Streaks, gamification and points in prayer trackers: praise or backlash? Scholarly or community criticism?

### Takeaway
Streaks are widely used and generally praised by users who opt in, as motivation and consistency. Backlash centres on streak loss (accidental taps, sync bugs, periods), the commercial tactics around them, and social pressure. Heavier gamification is spreading: Muslim Pro's purchasable virtual currency, Just Pray's "garden of deeds" and on-time/late labels, family leaderboards in HalalYouNeed. I found no Saudi fatwa ruling specifically on prayer-streak apps. The closest scholarly material concerns counting hasanat (reported as disliked by some of the salaf, since acceptance is unseen) and riya, plus academic and community essays raising ikhlas (sincerity) concerns.

### Cited Findings
- **Praise (anecdotes):**
  - "keep track of your prayer streaks!" (Pillars US 5★, 2026-10-02).
  - "This app has helped motivate me to pray everyday… Saves your streaks" (Pillars GB 5★, 2026-07-07).
  - "gives your a streak for reading Quran daily, it's a very fruitful way" (Muslim Pro GB 5★, 2026-11-24).
  - Feeds: [Pillars US](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1559086853/sortby=mostrecent/json), [Muslim Pro GB](https://itunes.apple.com/gb/rss/customerreviews/page=1/id=388389451/sortby=mostrecent/json).
- **Streak-loss anger (anecdotes):**
  - "I had a very long streak and I accidentally pressed missed a prayer and now I have no streak there should be a undo" (FivePrayer US 1★, 2026-07-29).
  - "I've lost my streaks through no fault of mine" (Muslim Pro GB 4★, 2026-08-02).
  - "if you don't read for one day even for 90 days you still lose your streak" (Tarteel US 5★, 2024-10-15).
  - Feeds: [FivePrayer US](https://itunes.apple.com/us/rss/customerreviews/page=1/id=6755536905/sortby=mostrecent/json), [Tarteel US](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1391009396/sortby=mostrecent/json).
- **How common:** streak mentions appear in ≤2% of reviews for any app (my coding). It is a minor theme compared with ads and paywalls.
- **Heavier gamification on the market:**
  - **Muslim Pro Stars & Crescents:** virtual currency for "daily acts of practice", with purchasable Crescents — [Help Center FAQ](https://support.muslimpro.com/hc/en-us/articles/38833177486617-Quest-Frequently-Asked-Questions-FAQ).
  - **Just Pray:** "Garden of deeds", "on time or late" marking, circles — [App Store](https://apps.apple.com/us/app/just-pray-track-muslim-prayer/id6747154163).
  - **Athan:** monthly streak/punctuality badges — [IslamicFinder](https://www.islamicfinder.org/news/unlocking-new-athan-app-feature-for-muslimahs/amp/?language=en).
  - **HalalYouNeed:** "family leaderboards where users see who's earning the most stars" — [HalalYouNeed](https://halalyouneed.com/), [App Store](https://apps.apple.com/ca/app/halalyouneed/id6758355562).
  - **Disclaimers by some apps:** a streak tracker says a streak "is a diagnostic tool, not a measure of your worth before Allah" — [Salah Streak site](https://salah-streak.vercel.app/).
- **Scholarly / religious material (reported, not ruled on here):**
  - An IslamQA Arabic answer on counting hasanat (e.g., letters of the Quran × 10) notes some salaf disliked it. It says the specific reward is a promise but is established for a person only through acceptance, which is unseen — [IslamQA 247769](https://islamqa.info/ar/answers/247769). IslamQA is not on the user's Saudi-only source list (Ibn Baz / Ibn Uthaymeen / Permanent Committee). I am reporting it as what the market/community reads, not as a ruling.
  - A peer-reviewed Al-Azhar-affiliated fiqh study on modern counting tools (including smart apps) leaned toward permissibility — [JFSLT article](https://jfslt.journals.ekb.eg/article_412024.html).
  - IslamQA answers on electronic rak'ah counters and electronic tasbih — [179996](https://islamqa.info/ar/answers/179996), [128914](https://islamqa.info/ar/answers/128914).
  - Riya defined as "showing off our 'ibadah… with the hope to be praised by others", in a study of Indonesian online piety anxieties — [PMC6044233](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC6044233/).
- **Community/essay criticism:**
  - "Excessive focus on external rewards can weaken this intention [ikhlas]" (on gamified Islamic education) — [Sidr Productions](https://www.sidr.productions/gamification-in-islamic-education-a-blessing-or-distraction/).
  - Praise for an app that refused the attention-economy logic to "maximise sessions, gamify engagement" — [The Policy Minaret](https://thepolicyminaret.substack.com/p/building-for-the-ummah).
  - An HCI paper notes that streak counters "can motivate spiritual consistency" — [Taylor & Francis 2025](https://www.tandfonline.com/doi/full/10.1080/10447318.2025.2595545) (paywalled; only an abstract-level summary was seen).

### Inferences
- **Streaks are not the backlash trigger; the commercial stack around them is.** The breakout trackers' monetization is tied to streak and blocker mechanics. Mizan's red lines (no points, no worship rewards, no headline obligatory-prayer streak) put it against the current growth playbook. The upside is that this matches the stated discomfort of a vocal minority and the ikhlas framing in Islamic commentary.
- **Streak resets are a known pain point.** The common user complaint is losing a streak through accident, bug or an excused state. A design with no headline prayer streak sidesteps this entire class of complaint.

### Gaps
- I found no fatwa from Ibn Baz, Ibn Uthaymeen or the Permanent Committee specifically on worship-tracking apps, streaks or gamification. The closest sources above are from other bodies.
- I found no quantitative study of whether gamified Muslim trackers retain better than non-gamified ones.

---

## 8. Market size: Muslim population, smartphones, MENA/Saudi app market, religion category, Ramadan spikes

### Takeaway
There are about 2.0 billion Muslims (26% of the world, 2020), with 59% in Asia-Pacific and roughly 1 in 5 in MENA. MENA mobile-internet connectivity is about 48% of the population (2025), with a 49% usage gap. The GCC is far ahead, with 95% of connections expected on 5G by 2030. Ramadan multiplies Muslim-app downloads several-fold in MENA. I found no reliable public figure for the total "Muslim app market"; the closest comparable is Christian prayer app Hallow, at about $40M net revenue in 2025.

### Cited Findings
- **Population:** Muslims were ~2.0 billion in 2020 (up from 1.7B in 2010), 26% of the world population. 59% live in Asia-Pacific; Muslims are 94% of MENA's population — [Pew Research, 2025-06-09](https://www.pewresearch.org/religion/2025/06/09/muslim-population-change/). Pew projects 80% growth in the global Muslim population between 2020 and 2070 — [Pew, 2026-11-18](https://www.pewresearch.org/religion/2026/11/18/the-future-of-the-global-muslim-population-2/markdown).
- **Connectivity:**
  - **MENA 2025:** 48% connected to mobile internet, 49% usage gap, 3% coverage gap.
  - **GCC:** 103M; 5G expected at 95% of connections by 2030. Other MENA countries stay below the global average — [GSMA Mobile Economy MENA 2026 infographic](https://www.gsma.com/solutions-and-impact/connectivity-for-good/mobile-economy/wp-content/uploads/2026/11/ME_2026_Infographic_MENA_WEB.pdf).
  - **2025 edition:** 308M mobile internet users in MENA — [TelecomLead summary of GSMA MENA 2025](https://telecomlead.com/4g-lte/mobile-economy-mena-2025-ten-key-takeaways-shaping-the-regions-digital-future-123622).
- **Middle East app spending in Ramadan 2025:**
  - $1.70B in-app purchase revenue (+18.6% YoY), sessions +15% (AppsFlyer); no religion-category breakout — [Khaleej Times, 2025-04-02](https://www.khaleejtimes.com/business/middle-east-mobile-app-revenues-top-17-billion-during-ramadan?amp=1).
  - Adjust: gaming installs +24% during Ramadan 2025 vs the year's average — [Adjust](https://www.adjust.com/blog/ramadan-app-trends/).
- **Ramadan spikes for Muslim apps (weekly downloads, Middle East):**
  - Q1 2024: Quran Majeed 15.6K → 113.2K, Muslim Muna 36.4K → 156.4K, WeMuslim 61.6K → 192.9K — [Sensor Tower](https://sensortower.com/blog/2024-q1-unified-top-5-lifestyle-units-mid_east-600b3087241bc16eb8090944).
  - Q1 2025 iOS Books peaks: offline Quran app 83.7K, Khatmah 81.1K, Tarteel 46.7K — [Sensor Tower](https://sensortower.com/blog/2025-q1-ios-top-5-books-units-mid_east-6042071f241bc16eb8c33b77).
  - Quran.com says users roughly double in Ramadan, expecting 11M monthly users — [Quran Foundation](https://quran.foundation/year-in-review/2025).
- **Faith-app comparable (Christian):** Hallow is estimated at ~$40M net revenue in 2025 and ~280K downloads per month. On Ash Wednesday 2026 it had ~263K downloads, about 25x a normal day. It has raised $105M (Appfigures estimates) — [Appfigures, 2026-02-24](https://appfigures.com/resources/insights/hallow-lent-surge-prayer-app-revenue).
- **Muslim Pro revenue:** modeled by a third party at "$1M+ monthly" — [AppGoblin](https://appgoblin.info/apps/388389451). Unverified.

### Inferences
- **Total installs reach hundreds of millions, but monetization is thin.** Muslim Pro is >100M on Play alone, and Salatuk, WeMuslim and Quran.com are each 50M+ on Play. The largest Muslim app appears to earn far less than Hallow, a single Christian app, which is consistent with users' strong hostility to paying for worship (see §4).
- **The 18–40 Arabic + English target overlaps the two highest-value segments:** Gulf (high connectivity and spend) and Western diaspora (privacy-sensitive, pays for Pillars/Tarteel). Ramadan is the dominant acquisition window.

### Gaps
- I found no public "religion app category" total for MENA or globally (Sensor Tower and data.ai category totals are paywalled).
- I found no Saudi-specific smartphone penetration figure in accessible GSMA material. The country tables are behind GSMA Intelligence login.
- I found no Pew figure for Muslim smartphone ownership specifically.

---

## 9. Pricing: what Muslim apps charge and how (context only)

### Takeaway
Pricing is mostly ads plus a "remove ads / premium" subscription (incumbents), or subscription-first behind onboarding (2025–26 trackers, Pillars 2026, Tarteel). Donation or waqf apps (Quran.com, Mawaqit, Greentech) and cheap ad-free subscriptions (Athkar SAR 32.99/year) get the best sentiment. Users repeatedly object to paying for worship features.

### Cited Findings

| App | Model | Prices (storefront) | Source |
|---|---|---|---|
| Muslim Pro | Ads + subscription | $12.99/mo, $34.99/yr; legacy No-Ads $14.99/yr | [App Store US](https://apps.apple.com/us/app/muslim-pro-quran-prayer-times/id388389451) |
| Athan (IslamicFinder) | Ads + subscription | $2.99/mo, $17.99/yr; Remove Ads $3.99 | [App Store US](https://apps.apple.com/us/app/-/id505858403) |
| AlMosaly | Ads + subscription | SAR 7/wk, 25/mo, 49.99/3 mo, 88/yr | [App Store SA](https://apps.apple.com/sa/app/-/id438091943) |
| Athkar (Fares Fares) | Subscription, ad-light | SAR 3.99/mo, SAR 32.99/yr | [App Store SA](https://apps.apple.com/sa/app/athkar-أذكار/id374050672) |
| Pillars | Free core + Premium (hard paywall in onboarding per 2026 reviews) | $11.99/mo, $49.99–59.99/yr, Family $87.90–104.99 | [App Store US](https://apps.apple.com/us/app/-/id1559086853) |
| Tarteel | Freemium subscription | $12.99/mo, $99/yr; $19.99/mo, $239.99/yr tier | [App Store US](https://apps.apple.com/us/app/-/id1391009396) |
| FivePrayer | Subscription (trial with card per reviews) | $2.99–5.99/wk, $9.99–49.99/yr, $99.99 lifetime | [App Store US](https://apps.apple.com/us/app/fiveprayer-pray-on-time/id6755536905) |
| Just Pray | Subscription | $3.99/wk, $8.99/mo, $39.99/yr, $99.99 lifetime | [App Store US](https://apps.apple.com/us/app/just-pray-track-muslim-prayer/id6747154163) |
| Muslim Habits Tracker | Freemium (2 habits free) | $1.99/mo, $6.99/yr, $15.99 lifetime | [App Store](https://apps.apple.com/app/id6741549316) |
| Barakah Planner | Freemium | Pro $2.99/mo | [App Store](https://apps.apple.com/us/app/-/id6756063623) |
| Salatuk (iOS) | Paid upfront | $2.99 / SAR 12.99 / EGP 199.99 | [lookup SA](https://itunes.apple.com/lookup?id=686077611&country=sa) |
| Quran.com | Donation, non-profit, ad-free | Free | [Quran Foundation](https://quran.foundation/) |
| Mawaqit | Non-profit/waqf, donations, no ads, "Data Not Collected" | Free | [App Store](https://apps.apple.com/FR/app/id1460522683) |
| Greentech Al Quran | Charity, no ads, no IAP | Free | [Google Play](https://play.google.com/store/apps/details?id=com.greentech.quran) |
| Ameen | No IAP listed; ad identifiers declared | Free | [App Store SA](https://apps.apple.com/sa/app/-/id6742055838) |

- **Hardship access:** FivePrayer gave a free subscription to a reviewer who said they could not afford it — [App Store](https://apps.apple.com/us/app/fiveprayer-pray-on-time/id6755536905). A search summary also said Tarteel's developer points users who can't afford premium to an "alim program", but I did not verify this on a primary page (see Gaps).
- **User sentiment on paying (anecdotes):**
  - "Pay to pray" (FivePrayer US 1★).
  - "ليش التطبيق سيئ… وفوقها ندفع فلوس ١٣ ريال" ("why is the app so bad, and on top of that we pay 13 riyals", Salatuk SA 1★, 2026-03-10).
  - "Shame on you guys, using religion to make money" (Pillars US 1★, 2026-09-24).
  - Feeds: [Salatuk SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=686077611/sortby=mostrecent/json), [Pillars US](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1559086853/sortby=mostrecent/json).

### Inferences
- **The users most praised for price are those on donation/waqf apps or very cheap, unobtrusive subscriptions.** Weekly plans and hard paywalls draw "money grab / using religion" language. This is context only: no business-model recommendation is made.

### Gaps
- I found no public conversion or ARPU figures for any Muslim app. Adapty's Pillars estimate (~$5K/month) is a third-party model.
- I have not verified Tarteel's hardship "alim program" on a primary page. It appeared only in a search-engine summary.

---

## 10. Where the gap is for a focused Muslim day planner / habit tracker

### Takeaway
Evidence points to an open gap for a **calm, ad-free, account-free, on-device, prayer-anchored daily companion in Arabic and English**. That gap is the opposite of both the ad-funded super-apps and the 2025–26 enforcement-plus-subscription trackers. The evidence does **not** show demand for a general-purpose Muslim planner. Every prayer-plus-tasks planner has near-zero traction, and none bundles medication or water. A "small excellent core" anchored on prayer, with the rest layered and hidden, is the profile that matches what users praise.

### Cited Findings
- **Unmet complaints:**
  - Ads are present in 50–75% of low-star reviews of every ad-funded incumbent. Paywall complaints run at 38–70% of low-star reviews for subscription-first trackers (Pillars, Just Pray) — §4 table (my coding of the [Apple review feeds](https://itunes.apple.com/us/rss/customerreviews/page=1/id=388389451/sortby=mostrecent/json)).
  - Explicit asks for focus ("kept their focus on prayer times", "A prayer app should be simple") come from users of the focused app that de-focused — [Pillars feed](https://itunes.apple.com/us/rss/customerreviews/page=1/id=1559086853/sortby=mostrecent/json), [App Store](https://apps.apple.com/us/app/-/id1559086853).
- **Unmet feature asks:** travel/jam' mode, illness as a qada reason, undo for mis-taps, excused handling without swearing or "break from prayer" wording — [FivePrayer feeds US/SA](https://itunes.apple.com/sa/rss/customerreviews/page=1/id=6755536905/sortby=mostrecent/json), [Athan](https://apps.apple.com/us/app/-/id505858403).
- **Privacy:** most top apps still declare tracking identifiers. Pillars, the privacy brand, now declares analytics collection, and 2026 reviewers call its questionnaire invasive — [Pillars App Store](https://apps.apple.com/us/app/-/id1559086853), [Muslim Pro](https://apps.apple.com/us/app/muslim-pro-quran-prayer-times/id388389451). Mawaqit is the notable "Data Not Collected" app — [App Store](https://apps.apple.com/FR/app/id1460522683).
- **Market structure:**
  - **Saudi Arabia:** Arabic-first apps dominate (Athkar, AlMosaly, Ayah, Golden Quran, Khatmah, Ameen), and Western brands are weak there (Pillars: 169 SA ratings).
  - **Ameen proved fast Saudi traction in 2025–26:** 16K SA ratings, ad-free praise, scholar fatwas, Ehsan charity — [lookup](https://itunes.apple.com/lookup?id=6742055838&country=sa).
  - **FivePrayer proved a tracker can reach SA top-5 Reference within ten months** — [SA RSS](https://itunes.apple.com/sa/rss/topfreeapplications/limit=15/genre=6006/json).
- **No traction for planner bundles:** Barakah Planner, Deen Focused, MyWaqt, Naseej, Muslim Life Checklist and Jadwal each have 0–16 ratings or ≤10+ installs (§3).

### Inferences
(Interpretation, not evidence.)
- **Acquisition must start from prayer.** Users search for a prayer app; no one searches for a Muslim planner. Every non-prayer domain (work blocks, intake, tasks, Hijri content) is unproven as an acquisition driver. Prayer reliability (accurate times, reliable adhan and notifications, a lock-screen next-prayer widget) is table stakes, and a failure there dominates low-star reviews once ads are absent (Salatuk SA).
- **Depth itself is not what users punish; friction before the core job and commercialization are.** Apps with large hidden depth (Athkar, Ayah, Ameen, Athan) keep complaint rates low when the first screen is instant and ad-free. This supports **layering** (a fast prayer-anchored core, with depth revealed progressively or opt-in) over either "keep all depth visible" or "cut everything".
- **Mizan's red lines are a real differentiator, but they cut against what currently drives growth.** No points, no shame, no rewards for worship, and the queue always ends are differentiators against Muslim Pro (purchasable currency), Just Pray ("late" labels, garden of deeds) and FivePrayer (streak resets, swear-to-unlock). But the 2025–26 breakouts grew on enforcement (blockers), social nudges, streaks and paid acquisition-style onboarding. A no-gamification app must find another reason for "people who don't move until nudged" to keep coming back. Evidence suggests the respectful nudge (well-timed notifications and a lock-screen presence) is that lever, but this is unproven.
- **Excuse states are a credible differentiator,** especially framed without a reason and without summaries. Users explicitly request travel and illness handling, and women object to the current framings.
- **Intake (medication and water) is the least evidenced domain.** No Muslim app does it, and nothing in reviews asks for it. If kept, it is better treated as a layer than as a core pillar. The Hijri-season content domain is already well served for free by Athkar, AlMosaly and Ameen in the Saudi market.

### Gaps
- I have no retention, DAU/MAU or churn data for any focused tracker, so I can't say whether focus beats breadth on retention, only on sentiment.
- There is no direct evidence on whether Arabic-speaking 18–40 users want a planner at all, as opposed to a prayer app. Reddit and Arabic X anecdotes could not be collected (blocked).
- Whether "no gamification" hurts or helps retention among the "not yet consistent" target is untested in the Muslim market.
