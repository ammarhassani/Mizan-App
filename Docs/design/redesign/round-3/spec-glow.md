# Glow: spec (recommended)

**The idea.** The screen is dark, with large light type, and a band of coloured light rises from the bottom edge, where the sun is on the horizon. One glass capsule sits in that light and bends it. Nothing else on Now is glass.

- **What the light means:**
  - **Colour:** the current prayer period.
  - **Left to right:** where the sun is (east to west, never mirrored).
  - **Brightness:** it swells once when you pray.
  - **After the queue ends:** it settles.
- **What answers your finger:** a soft light under it, and the capsule's edge light, which leans toward it.

**Where to find it:**
- **Canvas:** https://claude.ai/artifact/B9N3PbjxbZgYnc2C5w839z. The artboards are *Glow: English, dark*, *Glow: Arabic*, *Glow: light* and *Glow: Android Next widget*.
- **Prototype source:** `build/phone.src.html` (variant `glow`). `build/gen.py` writes the canvas files and the local previews in `preview/`. The numbers below are the prototype's numbers.
- **References:** `references.md`. Each choice cites the reference that drove it, by its ID (A1, D3 and so on).

## Palette

**Built per period.** Each period has three light stops: **horizon** (the sun), **sky** and **sky 2**.
- **Ground:** a vertical gradient that never changes.
- **No red:** no stop is red, and nothing uses colour as a state.
- **Only Dhuhr and Asr are in the prototype.** The other three periods are proposed.

### Dark (lead theme)

| Token | Hex | Role, and measured contrast (worst pixel, all four states) |
|---|---|---|
| ground top / bottom | `#070815` / `#0C0E26` | Night indigo, not neutral black |
| ink | `#F5F6FF` | Prayer name 18.1:1, title 18.1:1, time 18.1:1 |
| inkSoft | `#A9AECB` | "Open until", "After Dhuhr", weekday: at least 8.1:1 |
| capsule tint | `#F4F5FF` at 84% (centre) → 25% (rim) | Pearl glass |
| on capsule | `#0A0B1E` | 14.1:1 |
| pill surface | `rgba(12,14,38,.80)` | "Skip today", "Later": ink on it, at least 13.6:1 |
| disc surface | `rgba(18,20,46,.70)` | Top "More" disc |
| raised shadow | `0 -1 3 rgba(255,255,255,.07)`, `0 6 16 rgba(0,0,0,.55)` | Neumorphic lift |
| sunk shadow | inset `0 3 8 rgba(0,0,0,.60)`, inset `0 -1 2 rgba(255,255,255,.06)` | Pressed |
| focus ring | `#F5F6FF`, 3 px, 3 px offset | |
| touch light | `#7F8CFF`, peak 0.36 | Under the finger |

| Period | Horizon | Sky | Sky 2 | Horizon x |
|---|---|---|---|---|
| Fajr (proposed) | `#FF9E7A` | `#6A5BFF` | `#2A3BC0` | 0.20 |
| Dhuhr | `#39E1C6` | `#5A63FF` | `#2A3BC0` | 0.50 |
| Asr | `#FFB257` | `#C35BF0` | `#6A2FB0` | 0.76 |
| Maghrib (proposed) | `#FF7E55` | `#9B45E6` | `#4A2FB0` | 0.90 |
| Isha (proposed) | `#4E7BFF` | `#3A2FB8` | `#1E2A8A` | 0.50, at 70% strength |

**Light placement:**
- **Horizon:** centre at y = 1.10 of the screen height; sigma 180 px; strength 0.95.
- **Sky:** at (0.02, 1.02); sigma 220; strength 0.55.
- **Sky 2:** at (0.98, 0.92); sigma 190; strength 0.40.
- **Dark compositing:** stops add to the ground, clamped at 1.

### Light (other theme)

