# Mizan Project Guidelines for Claude

Mizan is a Flutter app (iOS + Android) in a Dart pub workspace: root app `mizan` plus pure-Dart `packages/engine` (`mizan_engine`).

Spec: Docs/superpowers/specs/2026-12-14-mizan-reboot-design.md

## Rules

- **Engine purity:** `packages/engine` is pure Dart. No Flutter imports, no platform channels, no I/O beyond what is injected.
- **No hardcoded colors.** Use only theme tokens: `Theme.of(context).extension<MizanTokens>()` (defined in plan 04).
- **RTL:** use `EdgeInsetsDirectional` / `AlignmentDirectional`; never left/right.
- **Strings:** all user-facing strings go through `AppLocalizations`.

## Design system

Placeholder. Filled in by plan 04.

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
