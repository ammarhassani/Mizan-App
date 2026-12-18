# Accessibility

Plan 06, Task 9. An automated guard runs in every `flutter test`. A device walk checked what TalkBack is given. The audio walk on a real phone is still owed (see the end).

## The automated guard: `test/a11y/guidelines_test.dart`

It has 91 tests and takes about 22 s alone. It reuses each screen's own test helpers and fakes. The screens:

- Now: a dose card, a prayer card with a dose beneath, the end card, and Today's list open.
- The day view, and the editor's timing step.
- Commitments and tasks.
- The habit library and a habit screen.
- My state.
- Each of the 8 onboarding pages.
- Settings, notification settings, reliability, and your data.
- Muhasabah and stats.

| Group | What it asserts |
|---|---|
| `text contrast` | `textContrastGuideline`, every screen, en and ar, light and dark. |
| `tap targets and labels` | `androidTapTargetGuideline`, `iOSTapTargetGuideline` and `labeledTapTargetGuideline`, every screen, en and ar, light and dark. |
| `every screen at 2× Arabic, 360×640` | Each screen renders with no overflow. Its primary action is scrolled to, wholly on screen, hit-testable and tapped. |
| `reduce motion has no frames` | With reduce motion, a pushed screen is in place after one `pump()` with nothing animating. A logged Now card shows the next card at once. The moment's words stand still for their time, then go. |

How it measures:

- **A tall phone.** The guideline groups run on a 375×2400 view, so every screen is on it whole, in either face. The guidelines then see every control, not only the first screenful.
- **Contrast uses the test font.** The contrast group runs first, before any test loads the bundled faces. In the test font every glyph is a solid box, so the guideline compares each text's own colour with its ground.
  - With Readex Pro at 1x, most of a thin stroke is anti-aliased edge, Arabic above all. So is a link's hairline underline. The guideline's histogram then measured that blend: 2.2:1 for ink that is 10.7:1 on the wall.
  - A check that the guard works: with `inkSoft` swapped for `wallShade`, it fails at once on the true colours.
- **Tap targets and labels use the bundled faces.** These are real text widths, so a narrow choice cannot hide behind the test font's wider boxes.

### What it found, and the fixes

Run against the code before this task (`git stash push lib/`), 27 of the 91 tests failed. These are the gaps it found (sizes in dp):

| Where | Gap | Fix |
|---|---|---|
| Every small slab: dose answers, choices, toggles, onboarding/settings language, notification prayers, state slabs, quick-adds +250/+500 ml | 42.5 high (Arabic 46.5). Hijri −2…+2 were 26–29 wide, "Asr" 37. | `Tap` (`lib/design/clay/slab.dart`) now has a `kMinTap` = 48 floor on both sides, unless its parent fixes its size. Small slabs ask for 48. |
| Every link: See the whole day, Changes, Previous/Next day, I prayed it, Pick for today, Not today, Edit, Stop, Add another time, Add a task for today, Reminders not arriving? | 44 high | `Look.link` relies on the `Tap` floor (48). |
| Now status line: + and menu marks | 44×44 | 48×48. |
| Now status line: "Work until 16:00" (hold for changes) | 19 high | The hold now covers the whole status text, at least 48 high. The marks beside it already keep the row 48 high, so nothing moves. |
| Day view: the sun band | A tap node with no label, 327×138 | The band's finger shortcut ("nearest tick") is left out of semantics. Screen readers use each named tick. |
| Reduce motion: the completion moment | Its controller ticked for 0.9 s while nothing moved. | Under reduce motion it stands still, half way, and a timer takes it away after the same time. No frames. |

Contrast: once measured on true colours, no screen fails. Every palette pair in use passes WCAG AA:

| Pair | Light | Dark |
|---|---|---|
| ink on wall | 10.7 | 13.3 |
| inkSoft on wall | 5.5 | 6.9 |
| ink on shade | 8.0 | 11.5 |
| onAccent on accent | 8.3 | 4.6 |

No token value was changed.

Knock-on effects:

- The open Today's list on a 375×812 phone is now taller than the wall. "Show less" and "Not now" need a scroll; the wall scrolls (REVIEW 13). Two tests in `todays_list_test.dart` now scroll to them first.
- 32 of the screenshots in `Docs/app/screens/` were rewritten: slabs, links and marks grew to 48.

## Device walk: TalkBack and the accessibility tree

Run on 2026-12-18 on the `mizan_pixel` emulator (`emulator-5554`, API 37, 1080×2400 at 420 dpi, so 1 dp is 2.625 px), from Git Bash with `MSYS_NO_PATHCONV=1`.