| Token | Hex | Role, contrast |
|---|---|---|
| ground top / bottom | `#F5F6FB` / `#E8EAF5` | |
| ink | `#0C0E22` | Prayer name 16.5:1 |
| inkSoft | `#474B63` | At least 7.1:1 |
| capsule tint | `#1B1E4B` at 88% → 26% | Ink-indigo glass |
| on capsule | `#F5F6FF` | 9.7:1 |
| pill surface | `rgba(255,255,255,.80)` | Ink on it, 16.8:1 |
| disc surface | `rgba(255,255,255,.60)` | |
| raised shadow | `0 -2 6 rgba(255,255,255,.9)`, `0 5 12 rgba(30,38,90,.16)` | |
| sunk shadow | inset `0 3 7 rgba(30,38,90,.20)`, inset `0 -1 2 rgba(255,255,255,.9)` | |
| focus ring | `#1B1E4B` | |
| touch light | `#FFFFFF`, peak 0.55 | |

| Period | Horizon | Sky | Sky 2 |
|---|---|---|---|
| Fajr (proposed) | `#FFB59A` | `#9C93FF` | `#D7D2FF` |
| Dhuhr | `#3FD9BF` | `#7C83FF` | `#C4C8FF` |
| Asr | `#FFB257` | `#C98BF5` | `#FFD9B5` |
| Maghrib (proposed) | `#FF9A70` | `#B48AF5` | `#FFC9D6` |
| Isha (proposed) | `#8FA8FF` | `#9C93E8` | `#D5D9FF` |

**Light compositing:** each stop mixes toward its colour by its own strength (0.9, 0.6, 0.5), so the ground stays light.

## Fonts

