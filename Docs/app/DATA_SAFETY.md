# Data safety

Mizan sends nothing anywhere (red line 11). The only ways the data leaves the phone are the phone's own backup, which the user controls, and a file the user exports and shares. On Android 12 and later the cloud backup is made only when it is end-to-end encrypted; on Android 7 to 11 it has no such gate (below). Spec §7.9 protects the data in three ways:

- the phone's own backup;
- the manual JSON export and import (Settings → Data);
- a database that survives a crash during an import or a failed migration.

## The phone's backup

The database is `<app support>/mizan.sqlite`. On Android that is `files/` (path_provider's `getApplicationSupportDirectory` is `Context.getFilesDir()`). On iOS it is `Library/Application Support`.

**Android Auto Backup.** `AndroidManifest.xml` points to two rule files with the same rules:
- `res/xml/backup_rules.xml` (`android:fullBackupContent`) covers Android 6 to 11;
- `res/xml/data_extraction_rules.xml` (`android:dataExtractionRules`) covers Android 12 and later, for both `cloud-backup` and `device-transfer`.

**Encrypted or not at all (Android 12 and later).** `<cloud-backup disableIfNoEncryptionCapabilities="true">`: the cloud copy is made only when it is end-to-end encrypted to the user's own account, which needs a screen lock (PIN, pattern or password).
- The cost: a phone with no screen lock gets no cloud backup of Mizan.
- Device-to-device transfer and the manual JSON export still work there.
- `fullBackupContent` (Android 6 to 11) has no such attribute. On those versions the cloud copy is made whether or not the phone has a lock.

| File | Backed up | Why |
|---|---|---|
| `files/mizan.sqlite`, `-journal` | yes | the user's data, and the rollback journal SQLite writes beside it during a write: a copy taken mid-write can still be rolled back |
| `files/mizan.sqlite-wal`, `-shm` | yes (if present) | never written today (no WAL mode), harmless if a later version turns it on |
| `files/mizan.sqlite.import-tmp` | no | an unfinished import; boot deletes it |
| `files/mizan.sqlite.pre-import` | no | the data from before an import, kept on this phone until delete all (P33) |
| `files/mizan.sqlite.bak-v*` | no | the copy made before a migration |
| `cache/` (the exports) | no | Android never backs up the cache; lint refuses an exclude for it, as it is outside every include |
| `shared_prefs/` (the widget snapshot, the pending notifications), `databases/` (WorkManager) | no | the app rebuilds them at its next start |

Once any file is included, Auto Backup leaves out everything else. The excludes repeat that for the files that matter. Rule paths take no wildcards, so `*.bak-v*` is listed as `mizan.sqlite.bak-v1`, the first copy a migration will make.

**Size.** Auto Backup stores at most 25 MB per app. Only the database counts here.
- Measured: the two-year dataset (60 items, 37,970 events) is a SQLite file of 8,454,144 bytes (8.45 MB). That leaves 16.55 MB under the 25 MB limit, 3.0 times the size. See Docs/app/PERFORMANCE.md.

**iOS.** iCloud device backup includes `Library/Application Support` and leaves out `Caches` and `tmp`, where the exports go. The user turns iCloud Backup on or off, and Apple encrypts it. No code is needed.

## An import that dies half-way

`BackupService.importJson` writes the backup into `mizan.sqlite.import-tmp` and checks it. Then it closes the database and makes two renames: the live file becomes `mizan.sqlite.pre-import`, and the temp file becomes `mizan.sqlite`. The next boot (`prepareDatabaseFile`) finishes the job wherever the app died. Pinned in `test/services/backup_service_test.dart`:

| The app died | The next boot |
|---|---|
| before the swap: a half-written temp file and its `-journal` | deletes both; the old data opens |
| between the renames: no `mizan.sqlite`, only `.pre-import` | puts `.pre-import` back; the old data opens |
| after the swap | the new data opens; `.pre-import` stays until delete all |

**Only the app's boot recovers (R12).** The background replan and a widget tap boot without screens. They give up, to run again later, while `.import-tmp` exists or `mizan.sqlite` is missing. That way they never delete an import's temp file, never put `.pre-import` back between the two renames, and never create an empty database that would stop the app's next boot from restoring `.pre-import`. A `.pre-import` next to a live file is normal after an import, and they run as usual. Pinned in `test/app/headless_test.dart`.

## A migration that fails

Before opening a file whose schema is older, boot copies it to `mizan.sqlite.bak-v<from>`. The migration then runs in one transaction (`MizanDatabase.migration`), so a migration that fails half-way leaves the file exactly as it was. The same transaction records the new `user_version`, so a crash after it commits cannot run the migration a second time (`test/data/database_test.dart`). PRAGMAs such as `foreign_keys` cannot change inside it. The launch shows `RecoveryScreen`, and its "Export raw data" shares a byte-for-byte copy of the file. Pinned in `test/ui/recovery_test.dart` (`failed migration keeps the data`) with a test-only version 2 whose migration alters a table and then throws.

## Backup drill

Run on 2026-12-18 on the `mizan_pixel` emulator (`emulator-5554`, Android API 37, Google APIs image), from Git Bash with `MSYS_NO_PATHCONV=1`. It used the debug build, because `run-as` needs it. The seed is the one from RELIABILITY.md: Riyadh, onboarding done, and the anytime habit "Stretch".

This is the run on the committed rules: the `-journal` include (R13) and `disableIfNoEncryptionCapabilities="true"` (R14).
- Two earlier runs, before R13 and R14, gave the same restore. The first of them also had a `cache/` exclude, which lint refused.
- Before each run, the local transport's copy was wiped with `bmgr wipe com.android.localtransport/.LocalTransport com.mizanapp.app`.
- The emulator has no screen lock, so its local transport reports no encryption by default. That is the R14 case.

```
flutter build apk --debug
adb install build/app/outputs/flutter-apk/app-debug.apk
# seed files/mizan.sqlite as in RELIABILITY.md, open the app: Now shows "Today's list, 1 left"
adb shell input keyevent KEYCODE_HOME
adb shell "run-as com.mizanapp.app sh -c 'for s in pre-import bak-v1 import-tmp; do echo sidecar > files/mizan.sqlite.$s; done'"
adb shell bmgr enable true
adb shell bmgr transport com.android.localtransport/.LocalTransport
adb shell bmgr backupnow com.mizanapp.app      # 1: no encryption
adb shell settings put secure backup_local_transport_parameters is_encrypted=true
adb shell bmgr backupnow com.mizanapp.app      # 2: end-to-end encrypted
adb uninstall com.mizanapp.app
adb install build/app/outputs/flutter-apk/app-debug.apk
adb shell bmgr list sets                       # 1 : Local disk image
adb shell "run-as com.mizanapp.app rm files/mizan.sqlite"
adb shell bmgr restore 1 com.mizanapp.app
```

**Before the backup**, `files/` held `mizan.sqlite` (49152 bytes, sha256 `4643f4e5…fa39e0`), the three 8-byte sidecars, `flutter_callback_cache.json` and `profileInstalled`. `shared_prefs/` held five files, among them `HomeWidgetPreferences.xml` and `scheduled_notifications.xml`.

**`bmgr backupnow` with no encryption (R14 at work):**
```
Package @pm@ with result: Success
Package com.mizanapp.app with result: Transport rejected package because it wasn't able to process it at the time
Backup finished with result: Success
```
With the cloud copy disabled, Mizan's backup is empty, and the local transport refuses an empty full backup. Before R14, the same steps stored 49664 bytes. `fake_encryption_flag=true` was tried first and gave the same rejection. In AOSP's LocalTransport it sets a separate test flag, not `FLAG_CLIENT_SIDE_ENCRYPTION_ENABLED`.

**`bmgr backupnow` once the transport reports end-to-end encryption (`is_encrypted=true`):**
```
Package @pm@ with result: Success
Package com.mizanapp.app with progress: 51712/49664
Package com.mizanapp.app with result: Success
Backup finished with result: Success
```
The size estimate, 49664 bytes, is the 49152-byte database and one archive header, so nothing else went in. With no write under way, no `-journal` existed to include.

**After the reinstall**, Android had already restored at install: `files/` held only `mizan.sqlite` with the same sha256, and `shared_prefs/` was empty. To check the explicit restore on its own, the file was deleted and restored again:
```
Scheduling restore: Local disk image
restoreStarting: 1 packages
onUpdate: 1 = com.mizanapp.app
restoreFinished: 0
done
```
`files/mizan.sqlite` was back, with sha256 `4643f4e5b4edd4645eb991f3831470199c768f141f208bf29c181f0f34fa39e0`, the same as before. The sidecars and `shared_prefs/` were not restored.

**The data is present: PASS.**
- The reinstalled app opened straight to Now, with no onboarding: Jumu'ah, "Open until 14:48", "Today's list, 1 left".
- "See the whole day" showed Riyadh's prayer times and "Today's list", "1 of 1 left", "Stretch".

Notes:
- `bmgr backupnow` answered "Backup is not allowed" while the app was force-stopped. A stopped app is skipped by full backup. Opening it once and pressing Home fixed it.
- `bmgr restore com.mizanapp.app` is no longer accepted on API 37 ("please use 'restore <token> <package>'"). The token comes from `bmgr list sets`.
- Cleanup: `settings delete secure backup_local_transport_parameters`, the transport back to Google's, `bmgr enable false`, uninstall, `adb emu kill`.

**Not exercised on a device:**
- `backup_rules.xml`, because it applies only up to Android 11 and the only image here is API 37;
- the `device-transfer` rules;
- iCloud;
- a backup taken while a `-journal` exists, since a write cannot be caught mid-way from `adb`.
The rule files hold the same includes as the drilled `cloud-backup` block. Android lint checks both of them.
