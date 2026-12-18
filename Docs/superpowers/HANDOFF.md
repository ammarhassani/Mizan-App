# Mizan Reboot — Build Handoff

## Current state (read this first)

- **Plans 01–05 are done**, on branch `reboot`.
- **Plan 06 Part A is done** (Tasks 1–12, on the Windows PC) and pushed after its final whole-branch review.
- **The prototype is retired:** git keeps it at the tag `prototype-final` (see the note under the table below).
- **Product analysis is done:** `Docs/product/2026-12-product-analysis.md`. The verdict is to layer the depth and keep the engine. The owner's decisions are in its §10.
- **Next: the Claude Design overhaul**, from the analysis's §7 (the designer brief).
- **After the design: plan 07, on the PC.** It builds the layered front door in the new design: the cuts, the "More" places, the new add flow and onboarding, and the defaults in §10.
- **Plan 06 Part B, on the Mac (Xcode):**
  - **Task 14** (the iOS platform pass) does not depend on the design. Run it any time; it also shows the iOS limits early (analysis §8, risk 9). Prepare the machine as in §1, then:
    ```bash
    git checkout reboot
    git pull
    claude "Read Docs/superpowers/HANDOFF.md, Docs/superpowers/plans/2026-12-15-mizan-06-widgets-platform-release.md and Docs/superpowers/plans/2026-12-15-mizan-06-rulings.md. Execute plan 06 Part B, Task 14 only (the iOS platform pass), with superpowers:subagent-driven-development, then stop for review. Task 13 waits for the redesign."
    ```
  - **Task 13** (iOS widgets) waits for the new design, so the widgets are drawn once. It gains a lock-screen widget that shows only the next prayer (analysis §10).

§2, §3 and the Executor instructions below are **historical**: they ran plans 01–03 and stopped for the prototype review. Do not follow them again.

---

This repository is being rebuilt from a SwiftUI iOS app into a Flutter app for iPhone and Android: a Muslim-first **life tracker** with prayer at the top of the day. Everything needed to build it is in this repo.

| Document | Path |
|---|---|
| Design (approved) | `Docs/superpowers/specs/2026-12-14-mizan-reboot-design.md` |
| Research behind the design | `reports/Habit app retention psychology.md` (notes in `research_notes/`) |
| Plan roadmap | `Docs/superpowers/plans/2026-12-14-mizan-00-roadmap.md` |
| Plan 01 — Foundation & Engine | `Docs/superpowers/plans/2026-12-14-mizan-01-foundation-engine.md` |
| Plan 02 — Data Layer & Services | `Docs/superpowers/plans/2026-12-14-mizan-02-data-services.md` |
| Plan 03 — Visual Prototype (ends at a stop for the owner) | `Docs/superpowers/plans/2026-12-14-mizan-03-visual-prototype.md` |

The prototype plan 03 built was retired in plan 06 Task 11: it is no longer in the repository or the workspace, and there is nothing of it to run or test. Git keeps it at the tag `prototype-final`. Its review, screenshots and chosen tokens stay in `Docs/prototype/`.

---

## 1. Prepare the build machine (owner)

1. **macOS with Xcode 26.1 or newer**, command-line tools selected (`xcode-select -p`), at least one iPhone simulator installed.
2. **Flutter 3.47.x stable** (Dart 3.13.x): `flutter --version`. If CocoaPods is requested during an iOS build, install it with `brew install cocoapods`.
3. **Android:** Android Studio or the SDK command-line tools, with `platform-tools` (so `adb` is on your PATH), an emulator image, and accepted licenses (`flutter doctor --android-licenses`).
4. `flutter doctor` shows no errors for iOS and Android.
5. **Claude Code** installed and signed in, with these plugins enabled: **superpowers** (provides `subagent-driven-development`, `executing-plans`, `test-driven-development`, `writing-plans`) and **frontend-design**.
6. Get the code:
   ```bash
   git clone https://github.com/ammarhassani/Mizan-App.git
   cd Mizan-App
   git checkout reboot
   ```

## 2. Run the build (owner) — historical, done

From the repository root:

```bash
claude "Read Docs/superpowers/HANDOFF.md and follow its Executor instructions."
```

The run is long. To avoid approving every file edit and test run, start Claude Code in a permission mode you're comfortable with (for example `claude --permission-mode acceptEdits "..."`, or turn on auto mode in `/config`).

It builds plans 01 → 02 → 03 and **stops** after plan 03 with a prototype for you to review.

## 3. After the stop (owner) — historical, done

1. Done: the review's answers are in `Docs/prototype/REVIEW.md` and the design knobs in `Docs/prototype/chosen-tokens.json`. The prototype itself is retired (see the note under the table).
2. Then continue with:
   ```bash
   claude "Read Docs/superpowers/HANDOFF.md. The prototype review is done: my answers are in Docs/prototype/REVIEW.md and my tokens in Docs/prototype/chosen-tokens.json. Use superpowers:writing-plans to write plan 04 (and plan 05) as scoped in the roadmap, then stop for my review of those plans."
   ```

---

## Executor instructions (for Claude) — historical: plans 01–03 only

These built plans 01–03. For the current work, follow "Current state" at the top.

1. Read the spec, the roadmap, and then each plan before executing it. The spec decides when a plan is unclear; if they conflict, stop and ask the owner instead of guessing.
2. Execute **plan 01**, then **plan 02**, then **plan 03**, each with **`superpowers:subagent-driven-development`** (fresh implementer per task, fresh reviewer per task, whole-branch review at the end of each plan). Use `superpowers:test-driven-development` inside tasks. Use `frontend-design:frontend-design` for every UI task in plan 03.
3. Work on branch `reboot`. Never commit to `main`; the only change to `main` is the `swift-final` tag in plan 01 Task 1. Do not merge anything.
4. Commit after every task, as each plan specifies. After each plan finishes and its final verification passes, push: `git push origin reboot --follow-tags`.
5. Verification is real: run the commands each step names and read the output before marking a step done. If a test cannot pass for an external reason (for example a package API differs from the plan), adapt the implementation, keep the plan's interface names and tests, and note the deviation in the commit message.
6. **Stop after plan 03 Task 6.** Report to the owner where `Docs/prototype/REVIEW.md` and the screenshots are. Do not write or start plan 04 until the owner says the review is done.
7. Red lines from spec §9 are absolute. If any task would break one, stop and ask.
