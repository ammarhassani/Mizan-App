# Season and Quran content check (2026-12-14)

**What this is.** A check of every worship card that Mizan ships with: the weekly, monthly and annual season cards, and the Quran wird path. For each card I checked four things:

1. **Reference:** does the hadith or ayah at that number say what the card relies on?
2. **Grading:** what do the allowed scholars say about the practice?
3. **Wording:** does the Arabic or English promise more than the evidence supports, or get the timing wrong?
4. **Rule fields:** are the days, guards and limits right?

**Sources.** Rulings and gradings come only from Sheikh Ibn Baz (binbaz.org.sa) and Sheikh Ibn Uthaymeen (binothaimeen.net). I did not reach a usable al-Lajnah ad-Da'imah page on alifta.gov.sa, so no Lajnah ruling is quoted here. Hadith **numbers** were checked against sunnah.com (see "How the checking was done" at the end).

**Files checked.**
- `assets/content/seasons/weekly.json` (5 cards)
- `assets/content/seasons/monthly.json` (2 cards)
- `assets/content/seasons/annual.json` (7 cards)
- `assets/content/paths/quran_wird.json` (1 path)

The copies under `prototype/assets/content/` are **byte-for-byte identical** to these four files. Every fix below must be made in both places.

**Result.** I checked 15 cards. 12 need a fix: 9 must be fixed and 3 are minor.

---

## Summary table

