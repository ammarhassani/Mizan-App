import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as fln;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// An adhan recording cleared for shipping: it has a row in
/// `Docs/release/adhan-audio.md` with cleared = yes.
final class AdhanSound {
  final String id;

  /// The Android raw resource name (`res/raw/<androidRaw>.ogg`).
  final String androidRaw;

  /// The iOS bundle file (`<id>.caf`).
  final String iosFile;
  const AdhanSound({
    required this.id,
    required this.androidRaw,
    required this.iosFile,
  });
}

/// Cleared sounds only. The old app's six MP3s have no recorded source or
/// licence, so none ships (Docs/release/adhan-audio.md). Clearing one is a
/// register row, the converted files, and an entry here.
const List<AdhanSound> kAdhanSounds = [];

/// Overridden in tests.
final adhanSoundsProvider = Provider<List<AdhanSound>>((_) => kAdhanSounds);

/// Where an adhan notification plays: Android fixes a channel's sound at
/// creation, so each sound has its own channel (`adhan` is the default).
({String id, fln.AndroidNotificationSound? androidSound, String? iosSound})
adhanChannel(String sound) => sound == 'default'
    ? (id: 'adhan', androidSound: null, iosSound: null)
    : (
        id: 'adhan.$sound',
        androidSound: fln.RawResourceAndroidNotificationSound(sound),
        iosSound: '$sound.caf',
      );
