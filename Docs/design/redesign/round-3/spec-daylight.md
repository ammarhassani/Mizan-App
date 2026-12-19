# Daylight: spec

**The idea.** The screen is a porcelain sky. The sun sits where the real sun is (east to west, never mirrored), and its colour is the prayer period's. Below it:
- **one frosted card** holds the words, lifted a little from the ground (neumorphism);
- **one tinted glass capsule** under the card is the action.

The Glow and Daylight variants share one language. They differ in palette (Daylight leads with light) and in composition (a card under the sun, rather than type on the dark).

**Where to find it:**
- **Canvas:** https://claude.ai/artifact/B9N3PbjxbZgYnc2C5w839z. The artboards are *Daylight: English, light*, *Daylight: Arabic*, *Daylight: dark* and *Daylight: Android Next widget*.
- **Prototype source:** `build/phone.src.html` (variant `daylight`). `build/gen.py` writes the canvas files and the local previews.
- **References:** `references.md`. IDs such as A1 and G4 point there.

## Palette

**Built per period.** Each period has three light stops: **sun**, **sky** and **sky 2**, placed as fractions of the screen.
- **No red:** no stop is red, and colour never marks a state.
- **Only Dhuhr and Asr are in the prototype.** The other three periods are proposed.

### Light (lead theme)

| Token | Hex | Role, and measured contrast (worst pixel, all four states) |
|---|---|---|
| ground top / bottom | `#EEF1F8` / `#E2E6F2` | Porcelain |
| ink | `#10132A` | Prayer name 14.1:1, end time 14.4:1 |
| inkSoft | `#454B66` | Weekday, "Open until", "After Dhuhr": at least 5.8:1 |
| card | `#FFFFFF` at 54% over the field (blur 30) | Frosted card |
| capsule tint | `#2B3FE0` at 90% (centre) → 27% (rim) | Ultramarine glass |
| on capsule | `#FFFFFF` | At least 5.8:1, including while pressed |
| pill surface | `rgba(255,255,255,.62)` | Ink on it, 16.5:1 |
| disc surface | `rgba(255,255,255,.55)` | |
| raised shadow | `0 -2 6 rgba(255,255,255,.9)`, `0 5 12 rgba(30,38,90,.16)` | Neumorphic lift, lit from the top |
| sunk shadow | inset `0 3 7 rgba(30,38,90,.20)`, inset `0 -1 2 rgba(255,255,255,.9)` | Pressed |
| focus ring | `#2B3FE0`, 3 px, 3 px offset | |
| touch light | `#FFFFFF`, peak 0.50 | |

| Period | Sun | Sky | Sky 2 | Sun at (x, y) |
|---|---|---|---|---|
| Fajr (proposed) | `#FFB08A` | `#8FA6FF` | `#F3B8D8` | (0.18, 0.34) |
| Dhuhr | `#FFC94A` | `#7FA6FF` | `#C4A8FF` | (0.50, 0.19) |
| Asr | `#FFB05C` | `#B896FF` | `#FFC2AE` | (0.78, 0.26) |
| Maghrib (proposed) | `#FF9A5C` | `#9C7BFF` | `#FFB0C8` | (0.88, 0.42) |
| Isha (proposed) | `#AFC0FF` (moon) | `#6F7BE0` | `#B7A6F0` | (0.62, 0.18) |

**Light placement and compositing:**
- **Sun:** sigma 140 px, strength 0.95.
- **Sky:** at (0.04, 0.86), sigma 230, strength 0.70.
- **Sky 2:** at (1.00, 0.60), sigma 200, strength 0.62.
- **Compositing:** each stop mixes toward its colour by its own strength, so the screen stays high-key.

### Dark (other theme)

| Token | Hex | Role, contrast |
|---|---|---|
| ground top / bottom | `#080A16` / `#0D1026` | |
| ink | `#F2F4FB` | Prayer name 13.2:1 |
| inkSoft | `#AEB5CC` | At least 7.0:1 at rest. The weekday dips to 4.85:1 during the 0.5 s bloom. |
| card | `#141830` at 72% over the field | |
| capsule tint | `#9BA8FF` at 88% → 26% | Periwinkle glass |
| on capsule | `#0B0E1C` | At least 6.6:1 |
| pill surface | `rgba(30,34,58,.78)` | Ink on it, 14.0:1 |
| disc surface | `rgba(30,34,58,.70)` | |
| raised shadow | `0 -1 3 rgba(255,255,255,.06)`, `0 6 14 rgba(0,0,0,.5)` | |
| sunk shadow | inset `0 3 8 rgba(0,0,0,.55)`, inset `0 -1 2 rgba(255,255,255,.05)` | |
| focus ring | `#9BA8FF` | |
| touch light | `#9BA8FF`, peak 0.30 | |