| card id | reference OK? | grading (allowed scholars) | wording OK? | rule fields OK? | fix needed |
|---|---|---|---|---|---|
| `kahf_friday` | **No.** "Sahih al-Jami 6470" is from al-Albani's grading book. That is not an allowed source, and I could not confirm the number on dorar or sunnah.com. | Recommended. Ibn Baz says the hadiths are weak but strengthen each other, so acting on them is good. Both scholars say it is read on Friday **daytime**, not Friday night. | Yes | **No.** The card stays open after Maghrib on Friday, which is already Saturday's night. | **Yes (must)** |
| `fast_monday` | Yes, Tirmidhi 747 | Sunnah, established practice (Ibn Baz). I found no allowed-scholar grading of Tirmidhi 747 itself. | Yes | **Partly.** Nothing stops the card in the second half of Sha'ban. | **Yes (must)** |
| `fast_thursday` | Yes, Tirmidhi 747 | Same as Monday | Yes | **Partly.** Same Sha'ban gap. | **Yes (must)** |
| `suhoor_monday` | Yes, Bukhari 1923 | Suhoor is Sunnah (Ibn Baz) | Yes | **Partly.** Same Sha'ban gap. | **Yes (must)** |
| `suhoor_thursday` | Yes, Bukhari 1923 | Suhoor is Sunnah (Ibn Baz) | Yes | **Partly.** Same Sha'ban gap. | **Yes (must)** |
| `ayyam_al_beed` | Yes, Tirmidhi 761 | Recommended; the 13th, 14th and 15th are best (Ibn Baz). Tirmidhi called the hadith hasan. | Yes | Yes. The 13th of Dhul Hijjah is already blocked. | No (one optional improvement) |
| `new_moon` | **No.** The number is right (the crescent du'a), but the card says nothing about a du'a, and Ibn Baz says that du'a is not established from the Prophet ﷺ. | Du'a: chain weak; Ibn Baz says there is no harm in saying it | Yes (neutral) | Fine for a card that only informs. It would be the wrong time if a du'a is added. | **Yes (must)** |
| `ramadan_fast` | **Partly.** 2:183 commands fasting but does not name Ramadan. Ramadan is named in 2:185. | Obligatory (Ibn Baz) | Yes | Yes | Yes (minor) |
| `last_ten_night` | Yes, Bukhari 2017 | Laylat al-Qadr is in the last ten; the odd nights are stressed more (Ibn Baz) | Yes | Yes. It starts at Maghrib of the 20th, which is the night of the 21st. | No |
| `eid_taper` | **No.** Muslim 1164 is the six-days-of-Shawwal hadith, not about Eid or keeping a habit. | Keeping up a small deed is better than doing a lot and stopping (Ibn Baz) | Yes | Yes | **Yes (must)** |
| `shawwal_six` | Yes, Muslim 1164 | Recommended, any days of Shawwal, together or apart. Make up Ramadan first (Ibn Baz); without the make-up, the special reward of the six is not reached (Ibn Uthaymeen). | **No.** There is no "make up Ramadan first" line. | Yes (days 2–30, at most 6) | **Yes (must)** |
| `dhul_hijjah_ten` | **Partly.** Both references are real, but Bukhari 969 is missing. That is the evidence Ibn Baz actually relies on. | Recommended (Ibn Baz). The "scholars differ" flag is fair. | Yes | Yes (days 1–8) | Yes (minor) |
| `arafah` | Yes, Muslim 1162 | Recommended for those not on Hajj. Ibn Baz says a pilgrim may **not** fast it. | **No.** It does not say "not for pilgrims". | **Partly.** A travelling user still sees it, marked optional. | **Yes (must)** |
| `ashura` | Yes, Muslim 1134 | Recommended, with a day before or after (Ibn Baz) | **Partly.** The title "Ashura" also shows on the 9th. | Yes (9th and 10th) | Yes (minor) |
| `quran_wird` | Yes, Abu Dawud 1394 and Bukhari 5052 | Best not to finish in under 3 days; a week is better (Ibn Baz) | Yes | Yes. The 201 pages a day cap keeps a khatma above 3 days. | No |

No card promises a reward as certain, says a deed was "accepted", or counts hasanat. That red line is clean.

---

## Cards that need a fix

### 1. `kahf_friday`: wrong reference, and the card is open too late

**Now.**
- Reference: `"Sahih al-Jami 6470"`.
- Timing: this is a day card, so the app shows it from **Fajr on Friday until Fajr on Saturday**. After Maghrib on Friday it is already Saturday's night, yet the card is still open.

**Evidence.**
- Ibn Baz, *Majmu' al-Fatawa* 12/415. <https://binbaz.org.sa/fatwas/5173/حكم-قراءة-سورة-الكهف-في-ليلة-الجمعة-ويومها>
  > «... أحاديث لا تخلو من ضعف ...» «فالعمل بذلك حسن»
  > «أما قراءتها في ليلة الجمعة فلا أعلم له دليلًا» «وبذلك يتضح أنه لا يشرع ذلك»
- Ibn Baz, *Nur 'ala ad-Darb*. <https://binbaz.org.sa/fatwas/9398/تحديد-قراءة-سورة-الكهف-يوم-الجمعة>
  > «كل يوم الجمعة وقت، تقرؤها في أول النهار، أو في وسط النهار، أو في آخر النهار»
- Ibn Uthaymeen, *Fatawa Nur 'ala ad-Darb*, tape 204. This is the data feed behind that page on binothaimeen.net: <https://shekhapi.binothaimeen.net/lessons/audios/show/2dba550b-ee77-43f2-84c8-ecb3c73a2a0e/0/1>
  > «ورد حديث في فضل قراءتها يوم الجمعة لا ليلة الجمعة؛ ولهذا ينبغي للإنسان أن يقرأ سورة الكهف في يوم الجمعة والاحتياط أن يكون ذلك من بعد طلوع الشمس»
- Ibn Uthaymeen, *al-Liqa' ash-Shahri* 69: <https://shekhapi.binothaimeen.net/lessons/audios/show/3538b198-b026-4edb-9327-e6511f6841ac/0/1>
  > «لا، قراءة سورة الكهف يوم الجمعة ... لك من طلوع الشمس إلى غروب الشمس»

So both scholars say Friday **daytime** only. This also answers the question "Maghrib Thursday to Maghrib Friday?": the allowed scholars do **not** include Thursday night. The note on sunnah.com saying that Jumu'ah starts at Thursday's Maghrib is the site's own note, not from these scholars.

About the reference: Sahih al-Jami' is al-Albani's grading book, so it is outside the allowed sources. dorar.net was blocked, and sunnah.com does not carry that book, so I could not confirm the number. sunnah.com does carry the same Abu Sa'id hadith as **Mishkat al-Masabih 2175** (from al-Bayhaqi): <https://sunnah.com/mishkat:2175>.

**Replace with.**
- `references`: `["Mishkat al-Masabih 2175", "Ibn Baz, Majmu' al-Fatawa 12/415"]`
- Timing: show the card from **Fajr Friday until Maghrib Friday**, and hide it after Maghrib. Never show it from Thursday's Maghrib. (Ibn Uthaymeen's extra caution is to start after sunrise. Fajr is still within what Ibn Baz allows, so the choice is yours.) This needs a small engine change, because day cards currently end at the next Fajr.
- Optional line under the title:
  - EN: "Any time on Friday, until sunset."
  - AR: «في أي وقت من يوم الجمعة إلى غروب الشمس.»
