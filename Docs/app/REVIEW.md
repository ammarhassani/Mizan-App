# Mizan app: owner review

Plan 04 built every screen. They work and follow the design system, but they are not polished: the visual design goes to Claude Design next, and it may change completely. This page covers how to run the app, what still needs your Mac, the screenshot inventory, and what to try.

## 1. Run it on an Android phone

1. On the phone, turn on Developer options, then USB debugging. Plug it into this PC.
2. In the project folder:
   ```
   flutter build apk --debug
   adb install -r build\app\outputs\flutter-apk\app-debug.apk
   ```
   `adb` is in `%LOCALAPPDATA%\Android\Sdk\platform-tools`. Without a cable, you can also copy `app-debug.apk` to the phone, open it, and allow installs from that app.
3. Open Mizan. A debug build is slower than the real one and shows a small "DEBUG" ribbon in a corner. Both are normal.

**The automatic smoke test.** On Android it runs on this PC's emulator. It goes through onboarding with "Riyadh", adds a critical medicine for the next minute, taps Taken when its card appears, opens the whole day, switches to Arabic, and checks that Now reads right to left. Run:
```
flutter emulators --launch mizan_pixel
flutter build apk --debug
adb install -r build\app\outputs\flutter-apk\app-debug.apk
adb shell pm grant com.mizanapp.app android.permission.POST_NOTIFICATIONS
flutter test integration_test/app_smoke_test.dart -d emulator-5554
```
The grant answers the notification prompt in advance, because the test cannot tap a system dialog. Run the install and grant lines again before each run: the test uninstalls the app when it finishes. It passed three runs in a row on 2026-12-15 (Android 17 emulator).

**Notifications follow the language: checked.** The smoke test reads the phone's own notification list before and after the switch to Arabic. The "critical" channel name changed from "Critical reminders" to «التذكيرات المهمة». The three pending reminders changed from "Reminder" to «تذكير». So after a language change the app sets up its notifications again in the new language, and reschedules them.

## 2. iOS, on your Mac

This PC cannot build for iOS. On the Mac, in the project folder:
```
flutter pub get
flutter build ios --no-codesign
open -a Simulator
flutter devices
flutter test integration_test/app_smoke_test.dart -d <the iPhone simulator's id from flutter devices>
```
When the simulator asks to allow notifications, click Allow: the test waits for it. On iOS the test skips its notification-list check, which uses an Android-only call.

**Still owed on the Mac:**
- **The hand-edited Xcode project.** `ios/Runner/ar.lproj/InfoPlist.strings` and `CFBundleLocalizations` in `ios/Runner/Info.plist` were edited by hand on Windows. Open `ios/Runner.xcworkspace` in Xcode and build. Check that `ar.lproj/InfoPlist.strings` is in the Runner target, then set the simulator to Arabic and check that the location prompt is in Arabic.
- **Photo library text for backup import.** Import (Settings, Your data) uses `file_picker` to choose a file. It opens the Files picker, not Photos, so it should not need photo access. Check whether Xcode or an App Store upload asks for `NSPhotoLibraryUsageDescription`. If it does, add it to `ios/Runner/Info.plist`, in English and in `ar.lproj/InfoPlist.strings`.

## 3. Screenshots

All screenshots are in `screens/`. Each is a phone screen 390 × 844 points, drawn at 2× (780 × 1688 pixels) with the bundled fonts. The test renderer draws them, not a phone. They all show the same made-up day, Monday 14 December 2026 in Riyadh, with Work 07:00–16:00, Metformin at 08:00 and 20:00, water, a Quran wird and a few tasks. Long screens show only their first screenful.

To redraw them after a change: `flutter test --tags golden --run-skipped --update-goldens`. A plain `flutter test` skips them.

