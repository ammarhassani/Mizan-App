# Android reliability

Reminders on Android can be held back in two ways: the phone's battery saver pauses the app, or exact alarms are not allowed. Mizan handles both without asking for a new permission.

- **Exact alarms not allowed:** Notifications shows one notice with "Allow exact alarms" (R31). Until then every reminder is scheduled inexact and still arrives, usually a few minutes off (drill 3: 32 s late, inside a 3 min 12 s window). Doze and the app standby buckets can defer an inexact alarm further on an idle phone.
- **Battery saver:** Notifications → "Reminders not arriving?" (Android only) opens plain steps for the phone's maker and one slab, "Open battery settings".
  - The maker comes from `Build.MANUFACTURER` over the `mizan/platform` channel (`MainActivity.kt`, `PlatformService`).
  - Copy groups: Samsung; Xiaomi, Redmi and POCO; Huawei and Honor; OnePlus, OPPO and realme; vivo; every other phone (generic).
  - The slab opens the system list `ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS`, else Mizan's app info (`ACTION_APPLICATION_DETAILS_SETTINGS`). If neither opens, one quiet line says where the setting is.
  - Mizan never declares `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` (Play policy) and never asks in a dialog.

## Device drills

Run on 2026-12-18, on the `mizan_pixel` emulator (`emulator-5554`, Android API 37, Google APIs image, manufacturer `google`), from Git Bash with `MSYS_NO_PATHCONV=1`. `adb` is `%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe`.

### Setup

- Data comes from a throwaway seeding test (never committed). It writes a database with:
  - Riyadh (Umm al-Qura), language en, onboarding done, adhan on for all five prayers;
  - a critical intake "Metformin" at a fixed time a few minutes ahead, name hidden (the default);
  - an anytime habit "Stretch".
  - The location is either a chosen city (`cityLabel: Riyadh`) or the device's (`cityLabel: null`).
- The seed goes in with the app stopped:
  ```
  adb push seed.sqlite /data/local/tmp/seed.sqlite
  adb shell am force-stop com.mizanapp.app
  adb shell "run-as com.mizanapp.app sh -c 'mkdir -p files; rm -f files/mizan.sqlite-wal files/mizan.sqlite-shm; cat /data/local/tmp/seed.sqlite > files/mizan.sqlite'"
  adb shell monkey -p com.mizanapp.app -c android.intent.category.LAUNCHER 1
  ```
- Debug build for drills 1 to 3:
  ```
  flutter build apk --debug
  adb install -r build/app/outputs/flutter-apk/app-debug.apk
  adb shell pm grant com.mizanapp.app android.permission.POST_NOTIFICATIONS
  adb shell appops set com.mizanapp.app SCHEDULE_EXACT_ALARM allow
  ```
  Android 14 and later deny exact alarms to a fresh install, so drill 1 grants them first and drill 3 takes them away.
- The Today and Next prayer widgets were pinned through the launcher (long-press the home screen, Widgets, search "mizan").

### 1. Reboot: PASS

Dose seeded for 11:51 (Asia/Riyadh); the app was opened once, so it scheduled, then the phone rebooted at 11:46.

```
adb shell dumpsys alarm | grep -A3 "origWhen 1797583860000"     # before the reboot
  RTC_WAKEUP #8: Alarm{f86ba36 type 0 origWhen 1797583860000 whenElapsed 3085069 com.mizanapp.app}
    type=RTC_WAKEUP origWhen=2026-12-18 11:51:00.000 window=0 exactAllowReason=permission

adb reboot          # 11:46:02; sys.boot_completed=1 at 11:46:28; the app was not opened again
adb shell dumpsys alarm | grep -A1 "com.mizanapp.app}"          # 11:46:51, re-armed by the boot receiver
  RTC_WAKEUP #11: Alarm{f2434e9 type 0 origWhen 1797583860000 whenElapsed 291377 com.mizanapp.app}
    tag=*walarm*:com.mizanapp.app/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
    type=RTC_WAKEUP origWhen=2026-12-18 11:51:00.000 window=0 exactAllowReason=permission

adb shell dumpsys notification --noredact                        # 11:52:01
  NotificationRecord(... pkg=com.mizanapp.app ... id=1687524826 ... Notification(channel=critical ... actions=2 vis=PRIVATE))
    when=1797583860019/1797583860019
    android.title=String (Reminder)
    android.text=String (Time for your reminder.)
    mCreationTimeMs=1797583860032
adb shell dumpsys notification --noredact | grep -ci metformin
  0
```

