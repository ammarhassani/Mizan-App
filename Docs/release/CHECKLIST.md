# Release checklist

Tick each line before submitting. Items marked (Mac) wait for Part B of plan 06.

## 1. Store paperwork

- [ ] App Store privacy label: "Data Not Collected".
- [ ] Play Data safety form: no data collected, none shared. Cloud backup is encrypted-only; a phone with no screen lock gets no cloud backup (`Docs/app/DATA_SAFETY.md`).
- [ ] Play exact alarms: the app uses `SCHEDULE_EXACT_ALARM` with the user grant and an inexact fallback, not `USE_EXACT_ALARM`. Play limits `USE_EXACT_ALARM` to alarm-clock and calendar apps. Re-check the policy before submitting (`Docs/release/play-exact-alarm.md`).
- [ ] The Time Sensitive Notifications entitlement is in the provisioning profile (Mac).
- [ ] `ios/Runner/PrivacyInfo.xcprivacy` is in the Runner target (Mac, Task 14). It declares:
  - tracking: false, no tracking domains, no collected data types;
  - UserDefaults `1C8F.1`: home_widget reads and writes the app-group defaults;
  - File timestamp `C617.1`: the app copies, renames and checks its own database and backup files in its container (dart:io `File.copy`, `exists`, `rename`; sqlite file size). Those calls reach `stat`/`fstat`, and only inside the app container;
  - not declared: system boot time (the app uses only Dart `Timer` and `DateTime.now`, no `systemUptime`/`mach_absolute_time` calls of its own) and disk space (nothing asks for free space). Plugins ship their own manifests. Re-check if app code ever adds these.
- [ ] Age rating, and the store listing in English and Arabic.
- [ ] Icon and splash (Claude Design).

## 2. Reviews

- [ ] Scholar review of every `"x-review": "scholar"` content item (`assets/content/`), and of the keys `stateHadith`, `stateHope`, `stateQuranNote`, `stateFourDays`, `stateExcusedNote`, `stateFastOptional`, and the muhasabah copy.
- [ ] The open questions in `Docs/fiqh/2026-12-14-decisions.md`.
- [ ] Native-Arabic review of every `"x-review": "native-arabic"` key.
- [ ] Every row of `Docs/release/hadith-check.md` verified (binbaz.org.sa, binothaimeen.net, alifta.gov.sa, or the printed collection). Regenerate with `dart run tool/hadith_refs.dart` after any content change.
- [ ] Adhan register `Docs/release/adhan-audio.md`: a sound ships only once it is cleared. Today none is cleared, so the system sound ships.

## 3. Builds

- [ ] Android release AAB: `flutter build appbundle --release`, signed with the owner's keystore. Copy `android/key.properties.example` to `android/key.properties` and fill it in. Never commit the keystore or the file. Without it the build signs with the debug key and prints a Gradle warning; that AAB must not be uploaded.
- [ ] iOS archive (Mac).
- [ ] Version numbers: `pubspec.yaml` `version:` (now 1.0.0+1); the build number rises on every upload.

## 4. Device sign-off

All current:

- [ ] `Docs/app/REVIEW.md`
- [ ] `Docs/app/RELIABILITY.md`
- [ ] `Docs/app/DATA_SAFETY.md`
- [ ] `Docs/app/ACCESSIBILITY.md`
- [ ] `Docs/app/PERFORMANCE.md` (cold start 2096 ms on the emulator; measure on a real device)

## 5. Red-line read-through

- [ ] Each screen and each widget read against spec §9 (`Docs/superpowers/specs/2026-12-14-mizan-reboot-design.md`) and the eleven red lines in `CLAUDE.md`.