- Do **not** add the "light between the two Fridays" promise as certain copy, because Ibn Baz calls these hadiths weak.

---

### 2–5. `fast_monday`, `fast_thursday`, `suhoor_monday`, `suhoor_thursday`: weekly fasts in the second half of Sha'ban

**Now.** These four cards prompt **every** user on every Monday and Thursday (and the night before), right up to the last day of Sha'ban. Their only guards are Eid, Tashriq and Ramadan.

**Evidence.**
- Ibn Baz, *Majmu' al-Fatawa* 15/384. <https://binbaz.org.sa/fatwas/12630/الجمع-بين-اذا-انتصف-شعبان-فلا-تصوموا-و-انه-يصل-شعبان-برمضان>
  On the hadith «إذا انتصف شعبان فلا تصوموا»:
  > «فهو صحيح ...» «والمراد به النهي عن ابتداء الصوم بعد النصف»
- Ibn Baz, *Nur 'ala ad-Darb*. <https://binbaz.org.sa/fatwas/16823/حكم-صيام-اخر-يوم-من-شعبان>
  > «إذا كان لك عادة تصوم الإثنين والخميس، وصادف آخر يوم الإثنين أو الخميس تصومه»
  > «أما يتطوع به لأجل رمضان لا. ينهى عن هذا.»
  He bases this on «لا تقدموا رمضان بصوم يوم ولا يومين، إلا رجل كان يصوم صومًا فليصمه».

In other words, someone who already fasts Mondays and Thursdays keeps going. Someone who does not should not **start** after the middle of Sha'ban. The app cannot tell these two people apart today.

**Replace with (a rule; the text stays the same).**
- From **16 Sha'ban to the end of Sha'ban**, show `fast_monday`, `fast_thursday` and the suhoor card for those days **only to a user who already fasts that day regularly**. A suggested test: they logged that weekday's fast at least twice in the four weeks before 16 Sha'ban. Hide the cards for everyone else.
- Put this in one shared guard (like the Eid/Tashriq guard), so it covers all four cards at once.

The references for these cards are correct: Tirmidhi 747 and Bukhari 1923.
- Ibn Baz on Monday and Thursday, <https://binbaz.org.sa/fatwas/7010/مشروعية-صيام-الاثنين-والخميس>:
  > «نعم، ثبت عن رسول الله ﷺ أنه كان يصوم الإثنين والخميس»
- On suhoor, <https://binbaz.org.sa/fatwas/4787/فضل-اكلة-السحور>:
  > «فلا ريب أن السحور سنة وقربة»

---

### 7. `new_moon`: the reference does not match the card

**Now.** The reference is `"Tirmidhi 3451"`. The title is "A new month begins" / «بداية شهر جديد». The card shows from Fajr on the 1st of every Hijri month.

**Evidence.**
- Tirmidhi 3451 (sunnah.com numbering) is Talha's du'a on seeing the crescent: <https://sunnah.com/tirmidhi:3451>. sunnah.com shows it as graded da'if (Darussalam); al-Tirmidhi called it hasan gharib.
- Ibn Baz, *Nur 'ala ad-Darb*. <https://binbaz.org.sa/fatwas/9004/دعاء-روية-الهلال>
  > «لم يثبت في هذا حديث عن النبي ﷺ» «فمن قالها فنرجو أن لا حرج عليه» «ولكن ليست ثابتة عن النبي ﷺ»
- Ibn Baz, commentary on Riyad as-Salihin, chapter on what to say on seeing the crescent: <https://binbaz.org.sa/audios/2691/391-من-باب-ما-يقال-عند-روية-الهلال>. He says «في سنده مقال», and that there is no harm in saying it.

The card itself makes no religious claim. It only says a new month has begun. So the reference points at a weak du'a that the card does not even show.

**Replace with (recommended: option A).**
- A. Keep the card as information only.
  - `references`: `["Quran 2:189"]`
  - The ayah: ﴿يَسْأَلُونَكَ عَنِ الْأَهِلَّةِ ۖ قُلْ هِيَ مَوَاقِيتُ لِلنَّاسِ وَالْحَجِّ﴾. The title stays as it is.
- B. If you want to show the du'a:
  - Keep `"Tirmidhi 3451"`.
  - Move the card to **Maghrib of the evening the month begins**. The crescent is seen then, not at the next Fajr.
  - Word it as optional, for example:
    - EN: "If you see the new crescent, you may say: …"
    - AR: «إن رأيت الهلال فلك أن تقول: …»
  - Never call it an established Sunnah.

---

