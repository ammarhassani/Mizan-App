# Mizan prototype: owner review

This is a throwaway prototype. It runs the real Mizan engine (prayer times, the Now queue, the day timeline) on a made-up Monday, 14 December 2026, in Riyadh, with items like yours. It will never ship. Its job is to let you feel the look and the one-card loop before the real screens are built.

**Status (2026-12-14):** the owner asked Claude to do this review itself with Playwright. Every answer below is Claude's and can be overruled. The look is the "Clay and Sky" direction ([design doc](../design/2026-12-14-design-direction.md)). It replaced the earlier Material-looking styling, and every choice in it is traced to a cited designer's work. The chosen design is saved in [chosen-tokens.json](chosen-tokens.json).

## How to run it

The prototype was retired in plan 06 Task 11 and is no longer in the repository. Git keeps it at the tag `prototype-final`. The commands below are kept as a record; they work only on a checkout of that tag (`git checkout prototype-final`).

- **This PC, Android emulator:** `flutter emulators --launch mizan_pixel`, then `cd prototype && flutter run`.
- **Any machine with Chrome:** `cd prototype && flutter run -d chrome`.
- **The Mac, iPhone simulator:** `cd prototype && flutter run`. The first time on a real iPhone, pick your Apple ID under Runner, Signing & Capabilities in Xcode.
- **Jumping to a moment in Chrome:** add settings to the page address. For example, `?lang=ar&theme=dark&t=12:00` opens in Arabic, dark, at 12:00. Add `&welcome=1` for the welcome-back card.

## What to try

- Drag the sun along its arc at the bottom, from Fajr to Fajr.
- Mark a prayer prayed, by swiping up or tapping Prayed, and watch the plaster close the opening.
- Answer a dose that shows beneath a prayer.
- Read the "Then:" line, and open "See the whole day".
- Open the design knobs (the small diamond at the top), switch Arabic and English, the digits, and light and dark, then try Export.

## Screenshots

Phone size, real fonts. Each state in English and Arabic, light and dark. The app's own test renderer draws these images. The same build was also run live in Chrome (Playwright: tapping, swiping, the knobs, Export) and on an Android 17 emulator (Pixel 8). iOS hasn't run yet; that needs the Mac.

| State | English light | English dark | Arabic light | Arabic dark |
|---|---|---|---|---|
| 08:05, the morning medicine is due | [en light](screens/0805-critical-en-light.png) | [en dark](screens/0805-critical-en-dark.png) | [ar light](screens/0805-critical-ar-light.png) | [ar dark](screens/0805-critical-ar-dark.png) |
| 10:30, the 08:00 dose was never answered: the quiet "Did you take the 08:00 dose?" card | [en light](screens/missed-dose-en-light.png) | [en dark](screens/missed-dose-en-dark.png) | [ar light](screens/missed-dose-ar-light.png) | [ar dark](screens/missed-dose-ar-dark.png) |
| 12:00, Dhuhr during the work break | [en light](screens/1200-dhuhr-break-en-light.png) | [en dark](screens/1200-dhuhr-break-en-dark.png) | [ar light](screens/1200-dhuhr-break-ar-light.png) | [ar dark](screens/1200-dhuhr-break-ar-dark.png) |
| 13:30, Today's list open at work: two items ticked, water at 1.25 of 3 L | [en light](screens/list-open-en-light.png) | [en dark](screens/list-open-en-dark.png) | [ar light](screens/list-open-ar-light.png) | [ar dark](screens/list-open-ar-dark.png) |
| 16:05, after work: Asr prayed and the morning dose taken, so the Doctor appointment is up | [en light](screens/1605-after-work-en-light.png) | [en dark](screens/1605-after-work-en-dark.png) | [ar light](screens/1605-after-work-ar-light.png) | [ar dark](screens/1605-after-work-ar-dark.png) |
| 23:00, night: Isha prayed, both doses taken, Gym done, so night prayer (Qiyam) is up | [en light](screens/2300-night-qiyam-en-light.png) | [en dark](screens/2300-night-qiyam-en-dark.png) | [ar light](screens/2300-night-qiyam-ar-light.png) | [ar dark](screens/2300-night-qiyam-ar-dark.png) |
| The end card: nothing timed is due | [en light](screens/end-card-en-light.png) | [en dark](screens/end-card-en-dark.png) | [ar light](screens/end-card-ar-light.png) | [ar dark](screens/end-card-ar-dark.png) |
| Welcome back after a few days away. Dhuhr was open, so it came first; this is just after it was marked prayed | [en light](screens/welcome-back-en-light.png) | [en dark](screens/welcome-back-en-dark.png) | [ar light](screens/welcome-back-ar-light.png) | [ar dark](screens/welcome-back-ar-dark.png) |
| The whole day at 15:30 | [en light](screens/day-view-1530-en-light.png) | [en dark](screens/day-view-1530-en-dark.png) | [ar light](screens/day-view-1530-ar-light.png) | [ar dark](screens/day-view-1530-ar-dark.png) |

## Answers

Answered by Claude, 2026-12-14. **Done** means the prototype already does it. **Plan 04** means the real app must do it.