| Period | Sun | Sky | Sky 2 | Sun at |
|---|---|---|---|---|
| Fajr (proposed) | `#FF9F70` | `#3D5BD9` | `#B0508F` | (0.18, 0.36) |
| Dhuhr | `#FFB938` | `#3D6BFF` | `#7B4DFF` | (0.56, 0.25) |
| Asr | `#FF9446` | `#8A55F0` | `#D0508A` | (0.80, 0.30) |
| Maghrib (proposed) | `#FF7A45` | `#6A45E0` | `#C04A7A` | (0.88, 0.42) |
| Isha (proposed) | `#8FA3FF` | `#2E3FB8` | `#5A3FB0` | (0.62, 0.20) |

**Dark placement and compositing:**
- **Sun:** sigma 104 px, strength 0.85. It is smaller and further from the top-start corner than in light, so the weekday keeps AA.
- **Sky:** strength 0.55. **Sky 2:** strength 0.42.
- **Compositing:** stops add to the ground, clamped at 1.

## Fonts

**Readex Pro** (Chahine and Jockin; [repo](https://github.com/ThomasJockin/readexpro); [SIL OFL 1.1](https://github.com/ThomasJockin/readexpro/blob/master/OFL.txt); [variable file](https://github.com/google/fonts/tree/main/ofl/readexpro)).
- **One family** for Arabic and Latin (T1).
- **Bundle the variable file** (weight 160–700) in place of today's three static files. Drop Reem Kufi.
- **Arabic:** about 10% larger, more line height, and never letter-spacing (A6, T2).

## Type scale

| Role | Latin (size / line / weight) | Arabic (size / line / weight) | Used for |
|---|---|---|---|
| display | 60 / 68 / 300, tracking −1% | 66 / 92 / 300, tracking 0 | Prayer name |
| time | 60 / 66 / 250, tracking −2% | 60 / 66 / 250 | End-card time |
| moment | 44 / 64 / 400 | same (always Arabic) | الحمد لله |
| title | 30 / 38 / 400 | 32 / 50 / 400 | "Read 1 page" |
| lead | 22 / 28 / 400 | 23 / 36 / 400 | "Done until Asr" |
| body | 18 / 26 / 400 | 20 / 32 / 400 | "Open until 15:21" |
| action | 19 / 24 / 500 | 21 / 28 / 500 | Capsule label |
| label | 15 / 20 / 400 | 16 / 26 / 400 | Weekday, "After Dhuhr", pills |

**Text scales with the system setting, up to 200%.** The card grows in height and the sun area above it gives way, so text never truncates.

## Spacing and shape

- **Steps:** 4, 6, 8, 12, 16, 20, 22, 24, 28, 32, 48, 64. Screen margin 20 (card and capsule), 24 (top row).
- **Layout on a 390 × 844 screen:**
  - top row at 48;
  - sun area 96–404;
  - card 404–672 (268 tall, 28 padding);
  - capsule 68 tall, 40 from the bottom.
- **Habit card:** text and pills are centred as a group, 22 apart.
- **Alignment:** content is start-aligned (A3). The الحمد لله moment is centred in the card.
- **Shapes:**
  - card: radius 32;
  - pills inside the card: capsules, radius 24 (A3);
  - capsule: radius 34 (height / 2);
  - disc: 48;
  - widget: 28.
- **Touch targets** are 48 dp or more.

## Glass

**Two surfaces:**
- **the card**, a standard frosted material in the content layer (A2);
- **the capsule**, the only Liquid Glass element (A1).

**Both are drawn by the field shader from the field's own uniforms,** so Now needs no BackdropFilter (F1, F4).

**Analytic blur:** a light of sigma s seen through blur b has sigma √(s² + b²), and its strength scales by s² / (s² + b²).

| Parameter | Card (frosted, neumorphic) | Capsule (Liquid Glass) |
|---|---|---|
| blur | 30 px (analytic) | 4 px (analytic) |
| refraction | None | **Rim:** samples 30 px outward along the edge normal, with a squared falloff over a 9 px bezel. **Centre:** magnifies 7%. |
| saturation | ×1.35 | ×1.4 |
| tint | Light `#FFFFFF` 54%; dark `#141830` 72% | Light `#2B3FE0` 90% → 27% at the rim; dark `#9BA8FF` 88% → 26% |
| edge light | A 1.5 px top rim, 0.22 + 0.65 × (top-facing)^1.5; in dark × 0.3 | **Rim:** a 1.3 px specular line, 0.30 + 1.0 × (n·L)^1.5 on the lit side and 0.45 × (n·−L)² on the far side. **Bezel:** 0.06 glow. **Sheen:** a 16% lift toward L. |
| light direction | From the top | **At rest:** toward the sun, so the top edge is lit. **Pointer:** blends 45% toward a hovering pointer and 70% toward a pressing finger. |
| neumorphic lift | **Below:** a shadow, the shape offset 18 px, soft over −14 to 46 px, 60% strength, made by multiplying the field by (0.80, 0.82, 0.90). **Above:** a highlight, the shape offset −12 px, 50% toward white. In dark the shadow is 75% black and the highlight +3%. | **Shadow:** 10 px down, soft over 8 to 30 px |
| press | None (it isn't a control) | **Lights from within:** at the finger, sigma 46, +12% white (light) or +30% (dark). **Edge light** ×1.6. |
| Increase Contrast / Reduce Transparency | Card tint 100% (opaque), with a 1 px ink outline at 12% | Tint 100%, with a 1.5 px outline |

## Motion

**Same rules and engine as Glow** (see `spec-glow.md`, Motion). Only these values differ:

| # | Animation | Trigger | Duration and curve | Daylight specifics | Flutter build |
|---|---|---|---|---|---|
| 1 | Ambient drift | Visible, and input in the last 10 s | Drift ±9–18 px, ω 0.11–0.21; the sun breathes ±5% at ω 0.785 | The sun drifts near its real position. After the end card, drift runs at 55%. | `Ticker` → `FragmentShader` uniforms; stops when idle 10 s, in the background, or under reduce motion |
| 2 | Touch light | Pointer down | 120 ms in, 600 ms out, cubic ease-out | White light, peak 0.50 (dark: periwinkle 0.30). Seen blurred through the card. | Root `Listener` → `uTouch` |
| 3 | Edge light follows | Hover, press or tilt | 200–300 ms ease-out | | Lerp `uLight` |
| 4 | Capsule press | Pointer down on the capsule | **Down:** scale (1.025, 1.07), 140 ms `cubic-bezier(.2,.8,.3,1)`. **Up:** spring 520 ms `cubic-bezier(.3,1.7,.45,1)` (stiffness 380, damping 16) | Light from within +12%, so the white label stays above 4.5:1 | `SpringSimulation` → `Transform.scale` |
| 5 | Neumorphic press | Disc or pill | 120–140 ms ease: raised → sunk, scale 0.96–0.97 | Pills live inside the card | `CustomPainter` inner shadow |
| 6 | Prayed → الحمد لله | Tap "Prayed" | As in Glow: 240 ms out; bloom up 260 ms then fades 640 ms from 300 ms; ring 0 → 1100 px over 1000 ms; الحمد لله in at 100 ms (480 / 560 ms), out at 860 ms (240 ms) | **Sun swell:** +35% in size and +30% in strength (dark: +12% and +10%). The ring is the sun's colour lightened halfway to white, and is seen blurred through the card. الحمد لله is centred in the card. | One 1 s `AnimationController` with `Interval`s |
| 7 | Habit arrives | 860 ms | 60 ms delay; 480 / 560 ms `cubic-bezier(.2,.8,.2,1)` | **The card never moves.** Only its contents change, and "Done" arrives in the capsule 120 ms later. | Keyed switcher inside a fixed card |
| 8 | Done | Tap | Tick draws over 320 ms; end at 520 ms | | `PathMetric` |
| 9 | End | After Done, Skip today or Later | Habit out 240 ms (on skip, 32 px toward the reading end); the capsule materializes out over 480 ms ease-in-out; the end text comes in after 260 ms | **The sun glides from (0.50, 0.19) to (0.78, 0.26),** and the palette goes Dhuhr → Asr over 1400 ms ease-in-out. The card stays: it now says "Done until Asr / 15:21". | Lerp the palette and positions |
| 10 | Widget Done | Tap | Tick 320 ms; the row dims to 60% | | `AnimatedVectorDrawable` |

**Reduce Motion:** as in Glow. Every transition is a 160 ms linear crossfade, the field is still, and the bloom is a single 160 ms brightening.

## Widget (Android "Next")

**The same rules as Glow:**
- the surface is a bitmap of the field, rendered from the shader;
- text and buttons are native views through `home_widget`.

**Content:**
- **Row 1:** the prayer and its time.
- **Row 2:** the next item, with a 48 dp ultramarine Done.
- **Medicine:** "Medicine" and its time, with no name and no button.
- **Surface:** porcelain, with a corner of the period's sun.

## Red lines checked

**The same as Glow:**
- prayer first;
- no points or counters;
- the bloom is light, not a reward;
- medicine is unnamed with no button;
- no "late" and no red;
- the end card names Asr and its time;
- nothing leaves the device.