### Setup

- Debug build, seeded with a throwaway database (never committed): the screen fixture in Riyadh, onboarding done, notifications asked.
- TalkBack is on this image (`com.google.android.marvin.talkback`, 17.0.0). It was turned on and off through adb:
  ```
  adb shell settings put secure enabled_accessibility_services com.google.android.marvin.talkback/com.google.android.marvin.talkback.TalkBackService
  adb shell settings put secure accessibility_enabled 1
  adb shell dumpsys accessibility    # Bound services: TalkBack
  ```
- Each screen was read with `adb shell uiautomator dump` for content-desc, text, hint, clickable, checkable/checked/selected and bounds.

### What I verified, and what I could not

- **Verified:** what TalkBack is given (the tree), in en and ar.
  - Now, the day view, each editor step to the timing step, the menu, and settings (all three scroll positions in en, the top in ar).
  - Every clickable node has a label: a content-desc, its text, or for the name field the hint "Name" / «الاسم».
  - Choices report `selected`, and toggles are `Switch` with `checked`. Wheels are `SeekBar`s that say their value and name ("09, Hour").
  - Done rows in the day view are `CheckBox`. The 08:00 dose question and its three answers are present.
  - Every tap target was 48 dp or more on both sides, except the sun band ticks (below).
- **Verified with TalkBack on:**
  - TalkBack bound to the service, and drew its focus box on Mizan's nodes, matching their bounds within 5 px: the back mark, «التالي», «أضف وقتًا آخر», and the duration wheel «بلا مدة محددة, مدته».
  - Keyboard navigation (`input keycombination ALT+arrow`) moved focus only in part on this image, so the reading order was taken from the tree, which Flutter emits in traversal order.
- **Not verified:** what TalkBack actually says. An agent cannot listen.
  - Logcat shows only that Google TTS ran (`Synthesis request for locale eng-USA`), not the words.

### Findings

| # | Screen | Finding | Status |
|---|---|---|---|
| 1 | Editor timing step (both languages) | The clock's ":" was a focusable node of its own. | **Fixed:** left out of semantics (`ClockWheels`). |
| 2 | Editor timing step (ar) | The tree read the minute wheel before the hour, because RTL put the right-hand wheel first. | **Fixed:** the clock is an LTR semantics container, so it reads «09, الساعة» then «00, الدقيقة». Checked again on the device. Pinned in `test/design/clay_test.dart`. |
| 3 | Day view, sun band | The prayer names under the band are tap targets only 19 dp high in en (Fajr 30×19, Asr 31×19, Isha 39×19, Dhuhr 51×19, Maghrib 66×19) and 22 dp in ar. | **Open, Claude Design.** Each name is positioned in a row exactly as high as its text, and the rows are 23 dp apart, so a 48 dp target would overlap the next row. Making them bigger means re-laying out the band. For now, a finger can tap anywhere on the band (the nearest named tick is chosen), and a screen reader gets each name as a labelled button. |
| 4 | Every screen | TalkBack speaks with the phone's voice, not the app's language. With the phone in English and Mizan in Arabic, the Arabic labels went to an English TTS voice (`locale eng-USA`). | **Open, owner.** Listen on a real phone. If it is wrong, a fix is to tag text with its locale (`TextSpan.locale` / `LocaleStringAttribute`) in `Look`. |
| 5 | Day view | A period head reads as three stops: the time, the Arabic name, the English name ("11:50", «الظهر», "Dhuhr"). | Noted, harmless. |

### What the automated guard misses

Flutter's `MinimumTapTargetGuideline` compares a node's bounds and its scroll view's bounds in two different coordinate spaces. Near the far edge of a scroll view that is offset in its parent, it skips the node. That is how the band ticks (finding 3) pass the suite. After a redesign of the band, check it with `uiautomator dump`, as here.

## Owner and Claude Design follow-ups

1. **The sun band's tick names** are under 48 dp (finding 3).
2. **Android home widgets (Task 5).** The Done buttons are 40 dp and the row buttons 36 dp, in native RemoteViews layouts outside this Flutter suite. Make them 48 dp when the widgets are restyled. The native layouts were not changed here.
3. **An audio TalkBack walk on a real phone,** en and ar, over Now, the day view, the editor and settings. Also check finding 4 (the speech language) there. VoiceOver on the Mac's iOS simulator or an iPhone is still owed too.
4. **The open Today's list** now needs a scroll to "Show less" on a 375×812 phone. Claude Design may tighten the list.