**Readex Pro**, by Nadine Chahine and Thomas Jockin after Lexend ([repo](https://github.com/ThomasJockin/readexpro); [SIL OFL 1.1](https://github.com/ThomasJockin/readexpro/blob/master/OFL.txt); [variable file in google/fonts](https://github.com/google/fonts/tree/main/ofl/readexpro)).
- **One family** for Arabic and Latin (T1).
- **Bundle the variable file.** It has a weight axis of 160–700. The app bundles only static Regular, SemiBold and Bold today, and the display sizes need 250 and 300.
- **Reem Kufi leaves the app.**
- **Rules:** no letter-spacing on Arabic, ever. Arabic is set about 10% larger, with more line height (A6, T2).
- **Numerals:** Arabic shows Eastern digits (١٥:٢١) when the user picks them.

## Type scale

| Role | Latin (size / line / weight) | Arabic (size / line / weight) | Used for |
|---|---|---|---|
| hero | 96 / 100 / 250, tracking −2.5% | 104 / 136 / 300, tracking 0 | Prayer name; end-card time |
| moment | 60 / 88 / 300 | same (always Arabic) | الحمد لله |
| title | 40 / 48 / 300 | 42 / 64 / 300 | Habit ("Read 1 page") |
| lead | 22 / 28 / 400 | 23 / 36 / 400 | "Done until Asr" |
| body | 19 / 28 / 400 | 20 / 32 / 400 | "Open until 15:21" |
| action | 19 / 24 / 500 | 21 / 28 / 500 | Capsule label |
| label | 15 / 20 / 400 | 16 / 26 / 400 | Weekday, "After Dhuhr", pills |

**Text scales with the system setting, up to 200%.**
- Hero and title wrap; they never shrink to fit.
- At 200%, the hero drops to the title size and the capsule grows in height.

## Spacing and shape

- **Steps:** 4, 8, 10, 12, 16, 20, 24, 28, 32, 48, 64. Screen margin 24. Text block inset 16 within its 8 px frame.
- **Layout on a 390 × 844 screen:**
  - top row at 48 (48 tall);
  - text block from 132;
  - capsule 20 from the sides and 40 from the bottom, 68 tall;
  - pills sit 20 above the capsule.
- **Alignment:** everything is start-aligned, to the right in Arabic (A3).
- **Shapes (A3):**
  - capsule: radius = height / 2;
  - discs and pills: radius 24, 48 tall;
  - widget: corner radius 28 (Android's system widget radius where available).
- **Touch targets** are 48 dp or more everywhere, the widget's Done included.

## Glass

**Now has one glass element: the capsule.** The text sits on the field, with no card.

**How the field is drawn (G7):** it is one fragment shader that draws the ground plus three Gaussian lights, a touch light and the bloom.

**Analytic blur:** because the field is a sum of Gaussians, "blur" is exact and costs nothing.
- **Formula:** a light of sigma s seen through blur b has sigma √(s² + b²), and its strength scales by s² / (s² + b²).
- **Consequence:** glass on Now needs **no BackdropFilter**. It reads the field's uniforms, not the screen (F1, F4).

| Parameter | Capsule (Liquid Glass, A1, A2, G1) |
|---|---|
| shape | Capsule, 68 tall; signed distance field of a rounded rect |
| blur of what is seen through it | 4 px (analytic) |
| refraction | **Rim:** samples the field 30 px outward along the edge normal, with a squared falloff across a 9 px bezel. **Centre:** magnifies 7%. |
| saturation boost | ×1.4 |
| tint | Dark: pearl `#F4F5FF` at 84% in the centre, falling to 25% at the rim, so the horizon colour shows at the edges. Light: `#1B1E4B` at 88% → 26%. |
| edge light | **Rim:** a 1.3 px specular line, 0.30 + 1.0 × (n·L)^1.5 on the lit side and 0.45 × (n·−L)² on the far side. **Bezel:** a 9 px glow, 0.06 × (n·L)². Screen-blended. |
| light direction L | **At rest:** from the capsule toward the horizon light, so in Glow the bottom edge is lit. **Pointer:** blends 45% toward a hovering pointer and 70% toward a pressing finger. **Tilt:** on a phone, device tilt can replace the pointer (optional). |
| sheen | A broad 16% lift on the half facing L, and 10% shade on the far half |
| shadow | The capsule's shape offset 10 px down, soft over 8 to 30 px. Dark: 60% darkening. Light: 50% tinted shade. |
| press | **Lights from within:** a Gaussian at the finger, sigma 46 px, +30% toward white (light theme +10%, to keep the label above 4.5:1). **Edge light** ×1.6. |
| appear / leave | **Materialize:** one value k, 0 → 1, ramps refraction, tint, edge light and shadow together. No opacity fade (A1). |
| Increase Contrast / Reduce Transparency | **Tint:** 100% across the capsule. **Outline:** a solid 1.5 px outline in ink, as Linear does (G1). |

## Motion

**Rules:**
- Every motion answers a touch or marks a change in the day.
- Only one thing moves on its own, the light, and it stops when you stop.
- **Springs:** given as CSS cubic-bezier for the prototype and as a Flutter `SpringDescription` (mass 1) for the build. Every spring can be interrupted by a new touch (A5, G9).

| # | Animation | Trigger | Duration and curve | What it means | Flutter build |
|---|---|---|---|---|---|
| 1 | Ambient drift | Screen visible and an input in the last 10 s | Lights drift ±9–18 px on sines (ω 0.11–0.21 rad/s); the horizon breathes ±5% at ω 0.785 (an 8 s breath). Slows to 55% after the queue ends. | Alive while something is due | One `Ticker` feeds `uTime` to the `FragmentShader` in a `CustomPainter`, behind a `RepaintBoundary`. Stops 10 s after the last input; restarts on touch, period change or resume (`AppLifecycleListener`). Off under `MediaQuery.disableAnimationsOf`. |
| 2 | Touch light | Pointer down anywhere | In over 120 ms (cubic ease-out) to 0.36; follows the finger; out over 600 ms after lift | "I felt that" | A root `Listener` (translucent) drives an `AnimationController` and writes into the `uTouch` uniform |
| 3 | Edge light follows | Hover, press or tilt | Blend 200–300 ms ease-out | Light responds to the person | Lerp `uLight`. Tilt uses `sensors_plus` with a low-pass filter, clamped ±12°. Optional, and nothing leaves the device. |
| 4 | Capsule press | Pointer down on the capsule | **Down:** scale (1.025, 1.07), 140 ms, `cubic-bezier(.2,.8,.3,1)`; light from within 120 ms. **Up:** spring back 520 ms, `cubic-bezier(.3,1.7,.45,1)` ≈ stiffness 380, damping 16. Haptic: `selectionClick` on down. | Glass lifts and gels (A1) | `Transform.scale` driven by `SpringSimulation`; `uPress` and the press point as uniforms |
| 5 | Neumorphic press | Pointer down on a disc or pill | Raised → sunk shadow and scale 0.96–0.97, 120–140 ms ease | Soft things sink; glass lifts | `AnimatedScale`, plus a `CustomPainter` inner shadow (Flutter `BoxShadow` has no inset) |
| 6 | Prayed → الحمد لله | Tap "Prayed" | **0 ms:** prayer text out (opacity, blur 0→8 px, scale 1→0.97), 240 ms `cubic-bezier(.4,0,1,1)`; label → tick (200 ms out; tick draws 320 ms). **0–260 ms:** bloom up (cubic ease-out): horizon +12% in size and +10% in strength, plus one soft ring of horizon colour that leaves the capsule and grows to 1100 px over 1000 ms. **300 ms:** bloom fades over 640 ms (ease-in). **100 ms:** الحمد لله materializes, 480 ms (opacity, blur 8→0) and 560 ms (scale 0.97→1), `cubic-bezier(.2,.8,.2,1)`. **860 ms:** الحمد لله leaves (240 ms). It is on screen for about 0.9 s. Haptic: `lightImpact` on tap. | A quiet thank-you, light from the act itself. No confetti or count. | One `AnimationController` (1 s) with `Interval`s. The text layers use `FadeTransition` + `ScaleTransition` + `ImageFiltered` blur. On low-end Android, drop the blur: opacity and scale only. |
| 7 | Habit arrives | At 860 ms | 60 ms delay, then 480 ms opacity and blur, 560 ms scale, `cubic-bezier(.2,.8,.2,1)`. The capsule label "Done" arrives 120 ms later (360 ms; scale spring `cubic-bezier(.3,1.5,.5,1)`). | One motion, not two screens (G10) | The same switcher, keyed by step. The capsule never leaves. |
| 8 | Done | Tap "Done" | Label → tick draws over 320 ms; at 520 ms go to 9 | Plain tick | `CustomPainter` path with `PathMetric.extractPath` |
| 9 | End | After 8, or "Skip today" / "Later" | **Habit out:** 240 ms; on skip it also slides 32 px toward the reading end, mirrored in Arabic. **Capsule leaves:** materializes out, k 1→0, 480 ms ease-in-out. **"Done until Asr / 15:21":** in after 260 ms, 480 ms. **The field moves to Asr:** colours lerp and the horizon glides to x 0.76 over 1400 ms ease-in-out, starting at 120 ms. | The queue ends; the day moves on | Lerp the period palette in the painter. `uLensIn` is driven by a `CurvedAnimation`. |
| 10 | Widget Done | Tap Done on the widget | Tick draws 320 ms; the row dims to 60% after 300 ms | Plain tick | Native widget views: an `AnimatedVectorDrawable` tick |

**Reduce Motion.** Every transition becomes a 160 ms linear crossfade, with no blur, scale or slide.
- **Field:** stands still at its current frame (drift and breath are off).
- **Bloom:** a single 160 ms brightening to 0.25 with no ring.
- **Period change:** a 160 ms crossfade.
- **الحمد لله:** keeps the same timing.
- **Haptics:** stay on.

## Widget (Android "Next")

**Android widgets can't blur the wallpaper.** The surface is a bitmap of the field:
- rendered by the same shader with `Picture.toImage`;
- refreshed when the period changes;
- handed to `home_widget` (already in `pubspec.yaml`).

**Text and the Done button are native views.**

**Content:**
- **Row 1 is always the prayer:** "Dhuhr · Open until 15:21", or the next prayer and its time.
- **Row 2 is the next item:**
  - a habit or task has a 48 dp Done;
  - **medicine shows only "Medicine" and its time:** no name and no button.
- **While Excused:** the widget shows the Hijri date only.

## Red lines checked

| Red line | How the design meets it |
|---|---|
| 1 (prayer first) | The prayer is the largest thing on screen and row 1 of the widget |
| 2, 3 | No points or counters; the bloom is light, not a reward |
| 4 | Medicine has no name and no button on the widget |
| 5, 6 | No "late", no red, no streak |
| 9 | The end card names Asr and its time, and the capsule leaves |
| 11 | Tilt and touch stay on the device |
