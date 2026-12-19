# Round 3 references

Every choice in round 3 traces back to a source below. Each source has one line saying what round 3 takes from it. The last section maps each choice to the references that drove it.

What rounds 1 and 2 taught (owner's words): too much text, too corporate, no motion (round 1); too busy, and no Arabic or Islamic art (round 2). So the references below are about material, light and motion, not about ornament.

## 1. Apple Liquid Glass (WWDC 2025 and the HIG)

| # | Source | What round 3 takes |
|---|---|---|
| A1 | [Meet Liquid Glass, WWDC25 session 219](https://developer.apple.com/videos/play/wwdc2025/219/) (Chan, Shubham, Bruno) | **Lensing, not scattering:** glass bends the light behind it. **Materialize:** glass comes and goes by ramping its lensing, not by fading. **Press:** a pressed control "flexes and energizes with light" and "illuminates from within". **Light:** highlights move with interaction. **Restraint:** "Always avoid glass on glass." |
| A2 | [HIG: Materials](https://developer.apple.com/design/human-interface-guidelines/materials) (updated 9 Sep 2025) | **No Liquid Glass in the content layer**, and "use Liquid Glass effects sparingly". So glass is only the one action; the content card is a standard frosted material. The **regular** variant keeps text legible; the **clear** variant needs a 35% dimming layer. |
| A3 | [Get to know the new design system, WWDC25 session 356](https://developer.apple.com/videos/play/wwdc2025/356/) | **Shapes:** capsules for actions; concentric radii (inner radius = outer radius − padding). **Type:** bolder and start-aligned. |
| A4 | [Apple newsroom: a new software design (9 June 2025)](https://www.apple.com/newsroom/2025/06/apple-introduces-a-delightful-and-elegant-new-software-design/) | Glass "behaves like glass in the real world" and takes its colour from what is behind it. So the capsule's tint comes from the light under it. |
| A5 | [Designing Fluid Interfaces, WWDC18 session 803](https://developer.apple.com/videos/play/wwdc2018/803/) | Motion is **interruptible and springy**. Every transition is a spring that a new touch can take over, never a locked timeline. |
| A6 | [Design for Arabic, WWDC22 session 10034](https://developer.apple.com/videos/play/wwdc2022/10034/) (Mohamed Samir) | **Arabic type:** about 10% larger than Latin; zero tracking; opacity on whole words, never per letter (joints show through). **Numerals:** both Eastern and Western digits, chosen by the user. **Mirroring:** mirror layout; **never mirror backgrounds**: "the sun always rises from the east regardless the location or the language." |

## 2. Apple Design Award winners and finalists

| # | Source | What round 3 takes |
|---|---|---|
| D1 | [Lumy, 2025 finalist, Delight and Fun](https://developer.apple.com/design/awards/2025/) (Raja V) | A sun and moon tracker with a **curated palette per time of day** and glanceable widgets. Our light field takes its colour from the current prayer period. |
| D2 | [Opal, 2025 finalist, Social Impact](https://developer.apple.com/design/awards/2025/) and its [brand kit](https://brandkit.opal.so) | **Gradients are earned:** Opal keeps a black-and-white base and saves gradients for meaningful moments. Our field brightens once, at "Prayed", and otherwise stays calm. |
| D3 | [iA Writer, 2025 finalist, Interaction](https://developer.apple.com/design/awards/2025/) | **Type as the interface:** few words, large, nothing else. This drives Glow's composition, with no card. |
| D4 | [Gentler Streak, 2024 winner, Social Impact](https://www.apple.com/newsroom/2024/06/apple-announces-winners-of-the-2024-apple-design-awards/) (Gentler Stories) | Kind, no-shame habit design can win on design merit. No red, no loss copy, rest counts (red lines 5 and 6). |
| D5 | [Crouton, 2024 winner, Interaction](https://www.apple.com/newsroom/2024/06/apple-announces-winners-of-the-2024-apple-design-awards/) (Devin Davies) | **One big target at the right moment:** the hands-free cooking mode shows one step at a time. Now shows one card. |

## 3. Glass, neumorphism and ambient light by working designers

| # | Source | What round 3 takes |
|---|---|---|
| G1 | [Linear: "A Linear spin on Liquid Glass"](https://linear.app/blog/linear-liquid-glass) (Robb Böhnke, Oct 2025) | **Edge light:** it is computed from a signed distance field of the shape, with normals from its gradient and a light source that moves as you interact. Under Increase Contrast it gains solid outlines. Linear also **skipped refraction for dense text**: we refract only the background light, never text. |
| G2 | [Linear: How we redesigned the Linear UI, part II](https://linear.app/blog/how-we-redesigned-the-linear-ui) | **Themes from three inputs** (base, accent, contrast) in a perceptual colour space, so light and dark stay equally legible. Our palettes are built the same way and checked for contrast. |
| G3 | [Michal Malewicz (Hype4) on glassmorphism and neumorphism](https://builtin.com/design-ux/neumorphism-accessibility) | He named glassmorphism, then warned that about 80% of neumorphic shots fail WCAG. So depth is decoration, and the glyph or label always carries the contrast. |
| G4 | [Alexander Plyuto's banking concept, the origin of neumorphism](https://webflow.com/blog/neumorphism) ([Dribbble](https://dribbble.com/plyuto)) | **Soft raised surfaces lit from one side**, the same colour as the ground. Our card and small discs lift this way, by a little. |
| G5 | [Nielsen Norman Group: Glassmorphism](https://www.nngroup.com/articles/glassmorphism/) | Low translucency kills contrast. Our frosted card is about 70% opaque, enough for AA over the brightest light. |
| G6 | [Endel, Readymag essay by visual director Protey Temen](https://blog.readymag.com/tune-in-drop-out-how-endel-helps-get-into-the-flow-via-immersive-soundscapes-5ab08d932687/) | **Semi-generative visuals driven by real inputs** (time, light, weather) that feel like "a window". Our field is driven by the real prayer time, not by decoration. |
| G7 | [Stripe's WebGL mesh gradient, reverse-engineered by Kevin Hufnagl](https://www.bram.us/2021/10/13/how-to-create-the-stripe-website-gradient-effect) | **A whole ambient background can be one small shader** with a few colour stops, cheap enough for every frame. This is the model for our field shader. |
| G8 | [Gleb Kuznetsov / Milkinside on Dribbble](https://dribbble.com/glebich) | **Light inside glass for AI and voice UI**: one luminous form carries the state. Glow's horizon light is that single form. |
| G9 | [Rauno Freiberg: Invisible Details of Interaction Design](https://rauno.me/craft/interaction-design) | **Every touch answers at once, during the gesture, not after it.** That drives press-in-on-down, the touch light and interruptible springs. |
| G10 | [Benji Taylor and the Family team: Family Values](https://benji.org/family-values) | **One surface that morphs instead of new screens** ("fluidity touches every interaction"). Prayed → habit → end is one card changing, as the hero requires (§6: "one motion, not two screens"). |
| G11 | [Liquid Glass in CSS and SVG (ekino)](https://medium.com/ekino-france/liquid-glass-in-css-and-svg-839985fcb88d) and [LogRocket](https://blog.logrocket.com/how-create-liquid-glass-effects-css-and-svg/) | **Web refraction is Chrome-only.** The prototype therefore draws its glass in WebGL, the same way Flutter will. |

## 4. Apps known for this feel

- **Apple Weather and the iOS 26 Lock Screen** ([A4](https://www.apple.com/newsroom/2025/06/apple-introduces-a-delightful-and-elegant-new-software-design/)): a sky behind thin glass, with a large light clock. They show that a time can be the hero.
- **Opal** (D2): calm black and white with one gradient moment.
- **Endel** (G6): an ambient visual that answers the world and stays quiet.
- **Linear mobile** (G1): glass with a moving light source, and no refraction over text.
- **Family** (G10): fluid trays and micro-interactions on every touch.

## 5. Arabic type in glass UIs

| # | Source | What round 3 takes |
|---|---|---|
| T1 | [Readex Pro](https://github.com/ThomasJockin/readexpro) (Nadine Chahine and Thomas Jockin, after [Lexend](https://github.com/googlefonts/lexend); [SIL OFL 1.1](https://github.com/ThomasJockin/readexpro/blob/master/OFL.txt)) and [Google's write-up](https://material.io/blog/readex-pro-legibility-arabic-type-design) | **One family for Arabic and Latin, designed for legibility,** with a variable weight axis (160–700). We already bundle it, it is offline and open-licensed, and its Arabic and Latin share metrics, so mixed lines sit level. Light weights carry the large display sizes, like the Lock Screen clock. |
| T2 | [W3C: Arabic and Persian Layout Requirements](https://www.w3.org/TR/alreq/) | **Arabic needs more line height** (marks above and below), and never letter-spacing. |
| T3 | [A6, Design for Arabic](https://developer.apple.com/videos/play/wwdc2022/10034/) | **Arabic is 10% larger, with zero tracking.** Fade whole words. Don't mirror the sun. |
| T4 | [Design Principles for Bi-Scriptual Arabic-Latin Typography (Khajeh, Univ. of Hertfordshire, 2024)](https://uhra.herts.ac.uk/id/eprint/25991/) | **Match the visual size and weight of the two scripts, not their nominal point size.** |

**Rejected:**
- **SF Pro and SF Arabic:** they can't ship on Android.
- **Reem Kufi:** it reads as heritage Kufic, which the owner asked us to drop.
- **Vazirmatn:** its Latin is Roboto.

## 6. Flutter build references

| # | Source | What round 3 takes |
|---|---|---|
| F1 | [BackdropFilter API](https://api.flutter.dev/flutter/widgets/BackdropFilter-class.html) | **Backdrop blur is "relatively expensive"**, so we avoid it where we can. |
| F2 | [BackdropGroup and BackdropFilter.grouped](https://api.flutter.dev/flutter/widgets/BackdropGroup-class.html) | **Several backdrop filters can share one backdrop read,** for any screen where real content scrolls under glass. |
| F3 | [fluid_glass (a port of Kyant0's AndroidLiquidGlass)](https://pub.dev/packages/fluid_glass), [liquid_glass_renderer](https://pub.dev/packages/liquid_glass_renderer) | **Shader refraction through `ImageFilter.shader` needs Impeller.** Keep a plain-blur fallback. |
| F4 | [flutter#187820](https://github.com/flutter/flutter/issues/187820) (as cited by those packages) | **A shader filter stacked over another backdrop filter can read a stale frame on iPhone.** This is one more reason to have no glass on glass. |

## Choices and the references that drove them

| Choice | Driven by |
|---|---|
| **One ambient light field per screen,** coloured by the current prayer period and still when idle | D1, G6, G7, D2 |
| **The sun's place in the field is real (east to west) and is never mirrored in Arabic** | A6, T3 |
| **Liquid Glass only on the one action (capsule).** The content card is a frosted standard material. No glass on glass. | A1, A2, G1 |
| **The glass refracts and edge-lights the field, never text.** The light source follows the finger. | A1, G1, G11 |
| **Glass appears and leaves by ramping its lensing,** not by fading | A1 |
| **Press:** the capsule flexes, lights from within at the touch point, and springs back. A touch light blooms in the field under any finger. | A1, A5, G9 |
| **Prayed → الحمد لله → habit → end is one surface morphing** | G10, §6 of the product analysis |
| **Neumorphism, by a little:** the card and the small discs lift from the ground on one top light, and sink when pressed. Glyphs carry at least 4.5:1, so the depth is decoration only. | G3, G4, G5 |
| **Capsule shapes and concentric radii** | A3 |
| **Readex Pro alone,** with light weights for display. Arabic is 10% larger with more line height. | T1, T2, T3, T4 |
| **Glow: type on light with no card** | D3, D5, G8 |
| **Daylight: one frosted card on a porcelain ground** | A2, G4, D1 |
| **Palettes checked for AA in both themes and at the brightest point of the field** | G2, G3, G5 |
| **In Flutter, glass reads the field's uniforms, not the screen,** so Now has no BackdropFilter | F1, F2, F3, F4, G7 |