- **On time:** posted at 11:51:00.032, 32 ms after the dose time.
- **Lock screen:** the whole unredacted record says "Reminder" and "Time for your reminder.", with Taken and Skipped. No public version is needed, because the private text itself has no name. "Metformin" appears nowhere in the dump.

### 2. Time zone: PASS (chosen city); device location: re-run owed

**Chosen city (Riyadh).** The app was open; the zone changed under it, then the app was reopened.

```
adb shell settings put global auto_time_zone 0
adb shell service call alarm 3 s16 Asia/Dubai
  Result: Parcel(00000000 '....')
adb shell date; adb shell getprop persist.sys.timezone
  Fri Dec 18 12:52:48 +04 2026
  Asia/Dubai
adb shell input keyevent KEYCODE_HOME; adb shell monkey -p com.mizanapp.app -c android.intent.category.LAUNCHER 1
```

- The app's alarms (every `origWhen` owned by `com.mizanapp.app`, sorted) were the same 19 instants before and after, from `1797585000000` to `1797756660000`.
- The widget snapshot's prayer was the same: `"prayer":{"name":"Asr","at":1797594480000,"when":"14:48"}`.
- The app's status line still read Riyadh time ("11:53") while the phone showed 12:53 +04.

**Device location.** Seeded with `cityLabel: null`, location permission granted, in Riyadh, then moved to Dubai and the app reopened.

```
adb shell pm grant com.mizanapp.app android.permission.ACCESS_COARSE_LOCATION
adb emu geo fix 46.6753 24.7136          # Riyadh; then seed, launch
  RIYADH snap: "prayer":{"name":"Asr","at":1797594480000,"when":"14:48"}
  Next prayer widget: "Asr 2:52:39" at 11:55 (+03)

adb emu geo fix 55.2708 25.2048          # Dubai
adb shell service call alarm 3 s16 Asia/Dubai
adb shell input keyevent KEYCODE_HOME; adb shell monkey -p com.mizanapp.app -c android.intent.category.LAUNCHER 1
```

- **`adb emu geo fix` did not reach the location providers on this image.** It answers `OK`, but `dumpsys location` kept the image's default fix (`gps 37.421998,-122.084000`). On the reopen, the app followed that fix. The snapshot became `"prayer":{"name":"Fajr","at":1797601260000,"when":"17:41"}` (Mountain View's Fajr in Dubai time), and every alarm moved. So the follow works, but this was not yet Dubai.
- **Dubai through a test provider:**
  ```
  adb shell appops set com.android.shell android:mock_location allow
  adb shell cmd location providers add-test-provider gps          # and network
  adb shell cmd location providers set-test-provider-enabled gps true
  adb shell cmd location providers set-test-provider-location gps --location 25.2048,55.2708
    last location=Location[fused 25.204800,55.270800 hAcc=100.0 ... mock]
  adb shell input keyevent KEYCODE_HOME; adb shell monkey -p com.mizanapp.app -c android.intent.category.LAUNCHER 1
    DUBAI snap: "prayer":{"name":"Asr","at":1797592380000,"when":"15:13"}
    Next prayer widget: "Asr 2:14:52" at 12:58 (+04)
  ```
  - The prayer times follow the new place: Asr is 35 minutes earlier in absolute time, 15:13 in Dubai.
  - The notifications were replanned: the alarm set changed (`1797592380000`, `1797600780000`, … replaced the Riyadh instants), and the critical dose at its fixed 16:55 moved to Dubai's 16:55 (`1797598500000`).
  - The widgets were republished and redrawn.
- **Finding (not changed in this task).** On the first reopen with device location, Google Play services showed its "Location Accuracy" dialog over the app ("For a better experience, your device will need to use Location Accuracy … No thanks / Turn on"). geolocator's settings check raises it during the resume refresh, which runs without a user action. It is not a permission prompt, but it is a system dialog nobody asked for. I tapped "Turn on" to go on.
- **Since then (plan 06 ruling R11, Task 11):** the resume refresh no longer asks for a fresh fix. It reads only the last known position, and with none it keeps the saved place, so the dialog has no cause to appear. The device-location half above ran on the old code: **re-run owed**, on a real phone (see "Still to do on real phones").

### 3. Exact alarms denied: PASS

```
adb shell appops set com.mizanapp.app SCHEDULE_EXACT_ALARM deny
adb shell appops get com.mizanapp.app SCHEDULE_EXACT_ALARM
  SCHEDULE_EXACT_ALARM: deny
adb shell pidof com.mizanapp.app          # 4395 before, nothing after: Android stops the app
```

Then a dose was seeded for 12:03 and the app was opened.

