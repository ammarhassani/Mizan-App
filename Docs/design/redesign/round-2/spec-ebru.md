# Ebru (إبرو): spec

**The idea.** The phone is a marbling bath. The newest drop is always a calm circle that holds the words, and every act of the day is a drop of pigment that pushes the earlier rings outward.

- **Prayed:** tap it, and the pigment button falls into the bath. A saffron drop opens under "الحمد لله".
- **The habit:** it arrives as the next drop in the same pool.
- **Done:** a stylus pulls the day's rings into a flower.
- **The end:** Asr's colour lands, and the bath settles.
- **Touch:** the water stirs under a finger.

- **Canvas:** artboards *Ebru: English, light*, *Ebru: Arabic*, *Ebru: dark* and *Ebru: Android Next widget* (https://claude.ai/artifact/VoXhTvCHCbhY7jRCEy8aCB).
- **Prototype source:** `canvas/project/EbruPhone.dc.html`. Its numbers are the ones below.
- **References:** `references.md`, §6 and §9.

## Palette

**One colour per prayer.** The bath never uses a prayer's colour, so the current one always stands out. The prayer colours are pigments, not states: nothing in the palette reads as alarm, and there is no red.

### Light

| Token | Hex | Role |
|---|---|---|
| bath ground | `#D5DEE3` | Water |
| bath pigments | `#24398A` lapis, `#2A9595` teal, `#F4F1E8` ivory, `#7E9FC2` slate, `#1B2A5A` midnight, `#B9C8D8` mist, `#2F5FA8` blue | The marbled ground |
| calm | `#F7F5EF` | The newest drop, which holds the words |
| ink | `#1A1C3A` | 15.2:1 on calm |
| inkSoft | `#4A4D6A` | 7.5:1 on calm |
| Fajr | `#B0577E` (rose) | Prayer pigment (proposed) |
| Dhuhr | `#E9A23B` (saffron) | Prayer pigment; also the Prayed button (ink on saffron: 7.6:1) |
| Asr | `#9C4F8A` (plum) | Prayer pigment |
| Maghrib | `#D9773B` (ember) | Prayer pigment (proposed) |
| Isha | `#3C3F9E` (indigo) | Prayer pigment (proposed) |
| habit | `#2F8F6B` (malachite); button `#23735A` with `#F8F5EE` (5.3:1) | Life habits |
| icon plate | `#F7F5EF` at 78% | Behind the top icons, for contrast on the bath |
| pigment edge | `#141428` at 18%, 1 px | The fine gall line between pigments |
| grain | noise, multiply, 14% | Paper texture |

### Dark

| Token | Hex | Role |
|---|---|---|
| bath ground | `#0B0E2A` | Night water |
| bath pigments | `#24348C`, `#1D6A73`, `#3A2A6A`, `#151B4A`, `#E6DECC`, `#2B4FA8` | |
| calm | `#161A44` | Ink-pigment drop |
| ink | `#F6EEDC` | 14.4:1 on calm |
| inkSoft | `#C9C2D8` | 9.6:1 on calm |
| Dhuhr | `#F0B44C` (gold), with ink `#141838` | 9.3:1 |
| Asr | `#C27BB4` | |
| habit | `#38B58A`, with ink `#0B0E2A` | 7.3:1 |
| icon plate | `#161A44` at 72% | |
| pigment edge | `#000000` at 30% | |
| grain | noise, screen, 6% | |

## Fonts

Both are SIL OFL 1.1 with full Arabic.

- **Aref Ruqaa** ([repo and OFL](https://github.com/aliftype/aref-ruqaa)), 700. Used for prayer names, end-card times and "الحمد لله". Ruqaa is the everyday Ottoman hand, kin to ebru, and its Latin is a calm serif.
- **Alexandria** by Mohamed Gaber and Julieta Ulanovsky ([repo and OFL](https://github.com/googlefonts/Alexandria)), variable wght 100–900. Used for everything else.

## Type scale (at 100% text size)

| Use | Face | Size / line | Weight |
|---|---|---|---|
| Prayer name | Aref Ruqaa | 72 / 86 | 700 |
| End-card time | Aref Ruqaa | 92 / 110 | 700 |
| "الحمد لله" | Aref Ruqaa | 58 / 75 | 700 |
| Habit title | Alexandria | 30 / 38 | 500 |
| Button | Alexandria | 20 / 20 | 500 |
| Secondary | Alexandria | 17 / 24 | 400 |
| Small (the "After Dhuhr" label, the fact, the transliteration) | Alexandria | 15 / 20 | 400 |
| Widget name / time / small / button | Aref Ruqaa 31; Aref Ruqaa 34; Alexandria 13/18; Alexandria 16 | | |

**Text scaling.**
- The calm drop grows with the words, up to 80% of the screen width, so the words always sit on calm pigment, never on the marbled bath.
- Past that, the drop becomes a stadium shape.

## Spacing and shape

There are no corners anywhere. Every shape is a drop or a blob.

**Layout**
- The calm drop's radius is 128, centred at (195, 300) on a 390 × 844 screen. Its edge breathes ±1.8 px.
- Spacing steps: 4, 8, 12, 16, 24, 32, 48, 64. The button's bottom margin is 56 (plus the safe area).

**Rings**
- A drop of radius r inside a drop of radius R leaves a ring √(r² + R²) − R wide.
- Prayed is a 104 px drop. The habit arrives as a 64 px drop, then a 128 px calm drop. Asr arrives the same way.

**Buttons**
- A pigment blob, 240 × 72, with border radius `46% 54% 52% 48% / 58% 44% 56% 42%`.
- The blob drifts through three shapes over 7 s.
- An inner shade at the bottom and a highlight at the top give it body. No outer shadow.

**Other controls**
- Icon buttons are 48 × 48, on a translucent calm plate.
- All targets are at least 48 dp.

**The bath**
- 46 drops of radius 26–96 at seeded positions.
- Combed by four vertical tine lines (shift 70, viscosity c = 14) and one horizontal (shift 46).
- The marbling is seeded per day, so each day's bath is different but stable.

## Motion

All marbling maps are Jaffer's closed forms:
- **drop:** `P' = C + (P − C)·√(1 + r²/|P − C|²)`;
- **tine:** `P' = P + z·u^d·M`.

Both preserve area. A growing drop is applied in steps of √(r_t² − r_{t−1}²), which compose exactly to the final drop.

### Ambient

| What moves | Values | Build in Flutter |
|---|---|---|
| Edge vortices | Three slow swirls at the screen's edges: centres (70, 760) σ 120; (340, 70) σ 100; (380, 560) σ 90. Angular speed 0.10–0.32 rad/s, weighted by exp(−d²/σ²), so the centre stays still. Rotations are area-preserving. | A fragment shader displaces the cached bath image by the same swirl field, with no per-frame polygon work |
| Calm drop edge | r + 1.1·sin(3θ + 1.3t) + 0.7·sin(5θ − 0.9t) | `CustomPainter` |
| Button blobs | Border radii cycle over 7 s, ease-in-out | Rive (a data-bound `pressed` property) or a painter with tweened radii |
| **Touch the water** | Dragging a finger on the bath stirs it: Gaussian displacement σ 26 px, equal to 0.9 × the finger's movement | `GestureDetector`, then the pure-Dart marbling engine, then re-cache the image |

### Lifecycle

- After 25 s without touch, the bath eases to stillness over about 1.5 s. A touch wakes it.
- It stops off-screen and in the background.
- It runs at 30 fps while ambient-only, and at 60 fps during drops, strokes and drags.

### Interactions

| Trigger | What happens | Duration and curve | Build | Haptic | Reduced motion |
|---|---|---|---|---|---|
| Press Prayed | The pigment blob squashes to scale (1.07, 0.88) | 120 ms, `cubic(.3,.7,.4,1)` | `AnimatedScale` with separate x and y scale, or Rive | `selectionClick` | No squash; the blob darkens 6% |
| Release Prayed: **the Alhamdulillah moment**, 900 ms in total | The blob springs, then falls into the bath (−420 px, scale 0.22). At 220 ms a saffron drop grows at the centre, pushing every earlier ring outward. "الحمد لله" sits on it and leaves at 900 ms. | Fall 300 ms, `cubic(.5,0,.75,.2)`. Drop 620 ms ease-out cubic. Words 280 ms. | Engine computes the drop; painter draws it; Hero-like flight of the blob | `lightImpact` as the drop lands | The drop appears whole (one exact step); words crossfade 220 ms |
| Habit arrives, at 900 ms | A malachite drop (64 px) lands, then a calm drop (128 px) on top of it, leaving a green ring. The words scale from 0.94 and fade in. | 380 ms, then 520 ms after a 400 ms delay, both ease-out. Words 280 ms. | Engine + painter | None | Appears whole; crossfade |
| Drag the habit sideways | The calm drop and its words follow the finger, tilting x/50°. "Skip today" appears on the side that opens up. | Live | Horizontal drag | `selectionClick` at the threshold | No tilt |
| Release over 110 px: **Skip today** | The drop slides out of the bath, and the end card follows | 300 ms, cubic in-out | | `lightImpact` | Crossfade |
| Release under 110 px | Springs back | 420 ms, bounce 0.15 | `SpringSimulation` | None | Snaps back |
| Release Done (**life habit only**) | The Done blob falls in. Eight stylus strokes pull the day's rings outward from the calm drop into an eight-petal flower; the words stay on the calm drop. One fact appears: "21 of the last 28 days". | Each stroke 260 ms, cubic in-out, 80 ms apart (about 820 ms). Stir σ 16 px. Hold 2.5 s before the end card. | Engine's stroke map; painter | `successNotification` | The flower appears whole; same hold |
| End card | Asr's plum drop lands (64 px), then the calm drop. "Done until Asr" and "15:21" appear on it. The bath settles. | 380 ms after a 60 ms delay, then 560 ms after a 460 ms delay. Words delayed 380 ms. | | None | Appears whole; crossfade |
| Hold (not in the prototype) | Hold the bath for 450 ms: five small drops in the five prayer colours appear around the edge with their times. Release to return. | 280 ms | | `selectionClick` | Crossfade |

If "Read 1 page" is **Quran** (a worship habit), Done gets the quiet treatment: one drop and "الحمد لله", under 1 s, with no flower and no fact.

### Build notes

**Engine**
- The marbling engine is pure Dart. Each drop is a vertex ring in a `Float32List`, plus the drop, tine, stir and swirl maps and edge refinement (split segments longer than 9 px, cap 1,200 vertices per drop).
- The day is stored as a short event list (drop: centre, radius, colour; stroke: path) and redrawn exactly on launch. No pixels are stored.
- It can live in `lib/design/` (UI code). It needs nothing from Flutter except `Path` at draw time.

**Rendering**
- A `CustomPainter` draws the drops, oldest first.
- The result is cached as a `ui.Picture` or `ui.Image` between events.
- During a drop or stroke (0.3–0.8 s), polygons are recomputed per frame. At rest, only the shader swirl runs over the cached image, which is cheap on a mid-range Android phone.

**Fallback**
- Without Impeller, the ambient swirl is off and the bath is still. Touch-stirring still works, through the engine.

**Words**
- Words are real `Text` widgets over the calm drop, never painted.

## Android "Next" widget

- **Size:** 4 × 2 (about 376 × 168 dp).
- **Background:** a still marbled bath, rendered once per state change into a bitmap by the same engine.
- **Calm area:** a calm stadium drop holds the words. Its rim is in the colour of what comes next:
  - saffron for Dhuhr;
  - malachite for the habit;
  - plum for Asr.
- **Button:** a 48 dp pigment blob at the end.
- **States:**
  1. Dhuhr, "Open until 15:21", Prayed.
  2. "After Dhuhr / Read 1 page", Done.
  3. "Done until Asr / 15:21".
- State changes swap the bitmap. There is no animation on Android widgets.
- **Never on the widget:**
  - a Done for medicine, or a medicine name;
  - Excused. While Excused, the Prayer widget shows only the Hijri date.

## Red lines check

- **Prayer leads:** the prayer's drop is the only calm circle on screen while its window is open.
- **No game elements on worship:**
  - Prayed adds one drop and "الحمد لله" for under 1 s, with no flower and no count.
  - The prayer drop's ring is a mark of time, not a reward. It looks the same whether the prayer was early or late in its window.
- **Prayer windows:**
  - No "late", no red.
  - "Pray it now" uses the same drop with no colour change.
- **The queue ends:**
  - The end card is the last state.
  - The rings stop growing at the day's last item, and a new day starts a fresh bath ("New day. Bismillah.").
- **Medicine:** never gets a flower or a fact. Its drop is a plain tick colour (ink).
- **Excused:**
  - Never on Now or widgets.
  - Excused days add no drops, so they are invisible in the day's pattern.

## Risk to watch

The marbled bath is busy. Two settings keep it in check:

- **Calm mode** (already in Settings) desaturates the bath to two tones and turns off the vortices.
- **Default contrast:** words always sit on calm pigment, never on the bath.
