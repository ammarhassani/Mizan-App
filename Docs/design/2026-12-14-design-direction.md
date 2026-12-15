# Mizan design direction: Clay and Sky (الطين والسماء)

Status: proposal for the prototype, 2026-12-14. Plan 04's design system will be built from it once the owner accepts it.

> **Note (2026-12-15):** Clay and Sky is the current look, not a permanent one. The owner has said Claude Design may fully overhaul the design after the engine and wiring are finished. Everything visual lives in `lib/design/`, so it can be replaced as a whole. The behaviour rules hold whatever the look: prayer first, no Material, the red lines, RTL and tokens only.

The previous prototype looked like a stock Material 3 app: pill buttons, the default slider, Material icons and floating rounded cards. This direction replaces all of that. Every choice below comes from a named designer's or maker's work, listed in the references.

## The idea in one paragraph

The screen is a sun-dried plaster wall, as in Najdi buildings. A prayer is an **opening cut in the wall**: through it you see the live sky at that moment. Everything else is **written on the wall**, below the opening. Prayer never shares the opening, so "nothing ranks above prayer" becomes something you can see. The day itself is drawn as **the sun's path**, because prayer times *are* sun positions (Fajr and Isha are sun depressions, Dhuhr is the zenith, Asr is a shadow length, Maghrib is sunset).

## References and what each one gave us

