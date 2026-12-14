# Mizan 04 — Design System & Screens Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. For every UI step also use the `frontend-design:frontend-design` skill.

**Goal:** The real Mizan app on iOS and Android. It covers:
- the Clay and Sky design system;
- the Now loop, day view and Today's list;
- the editors for items, axioms, tasks, paths and state periods;
- onboarding, settings, data, muhasabah and stats;
- tested in Arabic and English, light and dark.

**Architecture:**
- **Design system:** the prototype's Clay and Sky code (`prototype/lib`) is ported into `lib/design/`. `MizanTokens` becomes a `ThemeExtension` whose defaults equal `Docs/prototype/chosen-tokens.json`.
- **Screens:** they live in `lib/ui/`. They read engine output through Riverpod providers (plan 02's layer plus a few UI providers), and write only through `LogActions` and the repositories.
- **Engine:** where a screen needs logic, it goes into `packages/engine` first (Task 1), so screens stay thin.

**Tech Stack:** Flutter 3.44+ (the owner's Mac has 3.47), `mizan_engine` (workspace), `flutter_riverpod ^3.5.0`, `intl`, `share_plus` and `file_picker`. Add the last two with `flutter pub add`, which takes the latest versions that resolve. Fonts: Reem Kufi (variable) and Readex Pro, both OFL and bundled.

**Spec:** `Docs/superpowers/specs/2026-12-14-mizan-reboot-design.md` (§6.2–§6.7, §6.9–§6.10, §6.12–§6.13, §6.16–§6.19).

**Read with:**
- `Docs/design/2026-12-14-design-direction.md`: the binding look.
- `Docs/prototype/REVIEW.md`: the review answers.
- `Docs/prototype/chosen-tokens.json`.
- `Docs/fiqh/2026-12-14-decisions.md`.
- The carry-forward sections of `Docs/superpowers/plans/2026-12-14-mizan-0{1,2,3}-rulings.md`.

**Depends on:** plans 01–03 complete, and **plan 05 complete**. The editor's presets, the path library, and notification and fact copy come from plan 05's content.

**Not in this plan** (plan 06): home widgets, adhan audio and the "sounds" setting, the 90-day novelty timing of new rungs and season content, background refresh, and the accessibility and performance audits.

## Global Constraints

- **Red lines** (spec §9) apply to every screen and string. Nothing ranks above prayer. No points, XP, streak-loss copy, red or "overdue". No "late" inside a valid window. Excused states never ask a reason and never appear in summaries. No data leaves the device.
- **The look** is `Docs/design/2026-12-14-design-direction.md`.
  - Its "Banned" list holds everywhere in `lib/`:
    - Buttons: ElevatedButton, FilledButton, OutlinedButton, TextButton, IconButton.
    - Controls and containers: Slider, Switch, Chip, SegmentedButton, Card, AppBar, ListTile.
    - Sheets and messages: showModalBottomSheet, SnackBar, BottomNavigationBar, NavigationBar.
    - Ripples: InkWell and InkResponse.
    - Icon fonts: `Icons.*` and `CupertinoIcons.*`.
  - `MaterialApp` is plumbing only, with `splashFactory: NoSplash.splashFactory`.
  - Remove the `cupertino_icons` dependency.
- **Colours** are defined only in `lib/design/tokens.dart`. Widgets read them through `Theme.of(context).extension<MizanTokens>()!`, via the `context.tokens` extension. There are no hex literals anywhere else.
- **RTL:** `EdgeInsetsDirectional`, `AlignmentDirectional` and `PositionedDirectional` only. Directionality comes from `MaterialApp.locale`, never a per-screen `Directionality`.
- **Strings:**
  - Every user-facing string is an ARB key in `lib/l10n/app_en.arb` and `app_ar.arb`.
  - Every Arabic key carries `"x-review": "native-arabic"`, which `test/l10n/arb_parity_test.dart` enforces.
  - Every interpolated number goes through `formatDigits` according to the user's digit setting.
  - Never put "·" next to Arabic digits; use «،».
- **Type scale:** 14/16/18/24/36/48/72. Display face Reem Kufi (prayer names and the one title on Now). Text face Readex Pro. Radius at most 4. Motion from the tokens (160/280/480/900 ms), zero when `MediaQuery.disableAnimationsOf` is true.
- **Fiqh:** worship behaviour follows `Docs/fiqh/2026-12-14-decisions.md` (D1–D9). Any new worship wording or ruling is sourced only from Ibn Baz, Ibn Uthaymeen, or the Permanent Committee / Council of Senior Scholars.
- **Permissions:** asked on first need only. Notifications on the first critical intake, the first timed task with a reminder, or enabling adhan. Location in onboarding, on the GPS choice only. Exact alarms (Android) on the first critical intake or adhan.
- **Builds and runs:** use this Windows PC, with Flutter, the Android SDK and the `mizan_pixel` Android 17 emulator. iOS simulator steps run on the owner's Mac.
- **Commits:** commit after every task. The message ends with `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Stage only the task's files.

## Review Focus

1. **Language or digit switch while deep in a screen.** Every string, the direction and every number flip at once, with no stale English or Western digits. Task 3 pins this with a test that flips the locale and digits on the settings screen and scans the tree.
2. **The Mizan day rolls at Fajr while the app is open.** Now, the day view and Today's list move to the new day without a restart. Welcome back appears only after a gap of at least one missed day. Task 4 pins this with a `FakeClock` crossing Fajr.
3. **Notifications or exact alarms denied.** Every feature still works. Settings shows the state and the Android notice once, with no nagging. Task 13 pins this with fakes that return denied.
4. **Corrupt database or a failed boot.** The user sees the recovery screen with an export, never a blank screen. Task 3 pins this by booting on a DB with a corrupt event row.
5. **Arabic at 2× text on a 360×640 phone.** Every screen's primary action is reachable: Now, editor, onboarding, settings. Each screen task adds a `textScaler: TextScaler.linear(2)` Arabic test at 360×640 that taps its primary action.

---

## File Structure

```
lib/
  design/tokens.dart        # MizanTokens ThemeExtension, palettes, sky stops, type steps, kinds, glyphs
  design/sky.dart           # sky colours for an instant (ported)
  design/look.dart          # Look facade: styles, slabs, links, marks (reads context.tokens)
  design/route.dart         # ClayRoute page transition (motion tokens)
  design/clay/{edges,marks,opening,slab,sun_arc}.dart
  app/ui_providers.dart     # language, digits, theme, onboarding, enrollments, nowView, prefs
  app/l10n_ext.dart         # context.l10n, context.n(), list joining
  ui/app.dart               # MizanApp (MaterialApp plumbing), HomeGate, RecoveryScreen
  ui/menu_screen.dart
  ui/now/{now_screen,status_line,reward_moment,todays_list}.dart
  ui/now/cards/{card_input,prayer_card,critical_card,habit_card,intake_card,task_card,season_card,welcome_card,end_card}.dart
  ui/day/{day_screen,plan,band}.dart
  ui/editor/{item_editor,timing_step,repeat_step,kind_fields,preset_picker}.dart
  ui/axioms/{axiom_editor,axiom_exceptions}.dart
  ui/tasks/task_list_screen.dart
  ui/habits/{habit_library,enroll_screen,habit_screen}.dart
  ui/state/state_screen.dart
  ui/onboarding/onboarding_flow.dart
  ui/settings/{settings_screen,prayer_settings,notification_settings,data_screen}.dart
  ui/review/{muhasabah_screen,stats_screen}.dart
assets/fonts/{reem_kufi,readex_pro}/...    # copied from prototype/assets/fonts, with OFL.txt
test/design/..., test/ui/..., test/goldens/... (tag golden), integration_test/app_smoke_test.dart
Docs/app/screens/*.png                     # owner review screenshots (golden tag)
```

Engine additions (Task 1) go in `packages/engine/lib/src/{now,model,schedule,insight,notify}/`.

---

### Task 1: Engine additions the screens need

**Files:**
- Modify:
  - `packages/engine/lib/src/now/now_types.dart`, `now/now_queue.dart`
  - `model/event.dart`, `schedule/occurrences.dart`
  - `notify/notification_plan.dart`, `config.dart`
  - `lib/mizan_engine.dart`, `test/api_surface_test.dart`
- Create: `packages/engine/lib/src/insight/day_review.dart`
- Test: `packages/engine/test/now/now_queue_screens_test.dart`, `test/schedule/moved_test.dart`, `test/insight/day_review_test.dart`, `test/notify/digest_names_test.dart`

**Interfaces:**
- **Produces:**
  - `NowCard.index` (`int`), the occurrence's timing index. The UI never parses `occurrenceKey`.
  - `NowCard.dueAt` (`TZDateTime?`): a fixed occurrence's own time, start + `reminderLead`; null otherwise.
  - `EventKind.moved`: on an item occurrence, with payload `{'start': 'H:MM'}`. It moves that one occurrence on that Mizan day. The end keeps the original length (fixed without duration: start + `kFixedGrace`, or the day end if critical).
  - `MakeUp(ItemRef ref, CivilDate missedDay)` and `NowQueue.makeUps` (`List<MakeUp>`).
  - `DayReview({List<ItemRef> done, List<NowCard> open})` and `DayReview dayReview(DayContext ctx, TZDateTime now)`.
  - `NotificationPrefs.muhasabahReminder` (`bool`, default false).
  - `kMuhasabahDelay = Duration(minutes: 45)`.

- [ ] **Step 1: Write the failing tests.**
  - **`dueAt`:** a critical 08:00 dose with `reminderLead: 10 min` has `start` 07:50 and `dueAt` 08:00.
  - **`index`:** `index` equals the timing's position for a two-dose item (0, 1).
  - **A missed dose retires once the next dose is answered.** At 21:00, once the 20:00 dose of the same item has a `taken`, the unanswered 08:00 critical card is gone. Without that answer it stays.
  - **Window inside an axiom goes to Today's list** (REVIEW 19). On a workday, Vitamin D (window 08:00–11:00, not `allowedDuring`) with work 07:00–16:00 shows as a `TodayEntry` in `todaysList.intake` from 07:00. Logging `done` with its `occurrenceKey` marks the entry done. An item whose window reaches past the axiom's end still defers (existing behaviour, regression guard).
  - **`moved`:** a `moved` event `{'start':'18:00'}` on a habit's 07:00 occurrence makes `expandOccurrences` return start 18:00 that day only. The next day is unchanged.
  - **`makeUps`:** for a `night`-tagged habit whose previous Mizan day is not credited and not covered, the list holds it between Fajr and Dhuhr only. A `madeUp` with `targetMizanDay` clears it.
  - **`dayReview`:** at 22:00 it lists completed prayers, items and seasons as `done`. An unanswered habit whose window has ended is `open`. Excused-hidden prayers appear in neither list.
  - **Digest names:** a digest's `args['names']` is a JSON list of up to 3 item names, in queue order. It **never** includes a critical intake item, even when that item opts into showing its name on the lock screen (red line 4). A test with a critical anytime intake on Today's list asserts that its name is absent.
  - **Muhasabah reminder:** with `muhasabahReminder: true`, one passive notification with `templateId: 'muhasabah'` falls at Isha start + 45 min. Calm mode drops it.
  - **A counted day stops prompting:** once `creditedOn` is true for a habit that day, `buildNowQueue` drops that habit's remaining timed cards.
  - **No lone-Friday fast for habits** (spec §6.11, Bukhari 1985): a `fast`-tagged voluntary habit is not due on a Friday when neither Thursday nor Saturday is a fast the user keeps. The exception is a Friday that is also a fast they already keep (White Days, Arafah, Ashura; Muslim 1144). Source the exception in `Docs/fiqh/content-sources.md`.
- [ ] **Step 2: Run** `cd packages/engine && dart test`. Expected: the new tests FAIL.
- [ ] **Step 3: Implement.**
  - Add the fields and kinds above.
  - `moved` is applied in `expandOccurrences` (latest `moved` per occurrence wins; undo respected).
  - Missed-dose retirement and the axiom-window rule go in `buildNowQueue`.
  - `makeUps` reuses the `madeUp` window rules already in `repeat_eval.dart`.
  - Add `dayReview` to the barrel and the API surface test.
  - Keep `NotificationPrefs.fromJson` backward compatible (`muhasabahReminder` optional).
- [ ] **Step 4: Run** `dart test`. Expected: PASS, with all existing tests still green.
- [ ] **Step 5: Commit** `feat(engine): occurrence index, dose time, moved, make-ups, day review, digest names`

---

### Task 2: Design system — tokens, fonts, sky, clay

**Files:**
- Create:
  - `lib/design/{tokens,sky,look,route}.dart`, `lib/design/clay/{edges,marks,opening,slab,sun_arc}.dart`
  - `assets/fonts/reem_kufi/*`, `assets/fonts/readex_pro/*`: copy from `prototype/assets/fonts`, including `OFL.txt`.
- Modify: `pubspec.yaml` (fonts; remove `cupertino_icons`), `CLAUDE.md` ("Design system" section)
- Test: `test/design/tokens_test.dart`, `test/design/clay_test.dart`, `test/design/banned_test.dart`

**Interfaces:**
- **Consumes:** prototype sources `prototype/lib/{tokens,sky}.dart`, `prototype/lib/clay/*`, `prototype/lib/cards/card_shell.dart` (`Look`).
- **Produces:**
  - `class MizanTokens extends ThemeExtension<MizanTokens>`, with the prototype's fields minus the knobs `wallTone`, `density` and `arabicFont` choice. It provides `copyWith`, `lerp` (no interpolation; returns `this` below t=0.5, else `other`), `toJson`, `fromJson`, `static MizanTokens defaults()`, `palette(Brightness)`, `space(int)`, and `motion(BuildContext, Duration)`.
  - `MizanPalette` keeps the `focus` getter.
  - Curves become tokens: `Curve enter = Curves.easeOutCubic`, `exit = Curves.easeInCubic`.
  - `extension MizanThemeX on BuildContext { MizanTokens get tokens; }`
  - `SkyColors skyAt(TZDateTime t, PrayerDay day, {required Brightness brightness, required MizanTokens tokens})`.
  - `class Look`, built by `Look.of(BuildContext context, {SkyColors? sky})`. It keeps the prototype methods `style`, `text`, `gap`, `glyph`, `mark`, `slab`, `link` and `body`, minus `S`.
  - `class ClayRoute<T> extends PageRouteBuilder<T>`: fade plus a 24 px directional rise over `tokens.standard`, a crossfade when reduce motion is on.
  - Clay widgets with the prototype's constructors: `Mark`, `Slab`, `Tap`, `even`, `ShurafatEdge`, `Recess`, `SaduBand`, `PrayerOpening`, `SunArc`, `SunPath`.

- [ ] **Step 1: Write the failing tests.**
  - **Defaults match the export:** `MizanTokens.defaults().toJson()` equals `jsonDecode(File('Docs/prototype/chosen-tokens.json'))['tokens']`, minus the removed knob keys (`density`, `wallTone`, `arabicFont`, `latinFont`).
  - **Contrast (WCAG), both themes:**
    - ink on the wall, inkSoft on the wall, and onAccent on the accent are each ≥ 4.5;
    - the focus ring on the wall is ≥ 3;
    - inkSoft on wallShade is ≥ 3;
    - prayer-name contrast over each sky period is ≥ 3 (port `prototype/test/sky_test.dart`).
  - **Short periods near the poles:** at 69.6°N on 21 June, `skyAt` never throws, and adjacent minutes differ by under 10% per channel. This is the polar carry from plan 03.
  - **Banned scan:** port the prototype's scan over every file in `lib/`, covering every widget and icon font in Global Constraints, plus "no hex/`Color(` outside `lib/design/tokens.dart`".
  - **Fonts:** `pubspec.yaml` lists Reem Kufi and Readex Pro, and `cupertino_icons` is gone.
  - **Reduce motion:** with `disableAnimations: true`, `tokens.motion(ctx, tokens.standard)` is `Duration.zero`.
  - **Clay widgets:** `Slab` is a semantics button that answers Enter and Space; `Mark` paints without an icon font; `PrayerOpening` keeps an Arabic name inside the sky rect with a margin (port the العشاء test).
- [ ] **Step 2: Run** `flutter test test/design`. Expected: FAIL.
- [ ] **Step 3: Implement the port.**
  - Drop the prototype-only parts (knobs, `WallTone`, `Density`, `S`).
  - Replace the "Design system: Placeholder" section of `CLAUDE.md` with the token names, the type scale, the clay vocabulary (opening = prayer, beam = axiom, diamond = intake, frond = habit, pennant = task), the banned list, and "read tokens via `context.tokens`".
- [ ] **Step 4: Run** `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(design): Clay and Sky design system from the chosen tokens`

---

### Task 3: App shell, UI providers, recovery and navigation

**Files:**
- Create: `lib/app/ui_providers.dart`, `lib/app/l10n_ext.dart`, `lib/ui/app.dart`, `lib/ui/menu_screen.dart`
- Modify:
  - `lib/main.dart`, `lib/app/now_controller.dart` (`LogActions.log` returns the event)
  - `lib/data/repos/enrollment_repository.dart` (`watchAll()`), `lib/data/repos/settings_repository.dart` (theme, haptics, wellbeing)
  - `lib/services/backup_service.dart` (`exportRawRows()`), `lib/l10n/*.arb`
- Test: `test/ui/app_test.dart`, `test/ui/recovery_test.dart`, `test/app/ui_providers_test.dart`

**Interfaces:**
- **Consumes:** plan 02 providers (`dayClockProvider`, `dayContextLoaderProvider`, `nowQueueProvider`, `eventsProvider`, `itemsProvider`, `contentProvider`, `logActionsProvider`); Task 2's `MizanTokens` and `ClayRoute`.
- **Produces:**
  - Providers in `lib/app/ui_providers.dart`:
    - `languageProvider` (`StreamProvider<Locale>`; default from the device, `ar` when the device is Arabic);
    - `arabicDigitsProvider` (`StreamProvider<bool>`);
    - `themeModeProvider` (`StreamProvider<ThemeMode>`);
    - `onboardingDoneProvider` (`StreamProvider<bool>`);
    - `enrollmentRepositoryProvider`, `enrollmentsProvider` (`StreamProvider<Map<String, PathEnrollment>>`);
    - `notificationPrefsProvider` (`StreamProvider<NotificationPrefs>`);
    - `nowViewProvider` (`StreamProvider<NowView>`).
  - `class NowView { final tz.TZDateTime now; final NowQueue queue; final DayContext ctx; }`
  - `Future<LogEvent> LogActions.log(...)`, the same parameters as today.
  - Settings keys `themeMode` (`system|light|dark`), `haptics` (bool, default true), `wellbeingCheck` (bool, default true).
  - `extension L10nX on BuildContext { AppLocalizations get l10n; String n(Object value); String joinList(List<String>); }`. `n` applies `formatDigits` from `arabicDigitsProvider`. `joinList` uses «،» in Arabic and ", " in English.
  - `MizanApp`, a `ConsumerWidget`: `MaterialApp` plumbing with `locale`, `themeMode`, `theme`/`darkTheme` carrying the `MizanTokens` extension and `NoSplash`, `home: HomeGate()`.
  - `HomeGate` shows `OnboardingFlow` until onboarding is done, then `NowScreen`.
  - `RecoveryScreen` shows on `CorruptDataException` or a boot failure.
  - `MenuScreen` destinations, each a wall row with a clay mark: Whole day, Tasks, Habits, My state, Muhasabah, Stats, Settings.
  - `Future<File> BackupService.exportRawRows()`: every table's raw rows as JSON, read in one transaction.

- [ ] **Step 1: Write the failing tests.**
  - **Locale flip:** flipping the saved language from `en` to `ar` rebuilds `MizanApp` RTL, with an Arabic ARB string on screen. This is Review Focus 1, done through the Settings screen once it exists in Task 13; here via the repository.
  - **Digits:** turning Arabic digits on makes `context.n(12)` read `١٢`.
  - **Corrupt DB:** `main()` booting on a DB with a corrupt event row shows `RecoveryScreen`, whose "Export raw data" writes a file (Review Focus 4).
  - **`log` returns the event:** `LogActions.log` returns a `LogEvent` whose id is then in `eventsProvider`.
  - **Menu:** `MenuScreen` lists the 7 destinations in Arabic and English.
  - **Banned scan:** the Task 2 scan still passes.
- [ ] **Step 2: Run** `flutter test test/ui test/app`. Expected: FAIL.
- [ ] **Step 3: Implement.**
  - Wrap `boot()` in `main()` with error handling that falls back to `RecoveryScreen`.
  - Navigation: `Navigator.push(ClayRoute(...))` only. No navigation package.
  - Add the ARB keys for every string, in en and ar.
- [ ] **Step 4: Run** `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(app): shell, UI providers, recovery screen, menu`

---

### Task 4: The Now screen and its cards

**Files:**
- Create: `lib/ui/now/{now_screen,status_line}.dart`, `lib/ui/now/cards/*.dart`
- Modify: `lib/l10n/*.arb`
- Test: `test/ui/now/now_screen_test.dart`

**Interfaces:**
- **Consumes:**
  - `nowViewProvider`, `logActionsProvider`, `contentProvider`, `enrollmentsProvider`;
  - Task 1's `NowCard.index`, `NowCard.dueAt`, `NowQueue.makeUps`;
  - Task 2's clay widgets and `Look`.
- **Produces:**
  - `NowScreen`.
  - `class CardInput { NowCard card; DayContext ctx; tz.TZDateTime now; Future<void> Function(EventKind kind, {double? amount, Map<String,Object?> payload}) log; bool Function() claim; }`, the prototype's `CardIn` without globals.
  - Paths and seasons are looked up from `contentProvider`, and enrollments from `enrollmentsProvider`.

The behaviour below follows the prototype and the review answers. Port `prototype/lib/now_screen.dart` and `cards/*`, and replace `ScrubberState`, `S` and the fixture globals with providers, ARB and `CardInput`.

- [ ] **Step 1: Write the failing tests.** Port the prototype's `now_screen_test.dart` cases onto a `ProviderScope` with an in-memory DB and a `FakeClock`. Then add the cases below.
  - **Prayer card:**
    - One opening. The Arabic name is at 72; in English the name sits beside it.
    - "Open until HH:MM" uses `deadline` (the chosen end).
    - After the chosen end, before `fullWindow` end, the card reads "Pray it now", with no time.
    - It shows "2 rak'ahs" when `shortened`, and Jumu'ah when `isJumuah`.
    - It offers no Skip, Snooze or "Not yet".
    - With `acknowledgeOnly`, swipe and Prayed log `acknowledged`.
  - **Combining while staying:** for a non-resident traveller who is Staying, the Dhuhr card shows a link "Prayed Asr with it". It logs Asr `done` at that instant (stats credit it per D2), and Asr's later card does not appear. Same for Maghrib with Isha.
  - **Critical dose beneath the prayer:** every due critical dose sits beneath the opening with plain slabs. Prayed is the single accent. The dose's Taken is `hitTestable()` at 1× and 2×, in en and ar, and is outside the prayer's swipe.
  - **Critical card:**
    - Taken, Skipped and Not sure; it ignores a fling; it shows the last logged time.
    - It turns passive ("Did you take the 08:00 dose?" with Taken / Not taken / Not sure) when `now ≥ dueAt + kCriticalFollowUp`, measured from `dueAt`, not the start (the plan 03 carry).
  - **Habit, intake and task cards:**
    - The Done slab and swipe-up both log `done`.
    - Skip today and Snooze are visible.
    - A habit shows its path step ("Juz 12, step 3 of 5"), and nothing when the mode is `noNumbers`.
    - An amount habit or intake opens a partial-amount entry ("4 of 10 pages").
    - A timed task shows its own time, not `deadline`.
  - **Make-ups:** each `makeUp` shows on the wall after the current card as "Make up last night's Qiyam". It logs `madeUp` with `targetMizanDay`.
  - **A counted day stops prompting** (spec §6.7, §6.8): once `creditedOn` is true for a habit today, its remaining timed cards leave the Now queue. For example, tasbih at floor "after one prayer" logged after Fajr prompts no more that day. The user can still log more from the day view. Test this with the rawatib and tasbih presets. This rule lives in the engine's `buildNowQueue`, added test-first in Task 1.
  - **Grouping by prayer:** habits anchored after the same prayer (rawatib, tasbih, adhkar) show as one "After Dhuhr" card listing each, and each is tickable.
  - **Fast cards:** a season fast card and an enrolled habit for the same fast show as one card.
  - **Informational cards:** the Hijri-day-1 cards `new_moon` and `monthly_recap` show as one card.
  - **Status line:**
    - It shows the axiom's own name: "Work until 16:00", "Paused for Dhuhr".
    - While Excused, a prayer break reads "On a break until 12:20", with no prayer named (the plan 01 carry).
  - **End card:** it reads "Done until Dhuhr, 11:48", with no repeated Then line (REVIEW 3). It also shows the Today's list count.
  - **Then and momentum lines:**
    - Under any other card, the Then line carries one fact.
    - When two or more cards are due before the next prayer, a momentum line reads "2 more before Isha" (spec §6.2). It never counts anytime items, and it is never filler.
  - **Season cards:**
    - They show their `body` when present, and the `scholarsDiffer` text from plan 05's copy.
    - A capped card shows its progress ("2 of 6" for Shawwal).
    - `ramadan_khatma` shows `khatmaPlan(...)`. When `stretch` is true, it also offers "Keep your N pages a day".
    - `eid_taper` opens Task 10's taper choice.
  - **Welcome back:** it shows "New day. Bismillah." after a gap of at least one day, and never shows a count of misses.
  - **Day rolls at Fajr** (Review Focus 2): with the app open at 05:00, moving the `FakeClock` past Fajr switches the Mizan day and the cards, with no welcome back.
  - **Copy scan:** the visible tree has no "late", "overdue", "missed" (except the passive dose question in its exact wording), "streak", "points", or " · " next to digits.
  - **2× Arabic** at 360×640: the head card's primary action is reachable (Review Focus 5).
- [ ] **Step 2: Run** `flutter test test/ui/now`. Expected: FAIL.
- [ ] **Step 3: Implement.**
  - Keep the prototype's one-action-per-card `claim`.
  - Keep "See the whole day", which pushes `DayScreen` (Task 6).
  - The top-right clay mark opens `MenuScreen`. A "+" mark opens the editor's kind picker (Task 7). The state switch is reached from the menu (Task 11).
- [ ] **Step 4: Run** `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(ui): Now screen and cards on the real engine`

---

### Task 5: Today's list, the reward moment, haptics, Calm mode, wellbeing check

**Files:**
- Create: `lib/ui/now/{todays_list,reward_moment}.dart`
- Modify: `lib/ui/now/now_screen.dart`, `lib/l10n/*.arb`
- Test: `test/ui/now/todays_list_test.dart`, `test/ui/now/reward_test.dart`

**Interfaces:**
- **Consumes:** `TodaysList` (now including Task 1's axiom-held items), `rewardFactFor`, the facts copy from plan 05 (`ContentBundle.copy.facts`), and the `haptics` and `wellbeingCheck` settings.
- **Produces:** `TodaysListPanel`, `RewardMoment`, `WellbeingQuestion`.

- [ ] **Step 1: Write the failing tests.**
  - **Panel layout:** grouped Intake, Habits and Tasks. Collapsed it reads "2 of 6 left". Open, it is a `Recess` with a shurafat edge.
  - **Measure items:** they show "1.25 of 3 L" with quick-add slabs (+250 ml, +500 ml) that log `amountAdded`. At the target, the item shows done.
  - **Anytime critical intake** on the list shows Taken / Skipped / Not sure, not a one-tap tick (the plan 03 carry).
  - **Adding a task:** "Add a task for today" offers the open tasks list and logs `taskPicked`. A fourth pick is refused with a quiet "Three for today", never an error colour.
  - **"Not now"** sets the panel aside until the next card.
  - **Reward moment:**
    - A worship habit completion shows "Alhamdulillah" for at most `rewardMs` (900).
    - A life habit shows one fact formatted from plan 05's fact copy; with no fact it shows a tick only.
    - Intake, tasks and prayers get a tick only.
    - The first habit completion after a gap of at least one day gets the warmest moment: "Welcome back. Alhamdulillah." for worship, or "Welcome back." for life habits. There is no count of the gap (spec §6.9, layer 4).
    - The fact also shows as one quiet line above the next card until the next action (REVIEW 8).
    - Each outcome type always fires the same haptic, and none fires when `haptics` is off.
  - **Calm mode** (`NotificationPrefs.calmMode`): no reward animation, no fact line, no run counts on any screen. Critical intake, timed tasks and adhan are unchanged.
  - **Wellbeing check:** if it is on and none was answered in the last 28 days, the end card shows "Is Mizan helping you or pressuring you?" with two plain slabs. The answer logs `wellbeingCheck` with payload `{'answer': 'helps'|'pressures'}`, and the question is never shown again within 28 days.
- [ ] **Step 2: Run** `flutter test test/ui/now`. Expected: FAIL.
- [ ] **Step 3: Implement.** Port `prototype/lib/cards/todays_list_card.dart` and the prototype's `_moment`.
- [ ] **Step 4: Run** `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(ui): Today's list, reward moment, Calm mode, wellbeing check`

---

### Task 6: Day view — sun band, periods, moving an item

**Files:**
- Create: `lib/ui/day/{day_screen,plan,band}.dart`
- Test: `test/ui/day/day_plan_test.dart`, `test/ui/day/day_screen_test.dart`

**Interfaces:**
- **Consumes:** `dayContextLoaderProvider` (`loader.load(day)` for any day), `EventKind.moved`, `ItemRepository.update`.
- **Produces:**
  - `DayScreen({CivilDate? day})`.
  - `DayPlan planDay(DayContext ctx, {required tz.TZDateTime now, required AppLocalizations l10n})`, ported from `prototype/lib/day/plan.dart`.

- [ ] **Step 1: Write the failing tests.** Port `prototype/test/day_plan_test.dart` and `day_view_test.dart`. Then add:
  - **Previous and next day:** the back and forward marks load the neighbouring Mizan days. A past day shows done ticks.
  - **Moving an item:** long-press a timed habit, choose a new time, and the screen asks "Just today" or "From now on".
    - "Just today" logs `moved` with `{'start':'H:MM'}`, and the item appears at the new time today only.
    - "From now on" writes a new item revision effective today.
  - **Reschedule helper:** a missed one-off timed task shows "Pick a new time". Saving writes a revision with a new `OnceRepeat` date and time. No penalty copy.
  - **Made-up prayer:** a past prayer with no log, after its full window, offers "I prayed it". This logs `madeUp` (spec §6.4, Muslim 684). It is never offered while the window is open, and never on an Excused day.
  - **Overlapping axioms** (the plan 03 carry): two overlapping axioms show as two pieces each, side by side. A `breakAt` set away from the prayer's start draws the gap at the break time, not at the prayer.
  - **Excused day:** prayers appear only as neutral period boundaries, and the word "excused" appears nowhere.
  - **2× Arabic** at 360×640: the back mark and the list scroll work.
- [ ] **Step 2: Run** `flutter test test/ui/day`. Expected: FAIL.
- [ ] **Step 3: Implement** the port. Combined windows show only when `onTheRoad`, and break notes use `fullWindow`.
- [ ] **Step 4: Run** `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(ui): day view on the sun's path, move just today`

---

### Task 7: Item editor — intake, habit, task

**Files:**
- Create: `lib/ui/editor/{item_editor,preset_picker,timing_step,repeat_step,kind_fields}.dart`
- Test: `test/ui/editor/item_editor_test.dart`

**Interfaces:**
- **Consumes:**
  - plan 05's `ContentBundle.presets` (`PresetPack`: `intake`, `habits`, `tasks`);
  - `ItemRepository.create` and `update`;
  - `Item.validate()`;
  - `NotificationScheduler.ensurePermission()`.
- **Produces:**
  - `Future<void> showItemEditor(BuildContext, {ItemKind? kind, String? itemId})`, a full-screen `ClayRoute` flow.
  - `Item buildItem(EditorDraft draft)`, a pure function that is unit-tested.
  - `class EditorDraft`, holding every field below.

Steps, in order (spec §6.1–§6.7):
1. kind;
2. name, or pick a preset;
3. **"Does this have a time?"**;
4. timing: anytime (day / week / month), fixed (+ optional duration), window (each end a clock or an anchor), or after an event (anchor + optional deadline). Anchors are each prayer's start and end, sunrise, an axiom's start or end, and another item's done;
5. repeat: once, daily, weekdays, X per week/month, every N days, monthly Gregorian or Hijri, linked, plus start and end dates;
6. kind fields:
   - intake: amount type (tick/count/measure), unit, target, quick-adds, Critical switch, and "Show the name on the lock screen" (off by default);
   - habit: class, floor;
   - task: notes, location text, deadline, lead-time reminder (1 hour for timed tasks);
   - all kinds: "allowed during" axioms.

- [ ] **Step 1: Write the failing tests.**
  - **Timing branches:** `buildItem` produces a valid `Item` (`validate()` empty) for each timing mode × each kind. Anytime cannot be combined with other timings: adding a second timing to anytime is disabled.
  - **Defaults:** a medicine preset defaults Critical on, and a supplement preset Critical off. An anytime item defaults to period `day`.
  - **Permission on first need:**
    - Saving the first critical intake calls `ensurePermission()` once.
    - Saving the first timed task with a reminder calls it.
    - A non-critical anytime intake never calls it.
    - Denial still saves the item and shows one quiet line.
  - **"Make this a habit":** on an intake or a recurring task, it writes a new revision with kind `habit`, keeping the same item id and history.
  - **Habit timing suggestions:** creating a habit suggests "After [prayer]" anchors only for prayers the user said they keep (onboarding), plus axiom and other anchors.
  - **Disliked times:** a worship-voluntary habit timed (fixed, or a window start) inside `PrayerDay.dislikedTimes` for today shows one note: "This time is one in which voluntary prayer is disliked". It also offers the nearest allowed time. Saving is never blocked.
  - **2× Arabic** at 360×640: Next and Save are reachable on every step.
- [ ] **Step 2: Run** `flutter test test/ui/editor`. Expected: FAIL.
- [ ] **Step 3: Implement.**
  - Each step is one wall page with carved choices (`Slab` `sunk`).
  - Clock pickers are clay wheels built on `ListWheelScrollView` with clay styling, not `showTimePicker` (Material).
  - Validation errors use `Item.validate()` messages, mapped to ARB keys.
- [ ] **Step 4: Run** `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(ui): item editor with "Does this have a time?"`

---

### Task 8: Axioms and their exceptions

**Files:**
- Create: `lib/ui/axioms/{axiom_editor,axiom_exceptions}.dart`
- Test: `test/ui/axioms/axiom_test.dart`

**Interfaces:**
- **Consumes:** `ItemRepository`; events `axiomOff` and `axiomHoursChanged`; `PrayerSettings.breakMinutes`; `Item.details['breakAt']`.
- **Produces:** `AxiomEditor({String? itemId})` and `AxiomExceptions(String axiomId)`.

- [ ] **Step 1: Write the failing tests.**
  - **Creating an axiom:** name, weekday blocks (start and end, each a clock or an anchor), and an optional travel buffer before and after. The buffer widens the saved window. The raw minutes are kept in `details['buffer']` = `{'before':m,'after':m}` so the editor can show them again.
  - **Prayer breaks:** a length per prayer (default 20, saved to `PrayerSettings.breakMinutes`) and an optional fixed time per prayer (saved to `details['breakAt']`).
  - **Exceptions:**
    - "Off today" logs `axiomOff` for today.
    - "Different hours today" logs `axiomHoursChanged` `{'start','end'}`.
    - "Exception period" (from → to, at most 120 days) logs one `axiomOff` per day in the range. Showing that period again lists it as one row with "Undo period", which undoes them all.
  - **Ramadan hours:** a period with different hours logs `axiomHoursChanged` per day.
  - **2× Arabic** at 360×640: Save is reachable.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** Reach the axiom screens from Settings → "My commitments" and from the status line, where a long-press on the banner opens that axiom's exceptions.
- [ ] **Step 4: Run** `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(ui): axioms, prayer breaks and exceptions`

---

### Task 9: Tasks and daily picks

**Files:**
- Create: `lib/ui/tasks/task_list_screen.dart`
- Test: `test/ui/tasks/task_list_test.dart`

**Interfaces:**
- **Consumes:** `itemsProvider` (kind task), `taskPicked` and `taskUnpicked`, `kTaskPicksPerDay`, `taskStats`.
- **Produces:** `TaskListScreen`.

- [ ] **Step 1: Write the failing tests.**
  - **Sections:** "For today" (picks, at most 3), "Still open" (undone untimed tasks, oldest first, with no red and no "overdue"), and "Coming up" (timed tasks in the next 7 days).
  - **Picking:** picking a 4th shows "Three for today" and logs nothing.
  - **Deadlines:** a task with a deadline of today joins Today's list automatically. Its row says "Due today", not "overdue".
  - **Done:** marking a task done here logs `done` with the occurrence key from the queue's `TodayEntry` or `NowCard`.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(ui): task list and three picks for today`

---

### Task 10: Habits, paths, step-ups and graduation

**Files:**
- Create: `lib/ui/habits/{habit_library,enroll_screen,habit_screen}.dart`
- Test: `test/ui/habits/habits_test.dart`

**Interfaces:**
- **Consumes:**
  - `ContentBundle.paths`;
  - `generateCustomPath` plus plan 05's custom-path copy;
  - `EnrollmentRepository.enroll`, `pathProgress`, `consistencyFor`;
  - `stepUpEligible`, `graduationEligible`, `onTimeUnits`;
  - `stepUpAccepted`, `currentFloor`.
- **Produces:** `HabitLibrary`, `EnrollScreen(PathDef)`, `HabitScreen(String itemId)`.

- [ ] **Step 1: Write the failing tests.**
  - **Library:** it lists every path in Arabic and English, grouped Worship / Life, plus "Your own habit".
  - **Enrolling:**
    - The user picks one of the path's 2–3 floors, with the smallest preselected.
    - The if-then sentence ("After Fajr, I will read 1 page") is built from the chosen anchor and floor.
    - Saving creates the habit item and its `PathEnrollment` (`contentVersion` = the path's `version`).
  - **Head start:** with existing logged history, the enroll screen shows "You've already done 3 of 7". The numbers come from `pathProgress` over real events, never invented.
  - **Habit screen:**
    - rolling consistency ("21 of the last 28 days"), with reserves left shown neutrally;
    - path rung and step;
    - early in a rung it frames progress made, and near the end what remains (spec §6.8);
    - modes: normal, "Just mark done, no numbers", paused;
    - a "Graduate" offer appears only when `graduationEligible`.
  - **Step-up:** when `stepUpEligible`, a quiet offer "Ready for 2 pages?" appears. Accepting logs `stepUpAccepted` with `amount` = the new floor. Declining hides it for 14 days. It never applies automatically (red line 8).
  - **Graduation:** accepting writes a revision with `mode: graduated`. The habit then lives on Today's list.
  - **Eid taper** (spec §6.11): from the `eid_taper` card, the user picks **one** habit that was active in Ramadan. It is kept at its path's smallest floor, re-enrolling with `floor` = `floors.first`. The others are left as they are. Nothing is offered when no habit was active.
  - **Calm mode:** the habit screen hides runs and the longest run.
  - **2× Arabic** at 360×640: Save on the enroll screen is reachable.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(ui): habit library, enrolment, step-up and graduation offers`

---

### Task 11: My state — Excused, Sick, Travelling

**Files:**
- Create: `lib/ui/state/state_screen.dart`
- Test: `test/ui/state/state_screen_test.dart`

**Interfaces:**
- **Consumes:** `statePeriodsFrom`, events `stateStarted` and `stateEnded` (payload keys `type`, `plannedEndUtc`, `travelMode`, `added`, `removed`), `isResident`, `PrayerSettings.travelStayRule`.
- **Produces:** `StateScreen`.

- [ ] **Step 1: Write the failing tests.**
  - **One tap each:** Excused, Sick and Travelling each start with one tap, and an optional planned end. None asks a reason (red line 10).
  - **Travelling:**
    - It asks once: "On the road" or "Staying in a city".
    - Switching mode logs `stateEnded`, then a later `stateStarted` with the new mode, 1 ms later. The engine's same-instant guard is respected.
    - Staying with a planned end more than 4 days away, under `ibnBaz4Days`, shows one neutral line: "Staying more than four days: pray in full, without combining."
  - **Reward line:** the hadith of Bukhari 2996 is quoted for Sick and Travelling. For Excused it uses the «يُرجى» wording (D8). It never appears as a reason to skip deeds while travelling.
  - **Scope:** "What this covers" lists the default scope and lets the user add or remove items. This writes a new `stateStarted` with `added` and `removed` after a `stateEnded`.
  - **Excused Quran:** the Quran setting text quotes the scholars' positions (D8), not "scholars differ".
  - **Privacy:** no summary, stats screen or muhasabah screen ever shows an Excused period or its days. A test scans those screens for an excused day.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** The screen is reachable from Menu → My state. A started state shows as a single quiet line in the status line ("Travelling, staying"), never for Excused.
- [ ] **Step 4: Run** `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(ui): state periods with travel modes`

---

### Task 12: Onboarding

**Files:**
- Create: `lib/ui/onboarding/onboarding_flow.dart`, `tool/cities_arabic.dart` (a one-off build script that adds an `arabicName` column from GeoNames `alternateNamesV2`, `isolanguage=ar`)
- Modify: `assets/cities/cities.csv`, `lib/services/location_service.dart` (search the Arabic names; tell `denied` from `deniedForever`)
- Test: `test/ui/onboarding/onboarding_test.dart`, `test/services/location_service_test.dart` (Arabic search)

**Interfaces:**
- **Consumes:**
  - `LocationService.fromDevice()` and `search()`;
  - `suggestedMethodFor`;
  - `SettingsRepository.saveLocation`, `savePrayerSettings`, `saveLanguageCode`, `setOnboardingDone`;
  - Task 7's editor and Task 10's enrolment.
- **Produces:**
  - `OnboardingFlow`.
  - `LocationResult fromDevice()`, where `sealed LocationResult` is `Located(GeoLocation)`, `Denied`, `DeniedForever` or `Unavailable`.
  - Settings key `keptPrayers` (`Set<PrayerId>`).

Pages, in order (spec §6.16):
1. language;
2. location (GPS or a city search that accepts Arabic or Latin);
3. calculation method (auto-suggested and changeable);
4. "Which prayers do you already pray regularly?";
5. your commitments (skippable);
6. 1–3 habits from the library or your own, each with an if-then sentence and the smallest floor;
7. optional intake and tasks (now or later);
8. the honest-copy page ("Most habits take two to five months; missing a day won't undo your progress") with the privacy line ("Everything stays on this phone").

- [ ] **Step 1: Write the failing tests.**
  - **City search:** searching "الرياض" finds Riyadh. Searching "Riyadh" still finds it.
  - **Location denial:** denied GPS shows the city search with one line. Denied-forever adds "Open Settings". Neither blocks progress.
  - **No permission wall:** the notification permission is never requested anywhere in onboarding.
  - **Kept prayers:** the prayers chosen as "kept" are saved, and only those are offered as habit anchors in step 6.
  - **Skipping:** skipping commitments and habits still finishes onboarding. Finishing sets `onboardingDone` and lands on `NowScreen`.
  - **Copy:** no "21 days" and no streak claims. A copy scan covers every onboarding page.
  - **2× Arabic** at 360×640: each page's Next is reachable.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
  - Run `dart run tool/cities_arabic.dart` once (it downloads GeoNames on this PC) and commit the regenerated CSV. Keep the CSV under 4 MB.
  - Also add an Arabic `ios/Runner/ar.lproj/InfoPlist.strings` with the location-permission purpose string (the plan 02 carry).
- [ ] **Step 4: Run** `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(ui): onboarding with Arabic city search`

---

### Task 13: Settings, notifications and prayer settings

**Files:**
- Create: `lib/ui/settings/{settings_screen,prayer_settings,notification_settings}.dart`
- Modify:
  - `lib/services/flutter_notification_platform.dart`: localized channel names, and action labels refreshed on language change;
  - `lib/services/notification_service.dart`: digest body lists names (Task 1's `args['names']`); rotated wording from plan 05's copy.
- Test: `test/ui/settings/settings_test.dart`, `test/services/notification_service_test.dart` (digest names, rotation, localized channels)

**Interfaces:**
- **Consumes:**
  - `PrayerSettings.copyWith` fields: `method`, `asr`, `highLat`, `adjustments`, `hijriOffsetDays`, `jumuahAsDhuhr`, `travelCombining`, `travelStayRule`, `logPrayers`, `quranInExcused`, `weekStart`;
  - `NotificationPrefs` fields: `adhan`, `digestAfter`, `axiomStartReminder`, `calmMode`, `muhasabahReminder`;
  - `NotificationService.exactAlarmsAllowed()` and `requestExactAlarms()`;
  - `NotificationScheduler.ensurePermission()`.
- **Produces:** `SettingsScreen`, `PrayerSettingsScreen`, `NotificationSettingsScreen`.

- [ ] **Step 1: Write the failing tests.**
  - **Every setting:** each field above has a control, and changing it persists and re-plans (the scheduler `runNow` fires).
    - The Hanafi Asr choice shows that combining turns off, and that Asr's chosen end does not apply (D9).
    - "Use prayers as anchors only" sets `logPrayers` false.
  - **Corrupt prayer settings:** when the stored settings are corrupt, Settings shows "Review your prayer settings" at the top instead of silently using MWL (the plan 02 carry).
  - **Adhan:** enabling adhan for any prayer calls `ensurePermission()`. If exact alarms are not allowed (Android), it shows one notice with "Allow exact alarms" → `requestExactAlarms()` (Review Focus 3). With permission denied, the toggle stays on, and a quiet line says notifications are off in system settings.
  - **Digests:** choose after which prayers (at most 3). The digest text lists what's due ("Quran wird, Vitamin D, and 2 more") in the chosen language and digit style.
  - **General settings:** language, digits, theme (system/light/dark), haptics, Calm mode, wellbeing check, and muhasabah reminder.
  - **Locale flip deep in a screen** (Review Focus 1): flipping the language on this screen flips every visible string and direction. Then every number reads Arabic-Indic when digits are Arabic.
  - **Localized channels:** Android channel names follow the language, and a re-init on language change updates action labels.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** Clay controls only: carved choices for enums, and a clay toggle built from `Tap` + `Mark`, never `Switch`.
- [ ] **Step 4: Run** `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(ui): settings, prayer settings, notifications`

---

### Task 14: Data — export, import, delete all

**Files:**
- Create: `lib/ui/settings/data_screen.dart`
- Modify: `pubspec.yaml` (`flutter pub add share_plus file_picker`), `lib/l10n/*.arb` (ImportError texts)
- Test: `test/ui/settings/data_screen_test.dart`

**Interfaces:**
- **Consumes:** `BackupService.exportJson()`, `exportEventsCsv()`, `importJson(File)`, `deleteAll()`, `ImportError`.
- **Produces:** `DataScreen`. Sharing and picking sit behind `abstract class FilePorts { Future<void> share(File f); Future<File?> pick(); }`, with a plugin-backed default, so tests use a fake.

- [ ] **Step 1: Write the failing tests.**
  - **Export:** "Export everything (JSON)" and "Export history (CSV)" call `share` with the file from `<temp>/exports` (the plan 02 carry).
  - **Import:**
    - It first explains that the import replaces everything on this phone, with "Replace".
    - Success shows "Restored" and the Now screen rebuilds from the restored data.
    - Each `ImportError` code shows its own localized sentence, and `invalidData` also covers I/O failures.
  - **Delete all:** it asks twice. The second confirm is a slab "Delete everything", in plain ink, never red. Afterwards the app returns to onboarding.
  - **Privacy copy:** "Everything stays on this phone. After an import, the previous data is kept until you delete all" (the plan 02 carry).
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run** `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(ui): data export, import and delete all`

---

### Task 15: Muhasabah and stats

**Files:**
- Create: `lib/ui/review/{muhasabah_screen,stats_screen}.dart`
- Test: `test/ui/review/muhasabah_test.dart`, `test/ui/review/stats_test.dart`

**Interfaces:**
- **Consumes:**
  - `dayReview`, `prayerConsistency`, `consistencyFor`, `pathProgress`;
  - `intakeStats`, `axiomTime`, `taskStats`;
  - `wellbeingCheck` events;
  - Task 1's muhasabah reminder (its tap opens `MuhasabahScreen`).
- **Produces:** `MuhasabahScreen`, `StatsScreen`.

- [ ] **Step 1: Write the failing tests.**
  - **Muhasabah:**
    - "Blessings to thank for" lists today's `done`.
    - "To return to" lists `open`, with no shame words.
    - The five prayers' rolling "within window" consistency is shown privately ("19 of the last 28").
    - It ends with one next small step: the first open habit with its anchor, for tomorrow.
    - The quote "Take yourselves to account…" is attributed to Umar.
    - There is no total of good deeds and no "accepted".
  - **Stats:**
    - per habit: rolling consistency, a 28-unit heatmap (filled marks, never red), longest run, path progress;
    - intake: amounts per day and consistency, with critical intake as a neutral dose log;
    - axiom hours per week and exceptions;
    - tasks done, appointments kept, rescheduled;
    - season recaps ("this Ramadan vs last Ramadan" when both exist);
    - wellbeing answers over time.
    - There is no composite score and no percentage.
  - **Calm mode:** runs are hidden.
  - **Excused privacy:** an Excused period produces no visible gap marker, no label, and no change in the "of 28" wording.
- [ ] **Step 2: Run.** Expected: FAIL.
- [ ] **Step 3: Implement.** Charts are clay painters: a heatmap of carved squares. No chart package.
- [ ] **Step 4: Run** `flutter analyze && flutter test`. Expected: PASS.
- [ ] **Step 5: Commit** `feat(ui): muhasabah and stats`

---

### Task 16: Goldens, smoke tests, verification on devices

**Files:**
- Create: `test/goldens/screens_golden_test.dart` (tag `golden`, skipped by default via `dart_test.yaml`), `integration_test/app_smoke_test.dart`, `Docs/app/REVIEW.md`
- Modify: `dart_test.yaml`, `Docs/superpowers/plans/2026-12-14-mizan-00-roadmap.md` (status)

**Interfaces:**
- **Consumes:** every screen.
- **Produces:**
  - `Docs/app/screens/*.png`: Now (08:05 dose, 12:00 Dhuhr with a dose beneath, end card), Today's list open, day view, editor timing step, onboarding location, settings, muhasabah and stats. Each in en/ar × light/dark at 390×844, with real fonts.
  - `Docs/app/REVIEW.md` for the owner.

- [ ] **Step 1: Write the golden test** for the states above, and the integration smoke test. The smoke test:
  1. completes onboarding with the city "Riyadh";
  2. adds a critical intake at the next minute;
  3. sees its card;
  4. taps Taken;
  5. opens the day view;
  6. switches to Arabic;
  7. confirms the RTL Now screen.
- [ ] **Step 2: Run the goldens** `flutter test --tags golden --run-skipped --update-goldens`. Expected: PNGs written. Look at every one before committing.
- [ ] **Step 3: Run the smoke test on Android.** Start the emulator with `flutter emulators --launch mizan_pixel`, then run `flutter test integration_test/app_smoke_test.dart -d emulator-5554`. Expected: PASS.
- [ ] **Step 4: Build** with `flutter build apk --debug`. Expected: it succeeds.
  - **iOS (on the owner's Mac):** `flutter build ios --no-codesign` and the smoke test on an iPhone simulator. Write these exact commands in `Docs/app/REVIEW.md`, since this PC cannot run them.
- [ ] **Step 5: Run the full verification:**
  - `cd packages/engine && dart analyze && dart test`
  - `flutter analyze && flutter test`
  - `cd prototype && flutter test` (the prototype must still pass; it shares the engine)

  Expected: all PASS.
- [ ] **Step 6: Commit** `test(app): goldens, Android smoke test, owner review sheet`, then push with `git push origin reboot --follow-tags`.
