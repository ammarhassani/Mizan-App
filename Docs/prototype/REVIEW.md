# Mizan prototype: owner review

This is a throwaway prototype. It runs the real Mizan engine (prayer times, the Now queue, the day timeline) on a made-up Monday, 14 December 2026, in Riyadh, with items like yours. It will never ship. Its job is to let you feel the look and the one-card loop before the real screens are built.

## How to run it

You need Flutter installed (as on the Mac).

- On the Mac, with an iPhone simulator or a connected phone: `cd prototype && flutter run`
- On any machine with Chrome: `cd prototype && flutter run -d chrome`

## What to try

- Drag the slider at the bottom through the whole day, Fajr to Fajr. The sky and the cards follow.
- Log a few items (Taken, Done, Skip) and watch the next card come up.
- Tap "See whole day" to open the day view.
- Open the design knobs: long-press the top banner, or tap the small tune button.
- Switch Arabic and English, the digits, and light and dark.

## Sending your choices back

In the knobs panel, tap Export. Either Copy and paste it to Claude, or (on Chrome) Download (it lands in your Downloads folder) and move the file to `Docs/prototype/chosen-tokens.json`.

## Screenshots

Phone size, real fonts. Each state in English and Arabic, light and dark.

How these screenshots were made: the build machine (Windows) had no iPhone simulator or Android emulator. So the 28 images are drawn by the app's own test renderer at phone size with the real fonts. The Chrome screenshot is the one live run. The app has not yet been run on an iPhone or an Android phone, so please try it on your phone or the Mac.

| State | English light | English dark | Arabic light | Arabic dark |
|---|---|---|---|---|
| 08:05, a critical medicine is due | [en light](screens/0805-critical-en-light.png) | [en dark](screens/0805-critical-en-dark.png) | [ar light](screens/0805-critical-ar-light.png) | [ar dark](screens/0805-critical-ar-dark.png) |
| 12:00, Dhuhr during the work break | [en light](screens/1200-dhuhr-break-en-light.png) | [en dark](screens/1200-dhuhr-break-en-dark.png) | [ar light](screens/1200-dhuhr-break-ar-light.png) | [ar dark](screens/1200-dhuhr-break-ar-dark.png) |
| 16:05, after work | [en light](screens/1605-after-work-en-light.png) | [en dark](screens/1605-after-work-en-dark.png) | [ar light](screens/1605-after-work-ar-light.png) | [ar dark](screens/1605-after-work-ar-dark.png) |
| 23:00, Isha, then night prayer | [en light](screens/2300-night-qiyam-en-light.png) | [en dark](screens/2300-night-qiyam-en-dark.png) | [ar light](screens/2300-night-qiyam-ar-light.png) | [ar dark](screens/2300-night-qiyam-ar-dark.png) |
| The end card: nothing timed is due | [en light](screens/end-card-en-light.png) | [en dark](screens/end-card-en-dark.png) | [ar light](screens/end-card-ar-light.png) | [ar dark](screens/end-card-ar-dark.png) |
| Welcome back after a few days away | [en light](screens/welcome-back-en-light.png) | [en dark](screens/welcome-back-en-dark.png) | [ar light](screens/welcome-back-ar-light.png) | [ar dark](screens/welcome-back-ar-dark.png) |
| The whole day at 15:30 | [en light](screens/day-view-1530-en-light.png) | [en dark](screens/day-view-1530-en-dark.png) | [ar light](screens/day-view-1530-ar-light.png) | [ar dark](screens/day-view-1530-ar-dark.png) |

A live run in Chrome (Arabic, 12:00): [live-chrome-ar-1200](screens/live-chrome-ar-1200.png)

## Questions

1. Does the sky-following ambient feel right, too strong, or should it be subtler?
2. Which Arabic font, density, radius, card style and motion speed? (Export your knobs.)
3. Does the one-card loop feel like "what do I do now", or do you want the next card peeking?
4. Is the Today's list card in the right place and size?
5. Does the day view read clearly with work parted by prayer breaks?
6. Anything that feels off in Arabic?

More questions that came up while building:

7. In light theme the sky follows the real sky, so Fajr, dusk and night show dark backgrounds even in light mode (cards stay light). Keep that, or make light mode always light?
8. The thank-you moment after a completion lasts under one second, which is too short to read a fact like "Step 3 of 4 in One juz". Keep it short, or also show the fact quietly on the next card?
9. Completing a season card (for example Kahf on Friday) shows "Alhamdulillah" without a fact. OK?
10. Today's list has a "Not now" to reach the end card. Is that the right way to set it aside?
11. The work banner reads "At work until 16:00"; it won't read well for other commitments (uni, school). Preferred wording?
12. Prayer cards have no Skip or Snooze (only "See whole day"). Confirm that's right for obligatory prayers.
13. At the largest text size, the swipe works only from the bottom bar of the card. Acceptable?
14. The day view's night (after Isha to Fajr) is long at one pixel per minute. Compress the night?
15. Card style (solid, glass, outline) currently changes only the main card. Should it apply everywhere?
