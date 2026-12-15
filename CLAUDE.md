# Mizan Project Guidelines for Claude

Mizan is a Flutter app (iOS + Android) in a Dart pub workspace: root app `mizan` plus pure-Dart `packages/engine` (`mizan_engine`).

Spec: Docs/superpowers/specs/2026-12-14-mizan-reboot-design.md

## Rules

- **Engine purity:** `packages/engine` is pure Dart. No Flutter imports, no platform channels, no I/O beyond what is injected.
- **No hardcoded colors.** Use only theme tokens: `context.tokens`, i.e. `Theme.of(context).extension<MizanTokens>()!` (defined in `lib/design/tokens.dart`).
- **RTL:** use `EdgeInsetsDirectional` / `AlignmentDirectional`; never left/right.
- **Strings:** all user-facing strings go through `AppLocalizations`.

## Design system

Clay and Sky (`Docs/design/2026-12-14-design-direction.md`), in `lib/design/`.

- **Tokens:** read them via `context.tokens` (`MizanTokens`, a `ThemeExtension`). Colours are defined only in `lib/design/tokens.dart`; `test/design/banned_test.dart` scans `lib/` for any other.
  - Palette per brightness (`tokens.palette(b)`): `wall`, `wallShade`, `ink`, `inkSoft`, `accent`, `onAccent`, `focus`, and `sky` stops per `SkyPeriod`. On `wallShade` use `ink` only.
  - `radius` (at most 4), `space(step)` (0 4 8 12 16 24 32 48 64), motion `quick`/`standard`/`slow`/`reward` (160/280/480/900 ms) through `tokens.motion(context, d)` (zero under reduce motion), curves `enter`/`exit`.
- **Type scale:** `label` 14, `secondary` 16, `body` 18, `title` 24, `display` 36, `hero` 48, `prayerName` 72. Display face Reem Kufi (prayer names and the one title on Now); text face Readex Pro. Build text styles with `Look.of(context)`.
- **Clay vocabulary** (`lib/design/clay/`): opening = prayer, beam = axiom, diamond = intake, frond = habit, pennant = task. `Mark` paints them; `Slab`/`Tap` are the only buttons; `Recess`, `ShurafatEdge`, `SaduBand`, `PrayerOpening`, `SunArc`; inputs `ClayField` (typed text) and `ClayWheel`/`ClockWheels` (values and clock times, never a Material picker). `Look` composes them: `slab`, `choices` (carved choices, sunk when chosen), `toggle`, `field`, `wheel`, `clock`, `link`. Push screens with `ClayRoute`.
- **Banned in `lib/`:** Material buttons (`*Button`), `Slider`, `Switch`, `Chip`, `SegmentedButton`, `Card`, `AppBar`, `ListTile`, `Scaffold`, `Material`, `showModalBottomSheet`/`BottomSheet`, `SnackBar`, dialogs, `Tooltip`, `CircularProgressIndicator`, `BottomNavigationBar`/`NavigationBar`, `InkWell`/`InkResponse`, `elevation`, `Icons.*`/`CupertinoIcons.*`/`Icon`. `MaterialApp` is plumbing only.

## Red lines (non-negotiable)

1. Nothing ranks above prayer.
2. No points, XP, currency, loot, random rewards or leaderboards anywhere.
3. No reward, unlock or score for worship; no "hasanat" counters; no claim a deed was accepted.
4. Game elements on habits only. No game elements on critical intake; no dose advice; item names off the lock screen by default for critical intake.
5. No "late" label inside a valid prayer window; no headline obligatory-prayer streak.
6. No shame copy, streak-loss threats, guilt pushes, or red "overdue".
7. Grace is never sold or gated.
8. Worship paths never exceed Sunnah ceilings; never auto-escalate.
9. No endless cards; anytime items never get their own cards; the Now queue always ends.
10. Excused states never ask a reason and never appear in summaries.
11. No data leaves the device.