```
run-as com.mizanapp.app cat shared_prefs/scheduled_notifications.xml
  "scheduleMode":"inexactAllowWhileIdle"  "scheduledDateTime":"2026-12-18T12:03:00"
  (every entry inexactAllowWhileIdle)
adb shell dumpsys alarm | grep -A3 "origWhen 1797584580000"
  RTC_WAKEUP #7: Alarm{ee80d21 type 0 origWhen 1797584580000 whenElapsed 1011377 com.mizanapp.app}
    type=RTC_WAKEUP origWhen=2026-12-18 12:03:00.000 window=+3m12s461ms
```

- **The notice (R31):** Menu → Settings → Notifications, read with `uiautomator dump`, shows "Adhan and critical reminders can arrive a few minutes off until exact alarms are allowed." and "Allow exact alarms". It ends with the new "Reminders not arriving?" row.
- **The guidance:**
  - The maker is `google`, so the generic steps show: "Open battery settings below." / "Show all apps, then find Mizan." / "Choose Don't optimize, or Unrestricted."
  - "Open battery settings" opened the system list: `topResumedActivity=ActivityRecord{… com.android.settings/.spa.SpaActivity}`, titled "App battery usage", with "All apps".
- **Delivery:**
  ```
  adb shell dumpsys notification --noredact                    # 12:03:38
    NotificationRecord(... id=1687524826 ... channel=critical ... actions=2 vis=PRIVATE)
      when=1797584612507
      android.title=String (Reminder)
      android.text=String (Time for your reminder.)
  ```
  The inexact fallback delivered the dose at 12:03:32, inside its window. "Metformin" appears 0 times.

### 4. Release build (Review Focus 5): PASS, no keep rules needed

```
flutter build apk --release
  √ Built build\app\outputs\flutter-apk\app-release.apk (59.9MB)
```

- R8 is on: Flutter's Gradle plugin sets `isMinifyEnabled = true` for release. There is no `key.properties`, so `build.gradle.kts` signs with the debug key. That is why `install -r` could upgrade the debug install in place and keep its data and pinned widgets. Real signing is Task 12.
- `run-as` needs a debuggable app, so the dose was seeded on the debug build (for 12:14), and then the release build went over it:
  ```
  adb install -r build/app/outputs/flutter-apk/app-release.apk
    Success
  adb shell dumpsys package com.mizanapp.app | grep pkgFlags
    pkgFlags=[ HAS_CODE ALLOW_CLEAR_USER_DATA ALLOW_BACKUP KILL_AFTER_RESTORE ]      # no DEBUGGABLE
  adb shell appops set com.mizanapp.app SCHEDULE_EXACT_ALARM allow
  adb logcat -c; adb shell monkey -p com.mizanapp.app -c android.intent.category.LAUNCHER 1
    type=RTC_WAKEUP origWhen=2026-12-18 12:14:00.000 window=0 exactAllowReason=permission
  ```

**Drill 1 again, on the release build:**

```
adb reboot                                   # 12:07:42; booted 12:08:01
adb shell dumpsys alarm | grep -A3 "origWhen 1797585240000"     # 12:08:08
  RTC_WAKEUP #15: Alarm{33ba8a9 type 0 origWhen 1797585240000 whenElapsed 373306 com.mizanapp.app}
    tag=*walarm*:com.mizanapp.app/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver
    type=RTC_WAKEUP origWhen=2026-12-18 12:14:00.000 window=0 exactAllowReason=permission
  RTC #14: Alarm{65e5e2 type 1 origWhen 1797585240000 ... com.mizanapp.app}
    tag=*alarm*:android.appwidget.action.APPWIDGET_UPDATE                  # the widgets' boundary alarms, re-armed too
adb logcat -d | grep -E "FATAL|AndroidRuntime: (java|Caused|Process)"
  (nothing)
adb shell dumpsys notification --noredact                        # 12:15:03
  NotificationRecord(... id=1687524826 ... channel=critical ... actions=2 vis=PRIVATE)
    when=1797585240016/1797585240016
    [0] "Taken" ...  [1] "Skipped" ...
    android.title=String (Reminder)
    android.text=String (Time for your reminder.)
    mCreationTimeMs=1797585240021
adb shell dumpsys notification --noredact | grep -ci metformin
  0
```

- The boot receiver survived R8: the dose was re-armed after the reboot, and it posted at 12:14:00.021 with no name.
- The scheduled receiver survived R8 too. Its notification JSON goes through Gson, and Gson 2.12 brings its own consumer rules.