| # | Reference | Maker, recognition | What we took | Where it shows |
|---|---|---|---|---|
| 1 | [Tide Guide](https://apps.apple.com/us/app/tide-guide-charts-tables/id1406371071) | Condor Digital. Apple Design Award 2026, Visuals and Graphics winner ([ADA 2026](https://developer.apple.com/design/awards/)) | A daily cycle drawn as one continuous curve with "now" riding on it, and a palette that matches the sky through the day | Day view: the sun's altitude curve with prayers as points on it. The sky colours inside openings |
| 2 | [Sunlitt](https://apps.apple.com/us/app/sunlitt-sun-tracker-seeker/id1628751457) and [Moonlitt](https://apps.apple.com/us/app/moonlitt-moon-phase-tracker/id6444718902) | Flipping Hues (Italy). ADA 2024 finalist; ADA 2026 Interaction winner | The sun's path as an arc you can drag, and solar events listed as plain times | The time scrubber is the sun moving along an arc, not a slider |
| 3 | [grug](https://apps.apple.com/us/app/grug/id6751649802) | Ocho (Netherlands). ADA 2026 Delight and Fun winner | One thought per screen, no chrome, hand-drawn marks, a solid field instead of decoration | The Now screen shows one thing, set large, with no card frame, no icon set and no pills |
| 4 | [Katha Room](https://apps.apple.com/us/app/bedtime-audio-tales-for-kids/id6463834306) | Parjanya Creative (India). ADA 2026 Social Impact finalist | The whole UI drawn from a native art form (Gond painting) instead of a generic kit | The UI's material is Najdi architecture, not a component library |
| 5 | [Structured](https://apps.apple.com/us/app/structured-daily-planner-todo/id1499198946) | unorderly (Germany). ADA 2026 Inclusivity finalist | A day that is easy to scan; kinds told apart at a glance | Each kind has its own **shape**, so colour is never the only cue |
| 6 | [Gentler Streak](https://apps.apple.com/us/app/gentler-streak-workout-tracker/id1576857102) | Gentler Stories (Slovenia). ADA 2024 Social Impact winner, Editors' Choice | Kind language, rest treated as normal, no shame | Copy tone; missed items stay quiet |
| 7 | [Saudi Design Festival identity](https://www.dandad.org/work/d-ad-awards-archive/saudi-design-festival-visual-identity) | D&AD 2023 Graphite Pencil, Typography (credited on D&AD to Tarek Atrissi Design) | Arabic letterforms built from geometric calligraphy shapes, set tall and large as the main visual | Prayer names in a geometric Kufi, set as the hero of the screen |
| 8 | [Saudi Now bilingual wordmark](https://www.creativebloq.com/design/branding/saudi-now-has-the-best-bilingual-logo-ive-seen) | Creative Bloq review | Arabic and Latin with equal weight on one baseline | In English, prayer names stay large in Arabic, with the English name beside them, not under them as a caption |
| 9 | [Diriyah, "City of Earth"](https://strapi.wasmenia.com/uploads/Diriyah_Brand_Guidelines_e66b973fc5.pdf) and At-Turaif (UNESCO World Heritage) | Diriyah Company brand guidelines; Najdi vernacular architecture | An identity grown from earth: mud plaster, triangular wall openings, crenellations (shurafat), palm-trunk beams, understated tone | Wall colours, the shape of the prayer opening, kind marks, edges |
| 10 | Al-Sadu weaving (UNESCO intangible heritage, 2020) | Bedouin women weavers | Diamond "eyes" and woven bands | The intake mark (a diamond) and the thin band dividers |
| 11 | Ibn al-Shatir's sundial (Umayyad Mosque, 1371) and the sine quadrant (rub' al-mujayyab) | The muwaqqit (mosque timekeeper) tradition | Prayer times engraved as lines on an instrument | The day curve is drawn as an engraved line, with prayer ticks cut into it |

What we deliberately did **not** take: most Behance and Dribbble "prayer app" shots, which reuse mosque silhouettes, crescents and green-and-gold. None of those clichés appear.

## Colour

Two walls (light, dark) and one accent. The sky colours already in the prototype (`sky.dart`) appear **only inside prayer openings and in the day curve**, never as the screen's background.

| Token | Light (day wall) | Dark (night wall) | Use |
|---|---|---|---|
| `wall` | `#E3D2B4` sunlit mud plaster | `#1F1914` plaster at night | Screen background |
| `wallShade` | `#CDB48E` | `#2E251C` | Carved recesses, pressed state, panels |
| `ink` | `#2B2016` palm-wood brown | `#EEDFC6` lamp-lit plaster | Text, marks |
| `inkSoft` | `#5E4C39` | `#B3A189` | Secondary text |
| `accent` | `#2F3C86` Asiri/Sadu indigo | `#4B5BB5` | One primary action at a time; the focus ring by day (at night the ring is `ink`, because the accent is under 3:1 on the night wall) |
| `onAccent` | `#F3E9D8` | `#EEDFC6` | Text on accent |

Contrast (WCAG): ink on wall 10.7 and 13.3; inkSoft on wall 5.5 and 6.9; accent on wall 6.7 and 2.9; onAccent on accent 8.3 and 4.6. All text passes AA. At night the accent face alone is under 3:1 on the wall, so every slab, the accent one included, carries an `inkSoft` outline, which is 6.9 against the night wall.

There is no red anywhere (red line 6). Kinds are not colour-coded; they differ by shape.

## Type

- **Display: Reem Kufi** (Khaled Hosny / Aliftype, OFL; its Latin is based on Josefin Sans). Used for prayer names and the one item title on the Now screen. It is a geometric Fatimid-style Kufi, close to the Saudi Design Festival's geometric letterforms (ref 7).
- **Text: Readex Pro** (OFL; Arabic and Latin designed together). Used for all other text. Times use tabular figures.
- Scale, from the classical progression in *The Elements of Typographic Style*: 14 / 16 / 18 / 24 / 36 / 48 / 72.
  - 72: prayer name.
  - 48: the item title on Now.
  - 24: the prayer's English name beside the Arabic.
  - 18: body.
  - 16: secondary lines.
  - 14: the status line and the scrubber.
- Typography rules:
  - Sentence case everywhere.
  - No all-caps labels.
  - No middle-dot chains: "Work · paused for Dhuhr" becomes two plain lines.

## Shapes and marks (no icon font)

All marks are drawn with `CustomPainter`, as if cut into the plaster, with a 1 px inner shadow on the light side.

| Kind | Mark | Source |
|---|---|---|
| Prayer | Najdi opening: a tall rectangle topped by a stepped triangle | At-Turaif windows and doorways (ref 9) |
| Work and other commitments | A horizontal palm-trunk beam with two pegs | Najdi roof beams (ref 9) |
| Intake | Sadu diamond "eye" | Al-Sadu (ref 10) |
| Habit | Palm frond: three stacked chevrons | Najdi palm |
| Task | Triangle pennant | Najdi wall vents (ref 9) |
| Done | A carved tick | |
| Back | A small triangle pointing to the reading start | |

Other shapes:
- **Edges:** a panel that needs an edge gets the crenellated shurafat line (a row of small stepped triangles) along its top, never a drop shadow.
- **Radius:** 4 px at most, as on hand-cut plaster. No pills.

## Screens

### Now

```
┌──────────────────────────────┐
│ 12:00                    ◇   │  time, plus the design-knobs mark (prototype only)
│ At work until 16:00          │  status, plain text, no pill
│ Paused for Dhuhr             │
│                              │
│     ┌────────▲───────┐       │  the prayer opening: live sky inside
│     │                │       │
│     │     الظهر       │  Dhuhr │  Arabic 72 in the opening, English 24 beside it
│     │                │       │
│     └────────────────┘       │
│     Open until 14:47         │  on the wall
│                              │
│     [ Prayed ]               │  carved slab; swiping up on the wall also works
│ ─ ─ ─ Sadu band ─ ─ ─ ─ ─    │
│ Then: Metformin at 20:00     │  the "then" line, one fact
│ Today's list, 4 left         │
│ See the whole day            │
│ ───────────☼────────────     │  sun on its arc: the scrubber (prototype only)
└──────────────────────────────┘
```

Non-prayer items:
- Any non-prayer item is written on the wall in the same place: the kind mark, the title in Reem Kufi 48, then details, then actions as carved slabs.
- A critical intake shows Taken as the accent slab, and Skipped and Not sure as two equal plain slabs.
- When a critical dose falls due while a prayer is still open, it is written **beneath** the opening. It is never hidden behind the prayer, and it never replaces it.

### Day

- **Top band:** the sun's curve across the screen width, from Fajr to the next Fajr, drawn as an engraved line.
  - The sky colour fills below the curve and changes along the day.
  - Prayers are ticks on the curve, each with its name.
  - "Now" is the sun disc.
  - Tapping a tick scrolls the list.
- **List:** grouped by **period between two prayers** (Fajr to sunrise, sunrise to Dhuhr, …).
  - Each group lists its items and commitments in time order. A commitment that a prayer breaks shows as two pieces with the prayer between them.
  - The night is one group, so it no longer takes a screen-length of empty minutes.

### Today's list

A recessed panel (`wallShade`) with a shurafat edge on top. Each row has the kind mark, the title, and a carved tick when done. Water-style amounts read "1.25 of 3 L".

### Prototype controls

- **Scrubber:** the sun disc on an arc, drawn with `CustomPainter` and `GestureDetector`.
- **Knobs panel:** a plaster sheet with carved segmented choices and the same arc-style slider.
- Neither uses a Material widget.

## Motion

There is one orchestrated moment. When a prayer is marked prayed, the sky in the opening brightens for a beat, the opening closes as plaster fills it from the bottom, and the next item is written onto the wall. With Reduce Motion on, this is a plain crossfade. There is no other ambient motion apart from the sky's slow change, which follows real time.

## Banned

- **Material components:**
  - Buttons: ElevatedButton, FilledButton, OutlinedButton, TextButton, IconButton.
  - Controls: Slider, Switch, Chip, SegmentedButton.
  - Containers: Card, AppBar, ListTile.
  - Bottom sheets with a drag handle.
- **Material effects:** ink ripples (InkWell, InkResponse, splash), tonal elevation and drop shadows.
- **Material visuals:** the `Icons.*` font and the Roboto typeface.
- **Plumbing:** `MaterialApp` may stay as invisible plumbing (localisations), with splashes turned off.
- **Clichés:** mosque silhouettes, crescents, green-and-gold, gradients used as decoration.