### 8. `ramadan_fast` (minor): add the ayah that names Ramadan

**Now.** `"Quran 2:183"`. That ayah commands fasting, but it does not name the month.

**Evidence.**
- Ibn Baz, *Majmu' al-Fatawa* 15/167. <https://binbaz.org.sa/fatwas/11348/على-من-يجب-صيام-رمضان-وفضل-صيام-التطوع>
  > «يجب صوم رمضان على كل مسلم مكلف من الرجال والنساء»
  He cites al-Baqarah 183–185, including ﴿شَهْرُ رَمَضَانَ الَّذِيَ أُنزِلَ فِيهِ الْقُرْآنُ﴾.

**Replace with.** `references`: `["Quran 2:183", "Quran 2:185"]`. 2:185 contains ﴿فَمَن شَهِدَ مِنكُمُ الشَّهْرَ فَلْيَصُمْهُ﴾.

---

### 10. `eid_taper`: wrong hadith

**Now.** `"Muslim 1164"`. That is Abu Ayyub's hadith about the six days of Shawwal. It is already the reference of `shawwal_six`, and it says nothing about Eid or about keeping a habit going at a smaller amount. The spec describes this card as: "on Eid day, offer to keep one Ramadan habit at a smaller dose".

**Evidence.**
- Bukhari 6464 (sunnah.com: <https://sunnah.com/bukhari:6464>):
  > «وَأَنَّ أَحَبَّ الأَعْمَالِ إِلَى اللَّهِ أَدْوَمُهَا وَإِنْ قَلَّ»
- Ibn Baz, commentary on Riyad as-Salihin, chapter on keeping up deeds: <https://binbaz.org.sa/audios/2197/59-من-باب-المحافظة-على-الاعمال>
  > «فالمؤمن يحافظ على العمل ويجتهد في استمراره عليه حتى يبقى له أجره وإن كان نافلة»
  > «والمداومة ولو على القليل أفضل من فعلها تارة وتركها تارة»

**Replace with.**
- `references`: `["Bukhari 6464"]`
- If the card gets a line:
  - EN: "Keep one Ramadan habit going, even if small."
  - AR: «حافظ على عمل واحد من أعمال رمضان ولو كان قليلًا.»

---

### 11. `shawwal_six`: add "make up Ramadan first"

**Now.** The title is "Six days of Shawwal" / «ست من شوال», with no other text. The rules are correct: days 2–30 of Shawwal, at most 6.

**Evidence.**
- Ibn Baz, *Nur 'ala ad-Darb*. <https://binbaz.org.sa/fatwas/13192/وقت-صوم-ست-من-شوال-وحكم-تقديمها-على-القضاء>
  > «ولا حرج في صومها في أوله أو في وسطه أو في آخره» «ولا حرج أيضًا في صومها متتابعة أو متفرقة»
  > «الأفضل أن يبدأ بالصيام الذي قضاء الذي عليه؛ لأنه هو الفرض» «فالقول بالبداءة بالقضاء أولى وأحوط»
- Ibn Uthaymeen, *Fatawa Nur 'ala ad-Darb*, tape 175: <https://shekhapi.binothaimeen.net/lessons/audios/show/51857a41-19cc-4feb-979a-0db7ffb43f5e/0/1>
  > «تقديم الست على قضاء رمضان لا يحصل به الأجر الذي رتب النبي صلى الله عليه وسلم على صيامها بعد رمضان»

**Replace with (add a line; the title stays).**
- EN: "Make up any Ramadan days you owe first, then fast the six — in a row or apart, any days of Shawwal after Eid."
- AR: «ابدأ بقضاء ما عليك من أيام رمضان إن وُجد، ثم صم الستّ متتابعة أو متفرقة في أي أيام شوال بعد العيد.»

The line is general and shown to everyone, so it never reveals or asks about an excused state (red line 10).

---

### 12. `dhul_hijjah_ten` (minor): add the main evidence

**Now.** References `["Abu Dawud 2437", "Muslim 1176"]`, with `scholarsDiffer: true`. Abu Dawud 2437 says he ﷺ fasted the nine days. Muslim 1176 is Aisha saying she never saw him fasting the ten.

**Evidence.**
- Ibn Baz, *Majmu' al-Fatawa* 15/417. <https://binbaz.org.sa/fatwas/12791/الجمع-بين-لا-يدع-ثلاثا-صيام-العشر-و-لم-يصم-العشر>
  > «حديث حفصة فيه اضطراب، وحديث عائشة أصح منه»
  > «فيتضح من ذلك استحباب صومها في حديث ابن عباس، وما جاء في معناه»
  > «ولكن عدم صومه ﷺ العشر لا يدل على عدم أفضلية صيامها»
- So the ruling rests on Ibn Abbas's hadith, which is **Bukhari 969** (<https://sunnah.com/bukhari:969>). The spec (§ seasons) already names Bukhari 969, but the JSON left it out.

**Replace with.** `references`: `["Bukhari 969", "Abu Dawud 2437", "Muslim 1176"]`. Keep `scholarsDiffer: true`: the narrations do conflict, even though Ibn Baz's conclusion is that fasting these days is recommended.

---

### 13. `arafah`: say "not for pilgrims"

**Now.** The title is "Day of Arafah" / «يوم عرفة», with no other text. The app has no Hajj state. A travelling user still sees this card, marked optional.

**Evidence.**
- Ibn Baz, *Majmu' al-Fatawa* 15/405. <https://binbaz.org.sa/fatwas/12720/حكم-صوم-يوم-عرفة-للحاج-وغيره>
  > «أما الحاج فلا يجوز له أن يصوم يوم عرفة؛ لأن النبي ﷺ وقف في ذلك اليوم وهو مفطر»
  > «صوم يوم عرفة مستقل، وله فضل عظيم يكفر الله به السنة التي قبله والسنة التي بعده»

**Replace with (add a line; the title stays).**
- EN: "For those not on Hajj. Pilgrims at Arafah do not fast this day."
- AR: «لغير الحاج؛ أما الحاج فلا يصوم يوم عرفة.»

If you later add a line about its virtue, quote the Prophet's ﷺ own hopeful wording (Muslim 1162: «أحتسب على الله أن يكفر ...») rather than stating it as a promise (red line 3). Optional: let the user mark "I am on Hajj" to hide the card. That is your call.

---

### 14. `ashura` (minor): the title on the 9th

**Now.** The title "Ashura" / «عاشوراء» shows on **both** the 9th and the 10th, so on the 9th it names the wrong day.

**Evidence.**
- Ibn Baz, *Nur 'ala ad-Darb*. <https://binbaz.org.sa/fatwas/10252/الايام-التي-يستحب-صيامها-تطوعا>
  > «وهكذا صيام يوم عاشوراء، العاشر من المحرم، ويستحب أن يصوم قبله يومًا، أو بعده يومًا»
- Muslim 1134 is correct: the Prophet's ﷺ intention to fast the 9th. <https://sunnah.com/muslim:1134a>

**Replace with.**
- Title, EN: "Fast Ashura with a day before or after"
- Title, AR: «صيام عاشوراء ويومٍ قبله أو بعده»
- Optional: also offer the 11th, with days `[9, 10, 11]` and `"maxCompletionsInWindow": 2`. Then someone who missed the 9th is offered the 11th. One side effect: someone who missed both the 9th and 10th would see the 11th on its own. If that bothers you, keep `[9, 10]`.

---

## Cards that are fine (short notes)

- **`ayyam_al_beed`.** Tirmidhi 761 is correct.
  - Ibn Baz, <https://binbaz.org.sa/fatwas/10252/الايام-التي-يستحب-صيامها-تطوعا>:
    > «وإذا صامها أيام البيض كان أفضل، وهي اليوم الثالث عشر، والرابع عشر، والخامس عشر»
  - The 13th of Dhul Hijjah is already blocked. Ibn Baz agrees (*Majmu'* 15/379, <https://binbaz.org.sa/fatwas/12547/حكم-صيام-الثالث-عشر-من-ذي-الحجة-بنية-الايام-البيض>):
    > «ليس لوالدتك ولا لغيرها أن تصوم الثالث عشر من ذي الحجة»
  - Optional improvement: he adds «وإن شاءت أن تصوم السادس عشر أو غيره ... حتى تكمل الثلاثة أيام فذلك أفضل». You could add the 16th of Dhul Hijjah for that month only.
- **`last_ten_night`.** Bukhari 2017 is correct: «تحروا ليلة القدر في الوتر من العشر الأواخر من رمضان».
  - Ibn Baz (*Majmu'* 15/430, <https://binbaz.org.sa/fatwas/12972/ليلة-القدر-في-العشر-الاواخر-من-رمضان>):
    > «أوتار العشر آكد من أشفاعها» «فمن قامها جميعًا أدرك ليلة القدر»
  - The card runs from Maghrib of the 20th (the night of the 21st) to the night of the 30th, which is correct. It is not hidden while excused, which is also right: du'a and dhikr remain open.
- **`quran_wird`.** Abu Dawud 1394 («لم يفقه من قرأ القرآن في أقل من ثلاث») and Bukhari 5052 (the advice to finish in seven) are correct.
  - Ibn Baz (*Majmu'* 11/350, <https://binbaz.org.sa/fatwas/4364/اقل-مدة-يختم-فيها-القران>):
    > «والأفضل ألا يختم في أقل من ثلاثٍ، هذا هو الذي ينبغي حسبما جاءت به السنة، ولو في رمضان»
  - The 201 pages a day cap is 604 ÷ 3 rounded down. It actually makes the fastest khatma just over 3 days (3 × 201 = 603). That is the safe side, so no fix. 202 would allow exactly 3 days.
  - The rung sizes (one juz = 20 pages, half = 302, full = 604) are fine.
- **Friday guard.** Only weekly Friday fasts are blocked. An Arafah, Ashura, white-day or Shawwal fast that falls on a Friday is still offered, which is correct.
  - Ibn Baz, <https://binbaz.org.sa/fatwas/14274/حكم-افراد-يوم-الجمعة-بالصوم>:
    > «أو صامها لأنها يوم عرفة، ما هو لأجل تخصيصها»
  - Ibn Uthaymeen, on a Shawwal fast on a Friday (*al-Liqa' ash-Shahri* 15, <https://shekhapi.binothaimeen.net/lessons/audios/show/8b211737-bd67-4b13-8bf6-6c62e6262112/0/1>):
    > «لم يخص يوم الجمعة لأنه يوم الجمعة»
- **Eid and Tashriq guard** (1 Shawwal; 10–13 Dhul Hijjah). Correct: Bukhari 1990 (<https://sunnah.com/bukhari/30> chapter; number confirmed on sunnah.com) and the 13th as above.

---

## Rulings file rows R39, R40, R89

- **R39 / R89 (strict schema).** All 14 season cards state `isFast` and `night` explicitly and carry `x-review: scholar`. The Quran path, which is tagged `quran`, declares a ceiling (`maxDailyAmount: 201`). Nothing to fix.
- **R40 (the seven AI-added references).**

| Card | AI-added reference | Verdict |
|---|---|---|
| Kahf | Sahih al-Jami 6470 | Replace (see fix 1) |
| Ramadan | Quran 2:183 | Keep, and add 2:185 |
| Last ten | Bukhari 2017 | Correct |
| Eid taper | Muslim 1164 | Wrong hadith; use Bukhari 6464 |
| Arafah | Muslim 1162 | Correct |
| New moon | Tirmidhi 3451 | Right number, wrong fit; use Quran 2:189 |
| Suhoor | Bukhari 1923 | Correct |

---

## How the checking was done (and its limits)

- **Hadith numbers** follow **sunnah.com's numbering**. For Bukhari and Muslim this is the common Muhammad Fu'ad 'Abd al-Baqi numbering; Muslim numbers there carry a/b letters, for example 1164a. Tirmidhi, Abu Dawud and Mishkat use sunnah.com's own numbering.
- Other printed editions use different numbers. For example, Ibn Baz's own footnote gives Abu Dawud **1182** for the three-day khatma hadith, which sunnah.com numbers **1394**.
- **dorar.net** blocked automated access, so nothing was confirmed there.
- **sunnah.com** hadith pages refused direct fetches. Each number was confirmed from sunnah.com's own page title and address as shown in its search listing, for example `sunnah.com/tirmidhi:747`, titled "Jami` at-Tirmidhi 747 - The Book on Fasting". Clicking each sunnah.com link once is a cheap final check.
- **binothaimeen.net** pages are built in the browser. The Ibn Uthaymeen quotes were read from the site's own data feed (the `shekhapi.binothaimeen.net` links above), which supplies the text and series name (for example, "فتاوى نور على الدرب – الشريط رقم 204").
- **binbaz.org.sa** quotes were read on the pages linked. Where a page gives a printed source (*Majmu' al-Fatawa* volume/page), it is stated above.
- **alifta.gov.sa (al-Lajnah ad-Da'imah):** I found no usable page in the time available, so no Lajnah ruling is used. None of the conclusions above depends on it.
- **Not found in the allowed sources:** a grading of Tirmidhi 747 itself (Ibn Baz affirms the practice and its reason, but does not grade this narration). The Kahf hadiths are covered by Ibn Baz's statement that they are weak but strengthen each other.
