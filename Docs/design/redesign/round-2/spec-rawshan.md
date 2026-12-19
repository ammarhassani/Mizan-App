# Rawshan (روشن): spec

**The idea.** The phone is a wall. The sun falls on it through a carved Hijazi lattice, and the current prayer is one star-shaped opening in that light. Tap **Prayed**, and the opening irises wide and the light floods in under "الحمد لله". Then the lattice panel slides one cell and the habit arrives in its own opening. When the queue ends, the light turns to Asr's longer, warmer angle.

- **Canvas:** artboards *Rawshan: English, light*, *Rawshan: Arabic*, *Rawshan: dark* and *Rawshan: Android Next widget* (https://claude.ai/artifact/VoXhTvCHCbhY7jRCEy8aCB).
- **Prototype source:** `canvas/project/RawshanPhone.dc.html`. Its numbers are the ones below.
- **References:** see `references.md`, §5 and §9.

## Palette

Light is physical: it never mirrors in Arabic.

### Light

| Token | Hex | Role |
|---|---|---|
| wall | `#A8C2CF` | Wall in shade, the sky-blue fill light |
| light | `#FFFAF0` | Sunlight through the lattice; the prayer opening |
| lightAsr | `#FFE4BA` | Asr's warmer light on the end card |
| ink | `#0B2230` | Words on the opening (15.7:1 on `light`) |
| inkSoft | `#33505E` | Secondary words: 8.2:1 on `light`, 4.6:1 on `wall` |
| wood | `#154E57`, top `#1F6873` | Buttons: painted rawshan wood, a vertical gradient |
| onWood | `#FFF7E8` | Button label (8.7:1) |
| glint | `#E2961E` | Today's dot in the habit ring, only |
| missed | `#0E2633` at 35% | Outline of a missed day. Never red. |
| grain | noise, multiply, 16% | Plaster texture |

### Dark (a lantern-lit room)

| Token | Hex | Role |
|---|---|---|
| wall | `#0B1220` | The room at night |
| light | `#FFC46B` | Amber light; the opening |
| lightAsr | `#FFAA4C` | Asr's light |
| ink on opening | `#2A1A05` | 10.7:1 on amber |
| inkSoft on opening | `#5A4220` | 6.0:1 on amber |
| ink on wall | `#FFF1DA` | Icons and hints on the wall |
| inkSoft on wall | `#E3D3B8` | 12.7:1 on the wall |
| button | `#F5B759`, top `#FFD089` | A lantern-lit slab |
| onButton | `#1C1203` | 10.4:1 |
| missed | `#2A1A05` at 40% | |
| grain | noise, screen, 7% | |

**Per prayer period**, the light's colour, angle and length change; the palette does not. Fajr and Isha use the dark-mode lantern light at lower intensity. Dhuhr is white and short. Asr is warm and long. Maghrib is deep amber and nearly horizontal.

## Fonts

Both are SIL OFL 1.1 with full Arabic, and both are already bundled in the app.

- **Reem Kufi** ([repo and OFL](https://github.com/googlefonts/reem-kufi)), variable wght 400–700. Used for prayer names, times on the end card, and "الحمد لله".
- **Readex Pro** ([repo and OFL](https://github.com/googlefonts/readexpro)), variable wght 160–700. Used for everything else.

## Type scale (at 100% text size)

| Use | Face | Size / line | Weight |
|---|---|---|---|
| Prayer name | Reem Kufi | 88 / 92 | 500; 600 while Prayed is pressed |
| End-card time | Reem Kufi | 96 / 106 | 500, tabular figures |
| "الحمد لله" | Reem Kufi | 54 / 65 | 600 |
| Habit title | Readex Pro | 34 / 42 | 500 |
| Button | Readex Pro | 20 / 20 | 500 |
| Secondary ("Open until 15:21", "Done until Asr") | Readex Pro | 18 / 24 | 400 |
| Small ("After Dhuhr", the fact, transliteration) | Readex Pro | 16 / 22 | 400 |
| Widget name / time / small / button | Reem Kufi 34; Reem Kufi 36; Readex Pro 13/18; Readex Pro 16 | | |

**Text scaling.**
- Up to 200%, the opening grows with the name, to about 70% of the screen width.
- Past that, the name shrinks to fit the opening, and the secondary line wraps under it.
- The button grows in height, never in width past the screen margin.

## Spacing and shape

**Grid and margins**
- Spacing steps: 4, 8, 12, 16, 24, 32, 48, 64.
- Screen side margin: 16. The button's bottom margin: 58 (plus the safe area).

**Prayer opening (eight-point star)**
- At 390 × 844, its centre is at (195, 292).
- At rest: outer radius 150, inner/outer ratio 0.80.
- Fully open: radius 184, ratio 0.60, turned 22.5°.
- The star is sheared by the same light angle as the lattice, scaled to 50%.

**Habit opening (twelve-point rosette)**
- Radius 172, ratio 0.84.
- The 28-day ring sits inside it: radius 128, dots 3.3, today's dot 4.4 growing to 6.6 as it glints.

**Asr opening**
- An eight-point bud: radius 150, ratio 0.80, centre (195, 318).

**Lattice: a star-and-cross grille**
- Cell size 46. Star outer radius half the cell, inner radius 0.7654 × outer.
- Wood strips are 15% of a cell wide.
- Vertical panel rails every five cells, 30% of a cell wide, plus one horizontal rail.

**Light projection**
- Shear `x' = u + k·v`, `y' = sy·v`.
- Dhuhr: k −0.20, sy 0.92, blur 1.1.
- Asr: k −0.60, sy 1.14, blur 2.2.
- The light falls inside a soft-edged window footprint (16 px blur). The bottom third stays in shade, so the button sits on calm ground.

**Buttons**
- A chamfered slab, 236 × 68, with 16 px cut corners, echoing the lattice octagons.
- No radius and no shadow. A 1 px top highlight and a 3 px bottom inner edge give depth.
- Icon buttons are 48 × 48. All targets are at least 48 dp.

## Motion

Springs are given as duration and bounce, for `SpringDescription.withDurationAndBounce`. Curves are cubic Béziers.

### Ambient

| What moves | Values | Build in Flutter |
|---|---|---|
| Light breath | Intensity × (0.95 − 0.05·sin 0.39t·sin 0.13t). A slow cloud passing, about 16 s. | A uniform on the lattice shader |
| Palm frond shadow | Rotation about a pivot above the top-end corner: 0.08·sin 0.7t + 0.035·sin(1.9t + 1) + 0.014·sin 4.3t rad. Blur 2.4, 85% shadow, only inside the light. | Frond path rendered once to a `Picture`, rotated in a `CustomPainter` and subtracted with `BlendMode.dstOut` |
| Dust motes | 34 points, rising 4–10 px/s with a sideways sine drift. Visible only inside the light (sampled from the window mask). Twinkle by sine. | `CustomPainter.drawPoints`, positions in a `Float32List` |
| Tilt parallax | Motes ±7 px × depth, lattice ±3 px, from the gyroscope, low-pass at 4 Hz | `sensors_plus` (an addition) |
| Sun drift | The shear (k, sy) follows the real sun's altitude and azimuth, updated once a minute. Too slow to see, but true. | Engine gives sun position; uniforms |

### Lifecycle

- Ambient eases to stillness over about 1.5 s after 25 s without touch. Any touch or tilt wakes it.
- It stops completely when the screen is off-screen, covered by another route, or the app is in the background.
- It runs at 30 fps while ambient-only, and at 60 fps during transitions and drags.

### Interactions

| Trigger | What happens | Duration and curve | Build | Haptic | Reduced motion |
|---|---|---|---|---|---|
| Press Prayed | The slab sinks 3 px, scales to 0.975, brightens 12%. The prayer name gains weight, 500 → 600. | 140 ms, `cubic(.3,.7,.4,1)`; weight 600 ms | `AnimatedScale` and transform; the variable font's `FontVariation('wght')` tween | `selectionClick` | No transform; the slab brightens only |
| Release Prayed: **the Alhamdulillah moment**, 900 ms in total | The opening irises: radius 150 → 184, ratio 0.80 → 0.60, turns 22.5°. Light blooms over the wall, and the motes lift ×7. The prayer name leaves, and "الحمد لله" rises into the light, then leaves at 900 ms. | Iris spring 450 ms, bounce 0.2. Bloom up 220 ms ease-out, down 560 ms ease-in-out from 260 ms. Words 300 ms, `cubic(.2,.8,.2,1)` | Opening path in a `CustomPainter`, driven by a `SpringSimulation`; bloom is a radial gradient | `lightImpact` on release | Opening shows fully open; words crossfade 220 ms; nothing moves |
| Habit arrives, at 900 ms | The lattice panel slides one cell (46 px) along its rail. The prayer star fades as the rosette lights. "After Dhuhr", the title and Done rise 12 px. | Slide 680 ms, cubic in-out. Rosette 520 ms ease-out, delayed 120 ms. Text staggered 60 ms and 120 ms | Shader uniform `slide`; `flutter_animate` for the stagger | None | Crossfade 220 ms |
| Drag the habit sideways | The card follows the finger 1:1 with a slight tilt (x/40°), and the rosette follows at 85%. "Skip today" fades in on the side that opens up. | Live | `GestureDetector` with a horizontal drag | `selectionClick` at the threshold | Card does not tilt |
| Release under 110 px | The card springs back | 420 ms, bounce 0.15 | `SpringSimulation` | None | Snaps back |
| Release over 110 px: **Skip today** | The card leaves along the throw; the end card follows | 260 ms ease-in | | `lightImpact` | Crossfade |
| Press Done | As for Prayed | 140 ms | | `selectionClick` | |
| Release Done (**life habit only**) | 28 dots draw around the rosette, one per day, oldest first, clockwise (anticlockwise in Arabic). Missed days are outlines, never red. Today's dot glints gold. One fact appears: "21 of the last 28 days". | Dots 760 ms ease-out. Glint 260 ms at 720 ms, then settles over 600 ms. Fact 300 ms. Hold 2.3 s before the end card. | `CustomPainter` | `successNotification` | Ring and fact appear together; same hold |
| End card | The habit fades. The light's angle, length and warmth turn to Asr, and Asr's opening fades in as a bud. "Done until Asr" and "15:21" appear last, on the lit opening. | Habit 420 ms. Light 1,500 ms, cubic in-out. Bud 700 ms, delayed 600 ms. Words delayed 420 ms. | Shader uniforms (k, sy, colour) tweened | None | Crossfade 220 ms |
| Hold (not in the prototype) | Hold the wall for 450 ms: the five openings of the day appear across the light, with their times. Release to return. | 280 ms | | `selectionClick` | Crossfade |

If "Read 1 page" is **Quran** (a worship habit), Done uses the quiet treatment, not the dots:
- the rosette brightens once;
- "الحمد لله" appears;
- the moment stays under 1 s.

### Build notes

- **Lattice and light:** one fragment shader.
  - It computes the star-and-cross grille as a signed distance field in lattice space, then applies the shear, the window mask, the soft edge (blur as distance falloff), the frond mask and the breath.
  - Uniforms: `k`, `sy`, `blur`, `slide`, `sun` (0–1 from Dhuhr to Asr), `bloom`, `colorA`, `colorB` and `time`.
  - It costs one full-screen pass at 30 fps.
- **Fallback:** where Impeller is unavailable (older Android), pre-render the two lattice states into `ui.Image`s once, and composite them with `drawImage`, as the prototype does.
- **Openings, dots and motes:** `CustomPainter`.
- **Words:** real `Text` widgets on top, never painted, so they scale and are read by screen readers.

## Android "Next" widget

- **Size:** 4 × 2 (about 376 × 168 dp), with the system widget radius.
- **Background:** the app renders it with the same painter into a bitmap at each state change (Prayed, Done, a prayer window opening). Android widgets get no ambient motion.
- **Layout:** the opening on the start side holds the prayer name; time and words sit in the shade; one 48 dp button sits at the end.
- **States:**
  1. Dhuhr, "Open until 15:21", Prayed.
  2. "After Dhuhr / Read 1 page", Done, with "Asr 15:21" in the opening.
  3. "Done until Asr / 15:21".
- State changes are a plain swap. Glance and RemoteViews can't animate between states, and nothing pretends otherwise.
- **Never on the widget:**
  - a Done for medicine, or a medicine name;
  - Excused. While Excused, the Prayer widget shows only the Hijri date.

## Red lines check

- **Prayer leads:**
  - The prayer opening is the largest light on the screen while its window is open.
  - The light never ranks anything above it.
- **No game elements on worship:** Prayed gives light and "الحمد لله" for under 1 s, with no count, dot or glint.
- **Prayer windows:**
  - No "late", no red.
  - Missed habit days are outlines in the ink colour.
  - "Pray it now" uses the same opening, with no colour change.
- **The queue ends:** the end card is the last state, and the screen settles to stillness.
- **Medicine:** no dots, no glint. Its name is hidden off-screen.
- **Excused:** never shown on Now or on widgets.
