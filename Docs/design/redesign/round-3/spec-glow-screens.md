# Glow: the whole app (spec)

**Canvas:** "Mizan redesign: Glow" (https://claude.ai/artifact/JAriLTuadRcJUJz85sCJ1Y).

**Pages:** Components, then the screens in the analysis §7 order, then widgets.
- **Every screen:** English dark and Arabic dark.
- **Also in light:** Now, onboarding and the Android widgets.

**Source:**
- **Pieces:** `build/kit.css` (components), `build/screens.src.html`, `build/now.src.html`, `build/overlays.src.html`, `build/widgets.src.html` and `build/components.src.html`.
- **Generator:** `build/gen.py` writes the canvas files to `glow/project/` and local previews to `glow/preview/`.

**Values not repeated here** are in `spec-glow.md`:
- palette, per period, in both themes;
- Readex Pro and the type scale;
- the glass shader parameters;
- the Now motion timings.

**Units:**
- 1 px in the prototype = 1 dp. The frame is 390 × 844.
- Top and bottom offsets are measured from the safe area as drawn: the top row starts 48 dp from the screen top, and the dock sits 40 dp above the bottom edge.
- In Flutter, place them with `SafeArea` plus the insets below.

**Defaults the owner set:**
- Glow follows the phone's light or dark setting; dark is the lead.
- "الحمد لله" is shown in Arabic script in both languages.

## 1. Rules that hold on every screen

- **Glass budget: at most two layers.**
  - Layer 1 is the one glass capsule.
  - Layer 2 is a sheet or the menu, while open.
  - Inside a sheet, the action is a **fill**, never glass (A1: "avoid glass on glass").
- **Where the glass is drawn:**
  - **Over the field only** (Now, onboarding, any screen where nothing scrolls under the capsule): the field shader draws the capsule from uniforms, at no backdrop cost.
  - **Where content scrolls under it:** the capsule is a `BackdropFilter.grouped` in a `BackdropGroup` with `ImageFilter.shader` (Impeller), falling back to `ImageFilter.blur(sigmaX: 12, sigmaY: 12)` plus tint.
  - **Scroll edge:** content dissolves over the 48 dp above the dock (A1 scroll edge effect), using a `ShaderMask` with a linear fade.
- **The field on secondary screens is dimmed** (class `dim`): the horizon glow drops to 60% strength and 18% height, so lists stay calm. The light still answers touch.
- **Neumorphism stays on secondary controls:** discs, pills, choice rows, wells (fields, wheels, toggle tracks). Raised things sink when pressed; glass lifts.
- **Copy:**
  - start-aligned (right in Arabic), sentence case;
  - no red, no "late", no "overdue", no counts of misses.
- **Mirroring:**
  - **Mirrored in Arabic:** layout, chevrons, slide directions, toggle travel.
  - **Never mirrored:** the field's sun position, clock-time wheels (they stay left to right, like a clock: A6), and the 28-day grid's time order.

## 2. Components

**States:** every component has rest, pressed, disabled and focus.
- **Focus:** always a 3 dp ring in the theme's focus colour (dark `#F5F6FF`, light `#1B1E4B`) with a 3 dp gap.
- **Touch targets:** ≥ 48 dp.
- **Reduce Motion:** every animation below becomes a 160 ms linear crossfade.

| Component | Size and shape (dp) | States | Animation: trigger, duration, curve | Flutter build |
|---|---|---|---|---|
| **Glass capsule** (the one action) | **Size:** height 68, full width less `EdgeInsetsDirectional.symmetric(horizontal: 20)`; radius 34. **Label:** 19/24 w500 (Arabic 21). **Colours:** dark is pearl glass with `#0A0B1E` text; light is ink-indigo glass with `#F5F6FF` text. | **Rest:** glass. **Pressed:** lifts and lights. **Disabled:** no glass, a white 7% (light: ink 6%) fill and inkSoft label. **Focus:** ring. | **Down:** scale (1.025, 1.07), 140 ms `cubic-bezier(.2,.8,.3,1)`; light from within at the finger (sigma 46 dp) in 120 ms. **Up:** spring back, stiffness 380, damping 16 (≈ 520 ms). **Appear / leave:** materialize, 480 ms ease-in-out (`spec-glow.md`). | A `GlassCapsule` widget: `Listener` (press point → uniform), `SpringSimulation`, `Semantics(button: true)`, `FocusableActionDetector`; `HapticFeedback.selectionClick` on down. Drawn by the field shader, or by the grouped backdrop described in §1. |
| **Fill button** (inside sheets) | Height 56, radius 28; the same colours with no glass | Rest, pressed (scale 0.97), disabled, focus | Press 120 ms ease | `DecoratedBox` + `AnimatedScale` |
| **Secondary pill** | Height 48, padding `EdgeInsetsDirectional.symmetric(horizontal: 20)`, radius 24; 16/20 (Arabic 17); raised surface `rgba(24,26,56,.78)` (light: white 80%) | **Rest:** raised (shadows: dark `0 -1 2 white 7%`, `0 6 16 black 55%`). **Pressed:** sunk (inset `0 3 8 black 60%`). **Disabled:** 55%, no shadow. **Focus.** | Raised ↔ sunk and scale 0.97, 120 ms ease | `DecoratedBox` (outer `BoxShadow`s) + `CustomPainter` inner shadow (Flutter has no inset shadow) + `AnimatedScale` |
| **Disc** (back, More, add) | 48 × 48, radius 24; icon 22, stroke 1.8 | Same as the pill | Same, 140 ms | Same; the back chevron is mirrored with `Directionality` |
| **Choice set: one** | **Rows:** min height 60, padding `EdgeInsetsDirectional.symmetric(horizontal: 18, vertical: 10)`, radius 22, gap 10; marker ring 24 (1.5 dp, inkSoft); text 17/24 (Arabic 18/28). **Short answers:** pills instead. | **Rest:** raised. **Chosen:** sunk, a 2 dp horizon line inside the bottom edge, and the marker filled with the horizon colour, a tick and a 12 dp glow. **Pressed:** scale 0.985. **Disabled.** **Focus.** | Marker fill 200 ms ease; tick fades 160 ms; the row sinks over 140 ms | Custom `ChoiceRow`s in a group, with `Semantics(inMutuallyExclusiveGroup: true, checked:)` |
| **Choice set: several** | Pills with an 18 dp tick before the label, or rows with a square marker (radius 8) | Same; chosen shows the tick | Tick appears over 160 ms | `Semantics(checked:)` |
| **Toggle** | **Track:** 60 × 36, radius 18, sunk well. **Knob:** 28, inset 4, pearl. **Hit area:** 48. | **Off:** sunk track. **On:** track horizon at 85% with a 16 dp glow. **Held:** the knob scales ×1.18 and turns to glass (white 55% plus a rim); Apple's toggles take Liquid Glass while touched (A2). **Disabled:** 45%. **Focus:** ring on the track. | Knob travels 24 dp with a spring (stiffness 500, damping 22 ≈ 320 ms); track colour 240 ms | A custom `GlowToggle`: `AnimatedAlign(AlignmentDirectional.centerStart → centerEnd)` + `AnimatedContainer`. Not the Material `Switch` (banned). |
| **Text field** | Height 56 (multi-line 64–84), radius 20, padding `EdgeInsetsDirectional.symmetric(horizontal: 18)`, text 18/24; sunk well; caret in the horizon colour; placeholder inkSoft | **Rest:** sunk. **Focus:** a 1.5 dp inner rim in the horizon colour and a 4 dp halo at 20%. **Disabled:** 50%. **Hint:** a 14 dp inkSoft sentence below. Never red. | Rim 200 ms ease | `EditableText` in a custom decoration (no Material `TextField`) |
| **Wheel** (time, value) | **Well:** 220 tall, radius 24, sunk. **Items:** 44 tall, 22 dp, inkSoft. **Selected:** 26 dp, ink. **Band:** a 48 dp glass lens inset 14, with a top rim and a 1.5 dp horizon rim at the bottom. **Columns:** 96 wide; the unit at 17 dp inkSoft. | **Scrolling:** items swell toward the band (×1.2) and fade toward the edges (mask from 38% to 62%). **Focus:** ring on the column. **Disabled.** | **Snap:** item extent 44. Haptic `selectionClick` on each item. | `ListWheelScrollView.useDelegate` with `FixedExtentScrollPhysics`, `useMagnifier: true`, `magnification: 1.2`, `diameterRatio: 3` (nearly flat). Clock-time wheels sit in `Directionality(textDirection: TextDirection.ltr)`. |
| **List row** | Min height 60, padding `EdgeInsetsDirectional.symmetric(horizontal: 6, vertical: 8)`; title 17/24 (Arabic 18/28); secondary line 14/20 inkSoft; value at the end, 16 inkSoft; chevron 18 at the end; 1 dp hairline (white 8%, light: ink 9%) | **Pressed:** white 7% fill, radius 16. **Focus.** **Disabled.** | Fill 120 ms ease | A custom `Row` in `FocusableActionDetector` (no `ListTile`) |
| **Group label** | 15/20 (Arabic 16/26) inkSoft, `EdgeInsetsDirectional.fromSTEB(6, 8, 6, 0)` | n/a | none | `Text` |
| **More** (one fixed place, one step down) | A list row reading "More options", with a down chevron, at the end of the screen's content | **Collapsed** or **open**. It never hides or moves itself (analysis §7 rule 1). | **Open:** height grows with a spring (≈ 320 ms) and the chevron rotates 180° (320 ms, `cubic-bezier(.3,1.5,.5,1)`) | `AnimatedSize` + `AnimatedRotation`; the content is plain rows under fixed group labels |
| **Sheet** | **Position:** `EdgeInsetsDirectional.all(8)` from the screen edges; radius 40, concentric with the 48 dp device corner. **Padding:** `EdgeInsetsDirectional.fromSTEB(24, 12, 24, 28)`, gap 14. **Grabber:** 36 × 5. | **Open:** glass, blur 15 sigma (30 dp), saturation ×1.5, tint dark `#10122A` 84% (light `#F6F7FC` 86%), top rim 1 dp white 22%. **Scrim:** black 55% (light: ink 25%). | **Open:** rises from below with a spring (stiffness 300, damping 24 ≈ 520 ms); scrim fades in 280 ms. **Close:** 360 ms ease-in, or drag down with velocity projection (A5). Tap the scrim to close. | A custom `ModalRoute` with a `BackdropFilter` (counts as glass layer 2). Not `showModalBottomSheet` (banned). |
| **Menu** | **Position:** `PositionedDirectional(end: 20, top: 104)`, width 240, radius 28, padding 8. **Rows:** 52 tall, radius 20, 17 dp. | Glass, like the sheet. **Pressed row:** white 7%. | **Open:** scale 0.9 → 1 from its anchor corner (top end), blur 6 → 0 and opacity, 360 ms `cubic-bezier(.3,1.4,.5,1)`. **Close:** 220 ms. | `OverlayPortal` + a custom transition; `Semantics(role: menu)` |
| **Empty state** | One lead line (22/28) and one secondary pill, start-aligned, with 16 between them. No picture. | none | none | `Column` |
| **Today's list (collapsed)** | **Pill:** height 56, radius 28, raised. **Contents:** "Today's list" at the start, "4 left" in inkSoft and an up chevron at the end. **Place:** on Now it sits where the capsule was, `EdgeInsetsDirectional.fromSTEB(20, 0, 20, 46)` from the bottom, once the queue ends. | Rest, pressed (sinks), focus | **Appears:** 480 ms after the capsule leaves (520 ms delay), fading and rising 8 dp | `AnimatedSwitcher` |
| **Today's list (open)** | **A sheet:** title 22, then the count. **Rows:** min 56. **Tick:** a 48 target with a 26 ring. **Water row:** "750 of 2000 ml" at 14 inkSoft, and a "+250 ml" pill 40 tall inside a 48 hit area. | **Tick done:** the ring fills with the horizon colour, the tick draws and the row text turns inkSoft. **Water at 2000 ml:** ticked automatically. **Count:** counts down to "All done". | **Ring fill:** 240 ms. **Tick draw:** 240 ms with an 80 ms delay. **Press:** the ring scales 0.88 (spring). **Count change:** 200 ms. | A custom row; `CustomPainter` tick via `PathMetric.extractPath` |

## 3. Screens

**Frame (unless noted):**
- **Top row:** 48 tall, `EdgeInsetsDirectional.fromSTEB(24, 48, 24, 0)`.
- **Body:** `EdgeInsetsDirectional.fromSTEB(24, 124, 24, 132)`. It becomes `fromSTEB(24, 124, 24, 196)` when quiet pills sit above the capsule, and `(24, 124, 24, 40)` when there is no capsule.
- **Dock:** `EdgeInsetsDirectional.fromSTEB(20, 0, 20, 40)`, with the quiet pills 14 above the capsule and inset 4.
- **Page title:** 34/42 w300 (Arabic 36/54).
- **Gap between body blocks:** 20.

**Glass:** the count per screen includes open overlays.

### 3.1 Now (playable: English dark, Arabic dark, English light)

**Field:** full strength, horizon at the bottom.

**Layout:**
- **Top row:** the status line at the start ("Work until 16:00 · Paused for Dhuhr" while the prayer is open, then "Work until 16:00") and the More disc at the end.
- **Text block:** `EdgeInsetsDirectional.fromSTEB(8, 132, 8, 124)` with inner padding 16.

**Glass:** 1 (capsule); 2 with the menu or Today's list open.

| Card | Content | Actions |
|---|---|---|
| Prayer | **Hero** 96/100 w250 (Arabic 104/136 w300) and "Open until 15:21" (body 19/28 inkSoft) | Capsule "Prayed". No skip, no snooze. |
| الحمد لله | 60/88 w300, Arabic script in both languages, on screen ≈ 0.9 s. **Bloom:** one ring of horizon light from the capsule (`spec-glow.md` motion 6). | Capsule shows a tick |
| Habit after the prayer | **Label:** "After Dhuhr". **Title:** 40/48 w300. | Capsule "Done"; pills "Skip today" and "Later" at the bottom of the text block. Skipping slides the text 32 dp toward the reading end. |
| Medicine dose | **Label:** "13:00 dose". **Title:** the medicine name. **Line:** "Last taken yesterday 13:04" (17/24 inkSoft). **No bloom and no light swell:** a plain tick (red line 4). | Capsule "Taken"; pills "Skipped" and "Not sure" |
| Medicine, after 30 min | Title "Did you take the 13:00 dose?"; the name as the label | Same three answers |
| End | "Done until Asr" (lead, inkSoft) and "15:21" (hero). **The capsule leaves, and the field moves to Asr over 1.4 s.** | The Today's list pill |
| End, every 28 days | Adds "Is Mizan helping you or pressuring you?" (17) and two pills, "Helping" and "Pressuring", above the list pill | Two pills |
| Welcome back after a gap | Lead "New day. Bismillah." above the prayer hero. No count of misses. | Capsule |
| Missed night wird, next morning | Label "From last night"; title "Night wird: Al‑Mulk" (non-breaking hyphen) | Capsule "Done"; pill "Not today" |
| After Asr's chosen end | Hero "Asr"; line "Pray it now" in inkSoft. **Neutral: never "late", never red.** | Capsule "Prayed" |
| Friday | Hero "Jumu'ah" at 84 dp so it fits 342 dp | Capsule |
| Travelling | Hero, "Open until 15:21", then "2 rak'ahs" (body, ink) | Capsule |
| Menu | "See the whole day", "My state", "Settings". **Excused never appears on the face of Now.** | Rows |

### 3.2 Onboarding (6 screens; dark, Arabic, light)

**Frame:**
- **Field:** dimmed on screens 1–5, full on 6.
- **Top row:** back disc at the start (from screen 2), progress at the end: six 22 × 4 bars, radius 2, current and past in ink.
- **Glass:** 1 per screen.

| # | Body | Preselected | Capsule |
|---|---|---|---|
| 1 | Title "Choose your language". Choice rows: العربية, English. | The phone's language | Continue |
| 2 | Title "Where are you?". Search field with the city typed; one result row (chosen); "Use my location" pill; note "Used only on this phone, to work out prayer times." (14) | The first result | Continue |
| 3 | Title "Today's prayer times". Six rows, each name at the start and time at the end; Sunrise in inkSoft. Last, a "Method · Umm al-Qura" row with a chevron. | The method for the city | They look right |
| 4 | Title "Which prayers do you already pray regularly?". Five pills, several can be chosen. Label "Adhan", then choice rows "Alert me at each prayer" and "Off". | The adhan alert (owner's decision) | Continue |
| 5 | Title "One small habit" and "Up to three." Rows with square markers: sentences anchored to the kept prayers ("After Dhuhr, I will read 1 page"). | The first suggestion, smallest size | Continue; pill "Skip for now" |
| 6 | Title "Before you start" and three lead lines (22/28), 28 apart | n/a | Begin |

### 3.3 Add something (5 screens)

**Frame:**
- **Top row:** back disc.
- **Field:** dimmed.
- **Glass:** 1 per screen.

| Screen | Body | Capsule |
|---|---|---|
| Start | Title "Add something". Name field (focused). Suggestion pills: Medicine, Vitamin, Water, Quran, Gym, Walk, Appointment, Errand. A pill fills in the kind, timing and repeat. | "Next", disabled until there is a name |
| A custom name | The name as the label, then the title "What is it?". Five choice rows. Under them: "Medicine is must-not-miss. Its name stays off the lock screen." | Next |
| When? | Title "Does this have a time?". Pills: No set time / At a clock time / After a prayer. Time wheel (220). "+ Add another dose time" pill, shown directly for medicine. The More row. | Next |
| More options, open | A summary row "At a clock time · 13:00". More, open: Can be taken until · Starts · Ends · Can come up during work (toggle) · Notes. | Next |
| How often? | Title "How often?". Rows: Once / Every day (chosen) / Chosen days / Times a week. The More row. | Save |

Tap targets: daily medicine at 08:00 in 6 taps (name or suggestion, What is it, When, wheel, How often, Save).

### 3.4 Habits (3 screens)

| Screen | Body | Glass |
|---|---|---|
| Library | Title "Habits to start". Group labels "Worship" and "Life"; rows of a name and "Start with …" plus a chevron; last row "Your own habit" with a plus. **Body:** `fromSTEB(24, 124, 24, 40)`, gap 8. | 0 |
| Starting one | Title (the habit), then the sentence as lead ("After Dhuhr, I will read 1 page."). Label "When" with the kept-prayer pills; label "Start with" with size pills (smallest chosen). | 1 (Save) |
| The habit | **Text:** label "After Dhuhr", title, then lead "21 of the last 28 days". **28-day grid:** 7 columns, max width 252, gap 8; done dots in the horizon colour at 88%, other days a 1.5 dp ring at 60% inkSoft, today with a 2 dp ink ring. **Then:** plan line (14), the step-up offer ("Ready for 2 pages?" with pills "Yes, from today" and "Not now"), and rows "Just mark done" (toggle) and "Pause". Game elements are allowed here: habits only (red line 4). | 0 |

### 3.5 Widgets

**Android** (`home_widget`, Glance, or RemoteViews):
- **Surface:** a still of the field rendered by the shader (`Picture.toImage`) whenever the period changes; text and buttons are native.
- **Corner:** radius 28 (`system_app_widget_background_radius` where available).
- **Padding:** `EdgeInsetsDirectional.fromSTEB(18, 16, 18, 16)`.

| Widget | Size (dp) | Content |
|---|---|---|
| Next | 4 × 2 (330 × 172) | **Row 1:** the prayer (28/34 w300) and "Open until 15:21". **Row 2:** "After Dhuhr" / "Read 1 page" and a 48 dp "Done" fill. |
| Next, medicine | 4 × 2 | Row 1: the next prayer. Row 2: "20:00" / "Medicine". **No name and no button.** |
| Today | 4 × 3 (330 × 236) | "Today's list" and "3 left"; tick rows with 48 targets; Water with a "+250 ml" pill |
| Prayer | 2 × 2 (172) | "Asr", "in 2:16", the Hijri date |
| Prayer, while Excused | 2 × 2 | **The Hijri date only** |

**iOS** (WidgetKit, SwiftUI):
- **Small, 170 × 170:** the prayer, then "Then" and the next item.
- **Medium, 364 × 170:** the prayer row and the "4 left today" count, then the next item with Done (an App Intent button).
- **Lock-screen rectangular widget:** the next prayer only (the name, the time, "in 2:16"); never medicine. While Excused, the Hijri date only.
- **iOS 26 Liquid Glass widget rendering:** keep text at full vibrancy.

### 3.6 My state (3 screens)

**Glass:** 0 / 1 / 1.
- **My state:** title, then choice rows Excused / Sick / Travelling, nothing preselected.
  - "No reason needed." (14).
  - The More row "What this covers".
  - Reached in two taps: More → My state.
- **Travelling:**
  - "On the road, or staying in a city?" with pills;
  - "More than four days?" with Yes / No pills;
  - the hadith (Bukhari 2996) as a quote, 15/24 inkSoft, with no bar;
  - capsule "Start".
- **A state is on:** the chosen row shows "Since Tuesday"; the same quote; More; capsule "End this state" (the same two taps).
- **Excused wording:** the quote is worded as a hope (owner and scholar review). Excused never shows on Now, widgets or the lock screen.

### 3.7 Notifications and permission (3 screens)

- **Permission, at the first alert:**
  - title "Hear the adhan at each prayer?", start-aligned and low in the body (`fromSTEB(24, 124, 24, 196)`, justify end);
  - "Mizan needs your permission to alert you.";
  - the iOS note "plays as an alert sound of up to 30 seconds";
  - pill "Not now"; capsule "Allow alerts".
  - **Glass:** 1.
- **Lock screen:**
  - digest "After Dhuhr · Read 1 page, and 2 more";
  - medicine "Medicine · 13:00 dose", one dose at a time, no name.
  - The bubbles are the system's.
- **Android reliability:**
  - title, one sentence, three numbered rows (a real sequence);
  - pill "Later"; capsule "Open battery settings".
  - **Glass:** 1.

### 3.8 Day view (2 screens)

**Timeline:** the grid has columns time 52 | spine 22 | content.
- **Spine:** a 1 dp line at 62 dp from the start.
- **Prayers:** 12 dp nodes; logged prayers fill with the horizon colour.
- **Items:** 6 dp dots.
- **Now:** a 10 dp node with a 4 dp halo, and a 2 dp horizon line across the content column.
- **Work:** a sunk 15 dp chip, "Work until 16:00", with "Work paused" (14) at Dhuhr.
- **A missed prayer:** an "I prayed it" pill, 40 tall in a 48 hit area. Neutral.

**Long-press an item:**
- a sheet with the item name, a time wheel, "Just today" / "From now on" pills, and a "Move" fill;
- afterwards, an "Undo" pill appears for 6 s in the top row.

**Glass:** 0; the sheet makes 1.

### 3.9 Evening review (1 screen, Isha light)

**Header:**
- **Title:** "Evening review", with "Muhasabah" (15) under it; Arabic "محاسبة".
- **Top row:** the back disc at the start and a "Skip" pill at the end.

**Four parts**, each under a group label, 10 apart:
- "Blessings to thank for": a 64 tall field;
- "To return to": a row with a "Tomorrow" pill (never "missed");
- "Your prayers in their time. Only you see this.": five 14 dp dots with names; Excused days never show;
- "One small step for tomorrow": a field.

**Capsule:** "Done". It fits one screen.

**Glass:** 1.

### 3.10 Tasks (2 screens)

**Tasks:**
- **Top row:** back disc and add disc.
- **Title.**
- **"For today":** up to three, with tick rows.
- **"Still open":** "Since Monday" in inkSoft; a "Move" pill opens the helper. No red, never "overdue".
- **"Coming up":** the date in inkSoft.

**Reschedule helper:**
- a sheet with the task name and "When will you do it?";
- pills: Today / Tomorrow / This weekend / Pick a day;
- fill "Move".

**Glass:** 0, or 1 with the sheet.

### 3.11 Settings and Advanced (frame 390 × 1000, shown at full length)

**Settings, one first page:**
- **Value rows:** Prayer · Notifications · Location · Language · Numbers · Theme ("Same as phone") · Hijri adjustment.
- **Toggles:** Calm mode (with "Less motion and fewer alerts") · Haptics.
- **Rows:** Your data · Advanced.

**Advanced:** one page, with fixed group labels:
- Prayer times (high-latitude rule, per-prayer adjustments);
- Travel (stay rule);
- Habits (anchors only);
- My state (Quran while Excused);
- Calendar (week start).

**There is no expert mode.**

**Glass:** 0.

### 3.12 Stats and data (390 × 1000)

**Stats:**
- **Habits:** rows of name and "21 of 28 days", with a 6 dp bar in the horizon colour.
- **Water and supplements:** plain figures.
- **Medicine log:** neutral rows ("Today 13:02", "Yesterday 13:04", "Thursday · Skipped"). No colour and no judgement.
- **Rows:** season recap, "Is Mizan helping?" answers, Your data.

**Your data:**
- "Everything stays on this phone.";
- Export to a file · Restore from a file · Delete everything ("Asks once more before it deletes"). Neutral colour, never red.

**Glass:** 0.

### 3.13 Work or study hours (1 screen)

**Body:**
- name field;
- day pills (several can be chosen; padding 13 so seven fit in two rows);
- "By clock time" / "By prayer" pills;
- From and Until rows with values;
- More (several blocks, travel buffers, break lengths, exceptions).

**Capsule:** "Save".

**Glass:** 1.

## 4. Glass per screen

| Screen | At rest | With an overlay |
|---|---|---|
| Now, every card | 1 | 2 (menu or Today's list) |
| Onboarding 1–6 | 1 | n/a |
| Add something 1–5 | 1 | n/a |
| Habits: library / starting one / the habit | 0 / 1 / 0 | n/a |
| My state / travelling / state on | 0 / 1 / 1 | n/a |
| Permission / reliability | 1 / 1 | n/a |
| Day view | 0 | 1 (move sheet) |
| Evening review | 1 | n/a |
| Tasks | 0 | 1 (reschedule sheet) |
| Settings, Advanced, Stats, Your data | 0 | n/a |
| Work hours | 1 | n/a |

## 5. What was cut while reviewing

- **Habit grid:** shrank from full width to 252 dp, and lost its glow. It was the loudest thing on any screen.
- **The quote:** lost its accent bar.
- **The Today's list line:** shows only once the queue ends, not under every card.
- **Captions:** at most one line per phone on the canvas. The values live here.

## 6. Open for the owner

1. **Today's list while a card is up.** It is reachable only once the queue ends (prayer first). Should it also sit as a quiet line under every card?
2. **"معذورة" for Excused.** In Arabic it is feminine, which matches who uses it. Confirm it with the scholar review.