1. **Sky ambient.** The sky now shows only inside a prayer's opening and in the day view's sun band. The wall stays plaster, so the grey-blue background problem is gone. Sky intensity stays at 1.0. *Done.*
2. **Fonts and knobs.**
   - Prayer names and the one title on Now use Reem Kufi.
   - All other text uses Readex Pro, whose Arabic and Latin were designed together.
   - Density regular, the "mud" wall, motion 1.0×, sky 1.0.
   - The radius, card-style and glass knobs were removed with the redesign: there are no floating cards, and radius is at most 4 px.

   Saved in `chosen-tokens.json`. *Done.*
3. **The one-card loop.** Yes: one thing on the wall, and one "Then:" line carrying one fact. The waiting cards no longer peek out at the edges. One fix remains: the end card says "Done until Dhuhr" and its "Then:" line repeats Dhuhr. *Plan 04:* put the time on the card ("Done until Dhuhr, 11:48") and drop the "Then:" line there.
4. **Today's list.** Right place and size:
   - On Now, it's one line ("Today's list, 4 left").
   - It becomes the card when it's next up, as a recessed panel.
   - In the day view, it sits at the foot.

   *Done.*
5. **Day view.** Rebuilt. A sun-curve band runs across the top, and below it is a list grouped by the time between two prayers. Work parted by prayer reads clearly: "Work, until Asr", then "Work, until 16:00". The night is one group. Asr's chosen end and midnight are marked. *Done.*
6. **Arabic.** One bug found and fixed: the file path in the Arabic Export hint broke mid-line. It is now isolated left-to-right. There are no " · " chains; lists use «،». The prayer names in Reem Kufi read well. A native-Arabic review of all copy is still required before release, per the spec.
7. **Dark sky in light mode.** Settled by the redesign: the wall always follows your theme, and only the opening shows the real sky, dark at night like a window. *Done.*
8. **The thank-you moment.** Keep it short; it is now the plaster filling the opening. *Plan 04:* show a habit fact (for example "Step 3 of 4 in One juz") as one quiet line on the next screen, until the next action. Facts stay on habits only (red line 3).
9. **"Alhamdulillah" on a season card, with no fact.** Yes, correct: there is no score or reward for worship.
10. **"Not now" on Today's list.** Keep it. It sets the list aside until the next item, with no penalty.
11. **Work banner wording.** It now uses the commitment's own name: "Work until 16:00", and "University until 14:00" would read the same way. *Done.*
12. **Medicine during a prayer.** Neither option. The prayer stays first, as the opening, with Prayed as the one accent button. Every critical dose that's due is written **beneath** the opening, fully usable and never hidden. This is tested at 2× text in both languages. There is no "Not yet" on prayer, because prayer has no snooze. *Done; plan 04 carries the rule.*
13. **Largest text size.** Every Done or Prayed now also has a visible button; the swipe is an extra. This is tested at 2× text. *Plan 04:* the tightest screen (Arabic Dhuhr, with the work banner and a dose beneath) must scroll past 2× rather than shrink.
14. **The long night.** Solved: the day view lists by prayer periods, and the night is one group. *Done.*
15. **Card style everywhere.** No longer applies: there is one wall system everywhere and no card styles.
16. **Arabic prayer names in English mode.** Keep them large in Arabic, with the English name **beside** them at equal weight, not under them as a caption. *Done.*
17. **The arch.** Replaced by the Najdi stepped opening from At-Turaif, which fits the wall idea. Keep the opening. *Done.*
18. **Kind marks.** Redrawn from Najdi and Sadu shapes:
    - prayer: the opening
    - work: the palm-trunk beam
    - intake: the Sadu diamond
    - habit: the palm frond
    - task: the pennant

    They are told apart by shape, not colour. They read at a glance. *Done.*
19. **Vitamin D during work.** No new setting. *Plan 04:* when an item's whole window falls inside a commitment, it moves to Today's list when the commitment starts, instead of disappearing.
20. **Missed-dose wording.**
    - Now «هل أخذت جرعة الساعة ٨:٠٠؟», in English "Did you take the 08:00 dose?".
    - Three equal plain buttons: أخذتها / لم آخذها / لا أذكر (Taken / Not taken / Not sure).
    - No red.

    *Done.* *Plan 04:* retire the question once the next dose of the same medicine is answered. At 00:30, the 08:00 question was still showing after the 20:00 dose.
21. **Glass.** No longer applies; removed.
22. **Done as a swipe only.** No: there is a visible button plus the swipe. *Done.*

## Also settled this round

- **Prayer rulings:** checked against Ibn Baz and Ibn Uthaymeen only. The decisions, and the engine changes made from them, are in [Docs/fiqh/2026-12-14-decisions.md](../fiqh/2026-12-14-decisions.md).
  - Isha ends at midnight.
  - Asr's chosen time ends at twice the shadow, as you chose.
  - Travel has "on the road" and "staying" modes, which decide Jumu'ah and combining.
  - The seed cards were corrected.
- **After a prayer's chosen time,** the card reads "Pray it now", with no time, no "late" and no red.