| Screen and state | English light | English dark | Arabic light | Arabic dark |
|---|---|---|---|---|
| Now, 08:05: the morning medicine is due | [en light](screens/now-dose-en-light.png) | [en dark](screens/now-dose-en-dark.png) | [ar light](screens/now-dose-ar-light.png) | [ar dark](screens/now-dose-ar-dark.png) |
| Now, 12:00: Dhuhr is open, and the unanswered 08:00 dose is beneath it | [en light](screens/now-dhuhr-en-light.png) | [en dark](screens/now-dhuhr-en-dark.png) | [ar light](screens/now-dhuhr-ar-light.png) | [ar dark](screens/now-dhuhr-ar-dark.png) |
| Now, the end card: done until Dhuhr | [en light](screens/now-end-en-light.png) | [en dark](screens/now-end-en-dark.png) | [ar light](screens/now-end-ar-light.png) | [ar dark](screens/now-end-ar-dark.png) |
| Today's list, opened, at 08:05 | [en light](screens/list-open-en-light.png) | [en dark](screens/list-open-en-dark.png) | [ar light](screens/list-open-ar-light.png) | [ar dark](screens/list-open-ar-dark.png) |
| The whole day (day view), at 08:05 | [en light](screens/day-en-light.png) | [en dark](screens/day-en-dark.png) | [ar light](screens/day-ar-light.png) | [ar dark](screens/day-ar-dark.png) |
| Item editor: the "When?" step for a new intake | [en light](screens/editor-timing-en-light.png) | [en dark](screens/editor-timing-en-dark.png) | [ar light](screens/editor-timing-ar-light.png) | [ar dark](screens/editor-timing-ar-dark.png) |
| Onboarding: "Where are you?" with Riyadh searched | [en light](screens/onboarding-location-en-light.png) | [en dark](screens/onboarding-location-en-dark.png) | [ar light](screens/onboarding-location-ar-light.png) | [ar dark](screens/onboarding-location-ar-dark.png) |
| Settings, the top of the page | [en light](screens/settings-en-light.png) | [en dark](screens/settings-en-dark.png) | [ar light](screens/settings-ar-light.png) | [ar dark](screens/settings-ar-dark.png) |
| Muhasabah, at 22:00 | [en light](screens/muhasabah-en-light.png) | [en dark](screens/muhasabah-en-dark.png) | [ar light](screens/muhasabah-ar-light.png) | [ar dark](screens/muhasabah-ar-dark.png) |
| Stats, at 22:00 | [en light](screens/stats-en-light.png) | [en dark](screens/stats-en-dark.png) | [ar light](screens/stats-ar-light.png) | [ar dark](screens/stats-ar-dark.png) |

## 4. For the designer

- **Where the design system lives:** `lib/design/`.
  - `tokens.dart` holds every colour, the type scale, spacing, radius and motion. No colour is defined anywhere else.
  - `look.dart` is the one place screens get text styles, slabs, choices, fields, wheels and links.
  - `clay/` holds the clay pieces: the prayer opening, slabs, marks, edges, the sun arc and band, wheels and fields.
  - `route.dart` is the page transition; `sky.dart` is the sky colour for a moment.
- **Why it looks the way it does:** `Docs/design/2026-12-14-design-direction.md`.
- **Screens** are in `lib/ui/`. They put design-layer pieces together and draw nothing of their own, so a restyle mostly happens in `lib/design/`. A new visual piece goes in `lib/design/`, never in a screen file.
- **The tests that guard it** are in `test/design/`:
  - `banned_test.dart`: no Material widgets or icon fonts, no colour outside `tokens.dart`, no left/right-only layout.
  - `tokens_test.dart`: contrast in both themes, the bundled fonts, motion off under reduce motion.
  - `clay_test.dart` and `sun_band_test.dart`: how the clay pieces behave.
- **Rules a redesign must keep:**
  - The red lines in `CLAUDE.md`, all eleven. For example: nothing ranks above prayer; no points or streak threats; no red "overdue"; no shame copy.
  - Colours from the tokens only.
  - No Material widgets: no Material buttons, cards, app bars, sheets, snack bars, dialogs or icons. `MaterialApp` is plumbing only.
  - Right-to-left layout everywhere (start and end, never left and right). Every word comes from the Arabic and English string files.
  - The primary action on every screen stays reachable in Arabic at 2× text on a small phone. Each screen has a test for it.

## 5. What to try by hand

- [ ] Onboarding in Arabic: type your city, finish without adding anything.
- [ ] Add a medicine two minutes ahead, lock the phone, and answer the notification with Taken.
- [ ] Mark a prayer prayed, by swiping up or tapping the button.
- [ ] Open Today's list, tick something, and add water.
- [ ] Open the whole day and move between days.
- [ ] In Settings, switch to Arabic and to dark: Now and the whole day should flip at once. The next reminder should arrive in Arabic.
- [ ] In Settings, Your data: export, then import the file back.
- [ ] Open the Muhasabah and Stats from the menu.
- [ ] Set the phone's text size to the largest: the main button on each screen should still be reachable.
- [ ] Turn notifications off for Mizan in the phone's settings: the app should still work, and Settings should say so once.
