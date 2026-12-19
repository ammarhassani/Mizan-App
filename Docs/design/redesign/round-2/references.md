# Mizan redesign, round 2: references

Research for round 2, 2026-12-19. The canvas is "Mizan redesign: round 2" (https://claude.ai/artifact/VoXhTvCHCbhY7jRCEy8aCB). It holds two directions:

- **Rawshan (روشن):** sunlight through a carved lattice.
- **Ebru (إبرو):** the day as marbled water.

Each table row says what the reference gives the design. The last section maps every design choice back to the reference that drove it. Items marked ⚠ could not be fully verified.

## What round 1 taught

The owner rejected round 1: "too much texts / too corporate / so 2011 / lacks motion, micro interactions, animations, graphics".

Round 2 therefore follows four rules:
- Each screen carries a prayer name, a time and one action.
- The picture carries the meaning.
- Every touch moves something.
- The screen has a live ambient layer that settles when left alone.

No spec text sits on the canvas. The values live in `spec-rawshan.md` and `spec-ebru.md`.

## 1. Award-winning apps

| Reference | Recognition | What we take |
|---|---|---|
| [Tide Guide](https://www.apple.com/newsroom/2026/06/apple-reveals-winners-of-the-2026-apple-design-awards/), Condor Digital | ADA 2026 winner, Visuals and Graphics | A natural daily cycle drawn as custom-animated graphics, in a palette that matches the sky. The closest analogue to a prayer day. |
| [Moonlitt](https://developer.apple.com/news/?id=v1nphz91), Flipping Hues | ADA 2026 winner, Interaction | The team's words: "it was like the interface was breathing." The astronomy stays under the hood. |
| [Sunlitt](https://developer.apple.com/articles/sunlitt), Flipping Hues | ADA 2024 finalist, Visuals and Graphics | A 3D monolith casts a moving shadow to show where the sun is. "When a user opens the app, they 'feel' the sun." |
| [Lumy](https://www.apple.com/newsroom/2024/12/apple-honors-2024-app-store-award-winners/), Raja V. | App Store Awards 2024, Apple Watch App of the Year; [ADA 2025 finalist](https://developer.apple.com/design/awards/2025/) | Sun events as a single graphic with a countdown. This maps almost directly onto prayer times. |
| [(Not Boring) Habits](https://developer.apple.com/news/?id=9ab1g4r3), Andy Allen | ADA 2022 winner, Delight and Fun | Completion is a physical event: a press that makes you hold, a burst on release, sound and haptics together. "Minimalism is a fun place to visit… not somewhere I want to live" ([RevenueCat interview](https://www.revenuecat.com/blog/growth/andy-allen-not-boring-software-launched-podcast-2026)). |
| [(Not Boring) Camera](https://notbor.ing/) | ADA 2026 finalist, Visuals and Graphics | Every control is a material object that tilts under the finger. |
| [Any Distance](https://developer.apple.com/news/?id=uiiopcl8), Luke Beard and Daniel Kuntz | ADA 2023 winner, Visuals and Graphics | An ambient generative backdrop rendered on the GPU behind plain content. |
| [Flighty](https://developer.apple.com/news/?id=970ncww4) | ADA 2023 winner, Interaction | "Almost boringly obvious": one line per state, and what is shown changes with time. |
| [Duolingo](https://blog.duolingo.com/world-character-visemes) | ADA 2023 winner, Delight and Fun | Characters animated in Rive as layered state machines. We take the mechanism, not the XP or leaderboards (red line 2). |
| [Gentler Streak](https://gentlerstories.com/gentlerstreak/), Gentler Stories | ADA 2024 winner, Social Impact | Rest and sickness are normal states: "Taking a break never means starting over." The model for Excused states and lapses. |
| [Tiimo](https://www.apple.com/newsroom/2025/12/apple-unveils-the-winners-of-the-2025-app-store-awards/) | App Store Awards 2025, iPhone App of the Year | "Animations move slowly and subtly, designed to guide attention rather than demand it" ([Tiimo sensory design](https://tiimoapp.com/resource-hub/sensory-design-neurodivergent-accessibility)). |
| [Bears Gratitude](https://developer.apple.com/news/?id=i74v3f4r) | ADA 2024 winner, Delight and Fun | Art first: the illustration drives the design, and the words are few. |
| [Focus Friend](https://blog.google/products/google-play/best-apps-games-2025/), Hank Green and Bria Sullivan | App Store Awards 2025, Cultural Impact; Google Play Best App 2025 | Progress shown as a quiet ambient animation. Its sock currency and "sad bean" break red lines 2 and 6, so we take only the ambient idea. |
| [Liquid Glass](https://developer.apple.com/videos/play/wwdc2025/219/), Apple | WWDC25 platform direction | A material that bends light, flexes on touch and lights from within. It sets the 2025–26 baseline of light, depth and responsive material. We use it as a level to reach, not a look to copy. |

## 2. Motion craft

| Reference | What we take |
|---|---|
| [Designing Fluid Interfaces](https://developer.apple.com/videos/play/wwdc2018/803/), WWDC18 session 803 | Respond instantly, keep the gesture's momentum, interrupt anything. Swipe-to-skip follows the finger 1:1 and keeps its throw. |
| [Animate with springs](https://developer.apple.com/videos/play/wwdc2023/10158/), WWDC23 session 10158 | Specify springs as duration plus bounce (about 15% is brisk, 30% is bouncy). Every spring in the specs is written that way. |
| [Designing Audio-Haptic Experiences](https://developer.apple.com/videos/play/wwdc2019/810/), WWDC19 session 810 | Causality, harmony and utility: one haptic per meaningful event, matched to what is seen. |
| [HIG Motion](https://developer.apple.com/design/human-interface-guidelines/motion) and [HIG Playing haptics](https://developer.apple.com/design/human-interface-guidelines/playing-haptics) | "Avoid adding motion to UI interactions that occur frequently." Haptics should be something "people may not be conscious of, but miss when it's turned off." |
| Emil Kowalski, [Great Animations](https://emilkowal.ski/ui/great-animations) and [Hold to Delete](https://emilkowal.ski/ui/building-a-hold-to-delete-component) | Ease-out, most motion under about 300 ms, a 0.97 press scale. Our press states use 120–140 ms. |
| Rauno Freiberg, [Invisible Details of Interaction Design](https://rauno.me/craft/interaction-design) | Spatial consistency: things leave the way they came. Destructive gestures commit only when the gesture ends, so a skip commits on release, never mid-drag. |
| Josh W. Comeau, [A Friendly Introduction to Spring Physics](https://www.joshwcomeau.com/animation/a-friendly-introduction-to-spring-physics/) | Why the opening's iris is a spring, not a Bézier curve. |

## 3. Rive, Lottie, Flutter: buildability

| Reference | What it sets |
|---|---|
| [Writing and using fragment shaders](https://docs.flutter.dev/ui/design/graphics/fragment-shaders), Flutter docs | `FragmentProgram.fromAsset`, float uniforms and `sampler2D` only. `ImageFilter.shader` works only on Impeller. Both ambient layers are specified within these limits. |
| [Impeller](https://docs.flutter.dev/perf/impeller) | The only renderer on iOS. The default on Android API 29 and up, with an OpenGL fallback below that. A painter fallback is specified for older Android phones. |
| [SpringDescription.withDurationAndBounce](https://api.flutter.dev/flutter/physics/SpringDescription-class.html) | Takes Apple's duration-and-bounce numbers directly. |
| [HapticFeedback](https://api.flutter.dev/flutter/services/HapticFeedback-class.html) | `selectionClick`, `lightImpact` and `successNotification` are the only haptics the specs use. |
| [Wonderous](https://github.com/gskinnerTeam/flutter-wonderous-app), gskinner with the Flutter team | Evidence that layered illustration with motion and a "reduce animation" mode ships in Flutter. |
| [flutter_animate](https://pub.dev/packages/flutter_animate), gskinner | Chained text entrances and staggers. |
| [rive](https://pub.dev/packages/rive) and Rive [data binding](https://rive.app/docs/editor/data-binding/overview) | Bundled offline. Specify view-model properties, not inputs (inputs are deprecated). Used for the button blobs and the press states if the team prefers authored motion to code. |
| [Duolingo × Rive](https://rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life) | One state machine blends states in real time, and the files stay small. |
| [dotLottie state machines](https://docs.lottiefiles.com/en/format/dotlottie/interactivity/state-machines) | Possible, but the [Flutter player](https://pub.dev/packages/dotlottie_flutter) is pre-1.0. Rive is preferred. |
| [Inigo Quilez, domain warping](https://iquilezles.org/articles/warp/) | The recipe for the Ebru ambient swirl as a cheap shader displacement of a cached image. |

## 4. Dribbble and Behance motion

Techniques come from each shot's title and description. I could not watch every video.

| Shot | Designer | What we take |
|---|---|---|
| [Task completion micro interaction](https://dribbble.com/shots/25797132-Task-completion-micro-interaction) | Robin Holesinsky, 2025 | Completion hands off to the next card in one motion. Prayed turns into the habit the same way. |
| [Tactile Glass Button, WebGL2 GLSL optics](https://dribbble.com/shots/27816583-Tactile-Glass-Button-Real-Time-WebGL2-GLSL-Optics) | uixNinja, 2026 | A press drawn with light (rim light and refraction) in a shader. Rawshan's press brightens its slab instead of rippling. |
| [Jelly Switch](https://dribbble.com/shots/27963408-Jelly-Switch) | Mik Skuza, 2026 | Soft-body squash and stretch. Ebru's pigment buttons squash on press and spring back. |
| [Watercolor Blob Animation](https://dribbble.com/shots/27748170-Watercolor-Blob-Animation) | Kate Keechook, 2026 | Pigment that blooms as a volume. Ebru's drops bloom. |
| [Procedural Jellyfish lock screen](https://dribbble.com/shots/27652754-Procedural-Jellyfish-lock-screen) | Gleb Kuznetsov (Milkinside), 2026 | A procedural ambient layer as the whole screen. Both directions' ambient layers. |
| [Natural Phone home screen](https://dribbble.com/shots/25098782-Natural-Phone-Home-screen-design) | Gleb Kuznetsov, 2024 | A compact widget that carries the app's material, not a generic card. |
| [iPhone Corner Dial](https://dribbble.com/shots/25582200-iPhone-Corner-Dial) | Voicu Apostol, 2025 | A physical dial. Kept for the time wheels in later screens. |
| ⚠ [Hibrayer: Animating Arabic Typography](https://www.behance.net/gallery/93073375/Hibrayer-Animating-Arabic-Typography) | Sherif Muhammad | Each word moves the way it means. Behance blocked fetching, so this comes from the title only. |
| ⚠ [Arabic kinetic typography for Cairokee](https://www.behance.net/gallery/112203595/Arabic-kinetic-typography-for-Cairokee) | Mohamed Murad | Arabic set as the moving image. From the title only. |
| ⚠ [Geometric Patterns Animation](https://www.behance.net/gallery/63279427/Geometric-Patterns-Animation) | Behance | Islamic geometry animated in time with sound. From the title only. |

## 5. Rawshan: light, lattice and shadow

| Reference | What we take |
|---|---|
| [Historic Jeddah, the Gate to Makkah](https://whc.unesco.org/en/list/1361), UNESCO 2014 ([Google Arts & Culture](https://artsandculture.google.com/project/jeddah-historic-district)) | A rawshan is a projecting wooden lattice bay that filters light, lets air through and keeps the inside private. The direction is named after it: privacy and light, a Hijazi source. |
| [Ahmad Angawi, mangour screens at the British Museum](https://www.factum-arte.com/pag/1287/mangour-screens-at-the-british-museum) (Factum Arte, 2018) | A living Saudi reinterpretation of Jeddah lattice work, in hinged screens that open and close. Our lattice panel slides along its rail. |
| [Institut du Monde Arabe](https://the.akdn/en/how-we-work/our-agencies/aga-khan-trust-culture/akaa/institut-du-monde-arabe), Jean Nouvel with Architecture-Studio, 1987 | Photosensitive panels "that operate like a camera's diaphragm". Many apertures stuck over the years ([analysis](https://moremorexless.blogspot.com/2017/01/arab-world-institue.html)), so the still state has to look finished. This gave the prayer opening that irises open on Prayed, and the reduced-motion design. |
| [Al Bahr Towers](https://www.archdaily.com/270592/al-bahar-towersresponsive-facade-aedas), Aedas (AHR), 2012 | A facade that folds with the sun across the day. Our light's angle and length follow the real sun. |
| [Louvre Abu Dhabi dome](https://www.louvreabudhabi.ae/en/about-us/architecture), Ateliers Jean Nouvel, 2017 | The "rain of light": layered star patterns cast dappled light. Our lattice shadow is layered with a palm frond's shadow and drifting motes. |
| [Anila Quayyum Agha, Intersections](https://www.designboom.com/art/anila-quayyum-agha-intersections-artprize-shadow-light-10-15-2014/), 2014 | One light source and a room-sized geometric shadow. The whole screen is the wall. |
| [Zarah Hussain, Numina](https://riyadhart.sa/en/artworks/numina-2022), shown at Noor Riyadh 2022 ([interview](https://www.studiointernational.com/zarah-hussain-video-interview-i-dont-think-something-thats-spiritual-precludes-the-use-of-technology)) | Islamic geometry animated with code. Her *Infinite Light* switches on at sunset, "aligning with the celestial rhythms that structure Islamic time." The closest precedent for light tied to prayer time. |
| [Noor Riyadh](https://www.designboom.com/art/59-artists-illuminate-saudi-capital-dazzling-public-artwork-noor-riyadh-2025-11-20-2025/), 2025 edition | A Saudi tradition of light art, including shadow work by Saudi artists. Dark mode is the same wall at night, lit from inside like a lantern. |
| [Craig S. Kaplan, Islamic star patterns](https://cs.uwaterloo.ca/~csk/other/starpatterns/) ([Kaplan and Salesin 2004](https://cs.uwaterloo.ca/~csk/publications/Papers/kaplan_salesin_2004_b.pdf)) | Hankin's contact-angle method: animating the angle opens and closes a star. That is the iris, as pure geometry. |
| Eric Broug, [School of Islamic Geometric Design](https://sigd.teachable.com) | Correct proportions for the star and cross. The eight-point star's inner radius is 0.7654 of its outer radius. |
| [Lu and Steinhardt, *Science* 2007](https://doi.org/10.1126/science.1135491) | Girih tiles that grow without repeating. Reserved for the habit screen's long-term view. |

## 6. Ebru: marbling

| Reference | What we take |
|---|---|
| [UNESCO: Ebru, Turkish art of marbling](https://ich.unesco.org/en/RL/ebru-turkish-art-of-marbling-00644), 2014 | A living heritage craft, taught from master to apprentice. Ebru is the reference, not a pastiche. |
| Aubrey Jaffer, [Dropping Paint](https://people.csail.mit.edu/jaffer/Marbling/Dropping-Paint) and [Mathematics](https://people.csail.mit.edu/jaffer/Marbling/Mathematics) | The drop map `P' = C + (P − C)·√(1 + r²/|P − C|²)` preserves area, so each new drop pushes every earlier ring outward. Every event in the Ebru flow is one drop. |
| [Lu, Jaffer, Jin, Zhao and Mao, "Mathematical Marbling", IEEE CG&A 2012](https://doi.org/10.1109/MCG.2011.51) | Closed-form drops and tine lines, with no fluid simulation. The day can be stored as a short list of events and redrawn exactly. |
| [The Coding Train #183, Mathematical Marbling](https://thecodingtrain.com/challenges/183-mathematical-marbling), Daniel Shiffman, 2024 | The polygon-and-refine approach used in the prototype. |
| [Amanda Ghassaei, Digital marbling](https://blog.amandaghassaei.com/2022/10/25/digital-marbling/) | A GPU route for the ambient layer. |
| Necmeddin Okyay and Mustafa Düzgünman ([TDV İslâm Ansiklopedisi](https://islamansiklopedisi.org.tr/duzgunman-mustafa)) | *Çiçekli* (flowered) ebru: flowers made by pulling a stylus through drops. Done pulls the day's rings into an eight-petal flower. ⚠ The exact stroke order of the classic tulip is not documented in text, so our flower uses radial strokes, not the tulip. |
| [Garip Ay](https://www.thisiscolossal.com/2020/07/garip-ay-water-paintings/) ([interview](https://museum-week.org/magazine/2020/08/05/5-questions-to-the-ebru-artist-garip-ay/)) | Ebru performed as live motion on water. The surface answers the finger. |
| [Hikmet Barutçugil](https://www.turkishculture.org/whoiswho/turkish-traditional-art/hikmet-barutcugil-226.htm) | Contemporary ebru in bold, saturated colour. The licence for bold pigments. |

## 7. Arabic type and motion

| Reference | What we take |
|---|---|
| [Saudi Design Festival identity](https://www.dandad.org/work/d-ad-awards-archive/saudi-design-festival-visual-identity), Tarek Atrissi Design (D&AD Graphite Pencil, Typography) | A variable wordmark animated along its axes. Rawshan's prayer name gains weight under the finger (Reem Kufi's weight axis). |
| [Morcos Key](https://www.itsnicethat.com/articles/morcos-key-graphic-design-220222), Wael Morcos and Jon Key | Arabic and Latin as equals. Every Arabic screen is drawn as Arabic, not mirrored English. |
| [Bahia Shehab, "A thousand times no"](https://www.ted.com/talks/bahia_shehab_a_thousand_times_no) | A whole visual language from one form. Each direction uses one motif only: the star in Rawshan, the drop in Ebru. |
| [Khatt Foundation](https://www.khtt.net/en/page/373/about-the-khatt-foundation) | Pairing Arabic and Latin faces by matching their structure. Both type pairings follow this. |
| [W3C Arabic and Persian Layout Requirements](https://www.w3.org/TR/alreq/) | Arabic-Indic digits run left to right inside Arabic text. "١٥:٢١" is set this way. |
| [Design for Arabic](https://developer.apple.com/videos/play/wwdc2022/110441/), WWDC22 | Progress and time run right to left. The 28-day ring and the swipe direction mirror in Arabic, while the light does not, because light is physical. |

## 8. Fonts and licences

All are SIL Open Font License 1.1, have full Arabic, and are bundled offline. Licence text: [openfontlicense.org](https://openfontlicense.org).

| Font | Designers | Axes | Used in | Source |
|---|---|---|---|---|
| Reem Kufi | Khaled Hosny (Arabic), Santiago Orozco (Latin) | wght 400–700 | Rawshan display | [googlefonts/reem-kufi](https://github.com/googlefonts/reem-kufi) |
| Readex Pro | Thomas Jockin, Nadine Chahine and others | wght 160–700, HEXP 0–100 | Rawshan text | [googlefonts/readexpro](https://github.com/googlefonts/readexpro) |
| Aref Ruqaa | Abdullah Aref, Khaled Hosny (per Google Fonts metadata) | static 400 and 700 | Ebru display | [aliftype/aref-ruqaa](https://github.com/aliftype/aref-ruqaa) |
| Alexandria | Mohamed Gaber, Julieta Ulanovsky | wght 100–900 | Ebru text | [googlefonts/Alexandria](https://github.com/googlefonts/Alexandria) |

Reem Kufi and Readex Pro are already the app's fonts, so Rawshan needs no new font files.

## 9. Which reference drove each choice

### Rawshan

| Choice | Driven by |
|---|---|
| The whole screen is a wall lit through a lattice; few words | Agha's *Intersections*; Sunlitt; Bears Gratitude (art first) |
| A star-and-cross lattice with panel rails, Hijazi in name and material | Historic Jeddah (UNESCO); Angawi's mangour screens; Broug's proportions |
| The prayer is a star-shaped opening that irises open on Prayed | Institut du Monde Arabe's diaphragms; Kaplan's contact angle |
| The light's angle, length and warmth follow the real sun; at the end card it turns to Asr's longer, warmer light | Al Bahr Towers; Sunlitt; Tide Guide |
| Ambient: a swaying palm frond's shadow, drifting motes, a slow breath in the light | Louvre Abu Dhabi's layered light; Moonlitt's "breathing" |
| Ambient settles after 25 seconds idle and pauses off-screen | HIG Motion; Tiimo ("guide attention rather than demand it") |
| The habit arrives as the lattice panel slides one cell | Angawi's hinged screens; Holesinsky's card hand-off |
| Life-habit moment: 28 dots ring the rosette, today's glints, one true fact | (Not Boring) Habits' physical completion, held to one fact by Gentler Streak |
| Dark mode is a lantern: amber light, dark wall, dark ink on the lit opening | Noor Riyadh; [the Blue Qur'an](https://www.metmuseum.org/art/collection/search/454662), gold on deep blue |
| Prayer name gains weight on press | Atrissi's variable wordmark |
| Chamfered slab buttons, a carved-wood colour, a brighter press, no ripple | uixNinja's light-built press; Not Boring Camera's material controls |

### Ebru

| Choice | Driven by |
|---|---|
| The screen is a marbling bath; the newest drop is always a calm circle that holds the words | UNESCO ebru; Jaffer's drop map |
| Prayed: the pigment button falls into the bath, and the drop pushes the day's rings outward under "الحمد لله" | Jaffer and Lu et al.; Holesinsky's hand-off (one motion, not two screens) |
| Every act adds a ring; the day accumulates as rings on water | Lu et al. (the day as an event list); Tide Guide (a day as one graphic) |
| Life-habit moment: eight stylus strokes pull the rings into a flower | Okyay and Düzgünman's flowered ebru; (Not Boring) Habits |
| Touch the water and it stirs | Garip Ay's live performance; [Bloom](https://apps.apple.com/us/app/-/id292792586) by Brian Eno and Peter Chilvers, ambient that answers touch |
| Ambient: slow vortices at the screen edges, the calm drop's edge breathing | Domain-warp and swirl (Quilez); Moonlitt; Gleb Kuznetsov's procedural screens |
| Pigment buttons that wobble, squash on press and spring back | Mik Skuza's Jelly Switch; Kowalski's press scale; WWDC23 springs |
| Bold pigments with one colour per prayer, and no colour that reads as alarm | Barutçugil; Headspace 2024 ([It's Nice That](https://itsnicethat.com/articles/italic-studio-headspace-graphic-design-project-250424)), bright against "the dreary sea of blues and greys" |
| Aref Ruqaa for names and times: Ruqaa is the everyday Ottoman hand, kin to ebru | Khatt Foundation pairing; Morcos Key's equal scripts |
| Widget art is the same marbling, painted once per state | Gleb Kuznetsov's Natural Phone widget |
