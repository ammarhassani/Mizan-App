import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as fln;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/services/adhan_sounds.dart';

void main() {
  test('every wired sound is cleared', () {
    final rows = [
      for (final line in File('Docs/release/adhan-audio.md').readAsLinesSync())
        if (line.startsWith('|'))
          [for (final c in line.split('|').skip(1)) c.trim()]..removeLast(),
    ];
    for (final s in kAdhanSounds) {
      // id | file | source URL | licence | cleared | cleared by | date
      final row = rows.where((r) => r.first == s.id).firstOrNull;
      expect(row, isNotNull, reason: '${s.id} has no register row');
      expect(row![4], 'yes', reason: '${s.id} is not cleared');
      expect(row[2], startsWith('http'), reason: '${s.id} has no source URL');
      expect(row[3], isNotEmpty, reason: '${s.id} has no licence');
    }
  });

  test('none ships until cleared', () => expect(kAdhanSounds, isEmpty));

  test('channel per sound', () {
    final d = adhanChannel('default');
    expect(d.id, 'adhan');
    expect(d.androidSound, isNull);
    expect(d.iosSound, isNull);
    final m = adhanChannel('makkah');
    expect(m.id, 'adhan.makkah');
    expect(
      m.androidSound,
      isA<fln.RawResourceAndroidNotificationSound>().having(
        (s) => s.sound,
        'sound',
        'makkah',
      ),
    );
    expect(m.iosSound, 'makkah.caf');
  });
}
