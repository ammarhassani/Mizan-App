# Adhan audio register

No adhan recording ships until it has a row here with `cleared = yes`, a source URL and a licence (`test/services/adhan_sounds_test.dart` enforces it for every id in `kAdhanSounds`). The app ships with the system default sound only.

The six files below come from the old Swift app (git tag `swift-final`, `MizanApp/Resources/Audio/`). No source or licence is recorded for any of them, and the owner has given none (ruling R6).

| id | file | source URL | licence | cleared (yes/no) | cleared by | date |
| --- | --- | --- | --- | --- | --- | --- |
| egypt | egypt_adhan.mp3 | unknown | unknown | no | | |
| egypt.notification | egypt_adhan_notification.mp3 | unknown | unknown | no | | |
| madinah | madinah_adhan.mp3 | unknown | unknown | no | | |
| madinah.notification | madinah_adhan_notification.mp3 | unknown | unknown | no | | |
| makkah | makkah_adhan.mp3 | unknown | unknown | no | | |
| makkah.notification | makkah_adhan_notification.mp3 | unknown | unknown | no | | |

## Clearing a sound

1. Get the recording with a licence that allows redistribution in an app, and fill its row (source URL, licence, cleared by, date, cleared = yes).
2. Convert (iOS notification sounds must be 30 s or less):
   - iOS: `ffmpeg -i in.mp3 -t 30 -ac 1 -ar 22050 out.caf`, saved as `<id>.caf` and added to the Runner bundle.
   - Android: `ffmpeg -i in.mp3 -t 30 -ac 1 -ar 22050 out.ogg`, saved as `android/app/src/main/res/raw/<id>.ogg`.
3. Before the first sound ships: give `AdhanSound` a display-name field, with an en and an ar ARB key per sound (`"x-review": "native-arabic"` on the Arabic one). Today the sounds row in Notifications settings shows the raw id (`lib/ui/settings/notification_settings.dart`, `(s.id, s.id)`).
4. Add an `AdhanSound` to `kAdhanSounds` in `lib/services/adhan_sounds.dart`.