**One widget Done, on the release build.** The Today widget showed "Stretch / Done". I tapped Done.

```
adb logcat -c; adb shell input tap 914 530
  D WM-WorkerWrapper: Starting work for es.antonborri.home_widget.HomeWidgetBackgroundWorker
  I WM-WorkerWrapper: Worker result SUCCESS for Work [ ... tags={ es.antonborri.home_widget.HomeWidgetBackgroundWorker } ]
```

- The widget redrew as a dimmed "Stretch … Done", with no button.
- In the app, the whole day shows "Today's list, 0 of 1 left, Stretch". The tap reached `widgetCallback`, the log was written, and the widget was republished.

**The background replan (workmanager), on the release build.** The job's 3 h initial delay had not passed. A forced run is declined with "Delaying execution for dev.fluttercommunity.workmanager.BackgroundWorker because it is being executed before schedule", so I moved the clock past it:

```
adb shell settings put global auto_time 0
adb shell cmd alarm set-time <now + 3 h 5 min, in ms>
adb shell cmd jobscheduler run -f -n androidx.work.systemjobscheduler com.mizanapp.app 2
  D WM-WorkerWrapper: Starting work for dev.fluttercommunity.workmanager.BackgroundWorker
  I WM-WorkerWrapper: Worker result SUCCESS for Work [ id=7288f2c2-… tags={ dev.fluttercommunity.workmanager.BackgroundWorker } ]
adb shell settings put global auto_time 1                        # the clock went back to network time
```

After the run, the app's alarms started at Maghrib (`1797602880000`): `mizan.replan` had planned again from the moved clock.

**Keep rules:** none added, and `android/app/proguard-rules.pro` was not created. Flutter's Gradle plugin would add that file to the release build on its own if it existed. These components all keep their classes through their own consumer rules or the manifest:
- flutter_local_notifications' scheduled receiver and boot receiver (Gson's own rules);
- home_widget's receiver and worker (AndroidX WorkManager's own rules);
- workmanager's `BackgroundWorker`;
- the widget providers.

I checked the two library rule files in the Gradle cache: `gson-2.12.0.jar` ships `META-INF/proguard/gson.pro`, and the `proguard.txt` in `work-runtime-2.11.2.aar` keeps every `ListenableWorker` subclass and its constructors.

### 5. No network: PASS

```
%LOCALAPPDATA%\Android\Sdk\build-tools\37.0.0\aapt2.exe dump permissions build/app/outputs/flutter-apk/app-release.apk
  package: com.mizanapp.app
  uses-permission: name='android.permission.ACCESS_COARSE_LOCATION'
  uses-permission: name='android.permission.POST_NOTIFICATIONS'
  uses-permission: name='android.permission.SCHEDULE_EXACT_ALARM'
  uses-permission: name='android.permission.RECEIVE_BOOT_COMPLETED'
  uses-permission: name='android.permission.VIBRATE'
  uses-permission: name='android.permission.FOREGROUND_SERVICE'
  uses-permission: name='android.permission.FOREGROUND_SERVICE_SHORT_SERVICE'
  uses-permission: name='android.permission.WAKE_LOCK'
  uses-permission: name='android.permission.ACCESS_NETWORK_STATE'
  permission: com.mizanapp.app.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
  uses-permission: name='com.mizanapp.app.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
```

- No `android.permission.INTERNET` (red line 11). The debug APK has it, from `src/debug/AndroidManifest.xml`, for Flutter's tooling only.
- No `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`.
- `ACCESS_NETWORK_STATE`, `WAKE_LOCK` and `FOREGROUND_SERVICE*` come from AndroidX WorkManager. They allow no network access.

### Cleanup

```
adb shell rm -f /data/local/tmp/seed.sqlite /sdcard/ui.xml
adb shell settings put global auto_time_zone 1          # the zone was back on Asia/Riyadh
adb shell appops set com.android.shell android:mock_location deny; test providers removed
adb uninstall com.mizanapp.app                          # Success (it was not installed before)
adb emu kill                                            # OK: killing emulator, bye bye
```

Location Accuracy stays on in the emulator's Google settings, from drill 2.

## Still to do on real phones

- The maker-specific steps (Samsung, Xiaomi, Huawei, OnePlus, vivo) are written from those phones' public settings paths. This emulator can only show the generic group. Menu names differ between OS versions: check each group on a real phone of that maker, in en and ar.
- The Arabic copy carries `x-review: native-arabic` and waits for a native reader.
- Drill 2's device-location half, again, on the R11 code: move between two zones, reopen, and confirm the times follow and no Location Accuracy dialog appears.
