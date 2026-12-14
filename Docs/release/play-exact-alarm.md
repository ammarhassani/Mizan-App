# Play policy: exact alarms (decision)

Date read: 2026-12-14. Source: https://support.google.com/googleplay/android-developer/answer/13161072

## What the policy says

`USE_EXACT_ALARM` is for apps where precise timing is core functionality. The page's examples: "The app is an alarm or timer app." and "The app is a calendar app that shows event notifications." It warns against using it for "non-critical features that do not directly contribute to the app's main purpose." Apps that request it complete a Play Console declaration, are reviewed, and "those that do not meet the acceptable use case criteria will be disallowed from publishing on Google Play."
For other uses the page points to `SCHEDULE_EXACT_ALARM`, which "provides the same functionality but access must be granted by the user."

## Does Mizan qualify for USE_EXACT_ALARM?

Unclear, and the page names neither medicine-reminder nor prayer-time apps. Mizan is a life tracker, not an alarm, timer or calendar app, and a rejection blocks publishing. Not worth the risk.

## Decision

`SCHEDULE_EXACT_ALARM` with the user-grant flow (the stated default when unclear). Revisit `USE_EXACT_ALARM` only if Play review confirms a medicine-reminder app qualifies.

## In-app fallback

- `NotificationService.exactAlarmsAllowed()` is false when the user has not granted the permission. `reschedule` then schedules inexact (`inexactAllowWhileIdle`); nothing fails.
- Settings UI (plan 04) shows a plain notice (no guilt wording) that critical reminders may arrive a few minutes late, with a button calling `requestExactAlarms()` (opens the system grant screen).
