import 'dart:async';
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/services/location_service.dart';
import 'package:mizan_engine/mizan_engine.dart';

class _Bundle extends CachingAssetBundle {
  final String csv;
  _Bundle(this.csv);
  @override
  Future<ByteData> load(String key) async =>
      ByteData.sublistView(Uint8List.fromList(utf8.encode(csv)));
}

class _Source implements GeoPositionSource {
  GeoPermission permission;
  GeoPoint? point;
  bool throws = false;
  Future<void>? gate; // a slow read: the last known place waits for it
  int requests = 0;
  int reads = 0; // last known place
  int fixes = 0; // fresh fixes: on Android these may raise a settings dialog
  int settingsOpened = 0;
  _Source(this.permission, [this.point]);
  @override
  Future<GeoPermission> checkPermission() async => permission;
  @override
  Future<GeoPermission> requestPermission() async {
    requests++;
    return permission;
  }

  @override
  Future<bool> openAppSettings() async {
    settingsOpened++;
    return true;
  }

  @override
  Future<GeoPoint> getCurrentPosition() async {
    fixes++;
    if (throws) throw Exception('timeout');
    return point!;
  }

  @override
  Future<GeoPoint?> getLastKnownPosition() async {
    reads++;
    await Future<void>.delayed(Duration.zero);
    await gate;
    if (throws) throw Exception('no fix');
    return point;
  }
}

const _csv = '''name,country,lat,lng,tz,population,ascii,arabic
Riyad Small,SA,1,1,Asia/Riyadh,10,,
Riyadh,SA,24.68773,46.72185,Asia/Riyadh,4205961,,الرياض
Zürich,CH,47.36667,8.55,Europe/Zurich,415367,Zuerich,زيورخ
Ariyah,XX,2,2,Asia/Riyadh,99999999,,
Abha,SA,18.21639,42.50528,Asia/Riyadh,210886,,أبها
Medina,SA,24.46861,39.61417,Asia/Riyadh,1300000,,المدينة المنورة
Cairo,EG,30.06263,31.24967,Africa/Cairo,9606916,
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  LocationService svc(_Source s, {String zone = 'Asia/Riyadh'}) =>
      LocationService(s, () async => zone, _Bundle(_csv));

  test('search ranks prefix before substring, then population', () async {
    final r = await svc(_Source(GeoPermission.denied)).search('Riy');
    expect(r.map((c) => c.name), ['Riyadh', 'Riyad Small', 'Ariyah']);
    expect(r.first.countryCode, 'SA');
    expect(r.first.tzName, 'Asia/Riyadh');
  });

  test('search is case and diacritic insensitive; empty is empty', () async {
    final s = svc(_Source(GeoPermission.denied));
    expect(await s.search(''), isEmpty);
    expect(await s.search('  '), isEmpty);
    expect((await s.search('zuerich')).single.name, 'Zürich');
    expect((await s.search('RIYADH', limit: 1)).length, 1);
  });

  test('real bundled csv finds Riyadh first', () async {
    final s = LocationService(
      _Source(GeoPermission.denied),
      () async => 'UTC',
      rootBundle,
    );
    final r = await s.search('Riy');
    expect(r.first.name, 'Riyadh');
    expect(r.first.tzName, 'Asia/Riyadh');
  });

  test('Arabic: the name matches with alef and hamza forms, taa marbuta, '
      'tatweel and harakat folded; Latin still matches', () async {
    final s = svc(_Source(GeoPermission.denied));
    final riyadh = (await s.search('الرياض')).single;
    expect(riyadh.name, 'Riyadh');
    expect(riyadh.arabicName, 'الرياض');
    expect((await s.search('الريـاض')).single.name, 'Riyadh');
    expect((await s.search('الرِّياض')).single.name, 'Riyadh');
    expect((await s.search('ابها')).single.name, 'Abha');
    expect((await s.search('إبها')).single.name, 'Abha');
    expect((await s.search('المدينه')).single.name, 'Medina');
    expect((await s.search('منوره')).single.name, 'Medina');
    expect((await s.search('Riyadh')).single.arabicName, 'الرياض');
    // No Arabic name in the file: none, and the old 7-column rows still read.
    expect((await s.search('Cairo')).single.arabicName, isNull);
  });

  test('real bundled csv: «الرياض» and «Riyadh» both find Riyadh', () async {
    final s = LocationService(
      _Source(GeoPermission.denied),
      () async => 'UTC',
      rootBundle,
    );
    final ar = await s.search('الرياض');
    expect(ar.first.name, 'Riyadh');
    expect(ar.first.countryCode, 'SA');
    expect(ar.first.arabicName, 'الرياض');
    expect((await s.search('Riyadh')).first.name, 'Riyadh');
    expect((await s.search('مكه')).first.name, 'Makkah');
  });

  test('nearest: the closest city in the file, for its country', () async {
    final s = svc(_Source(GeoPermission.denied));
    final c = await s.nearest(const GeoLocation(24.7, 46.7, 'Asia/Riyadh'));
    expect(c!.name, 'Riyadh');
    expect(
      (await s.nearest(
        const GeoLocation(30, 31.3, 'Africa/Cairo'),
      ))!.countryCode,
      'EG',
    );
  });

  test('suggestedMethodFor delegates to the engine', () {
    expect(
      svc(_Source(GeoPermission.denied)).suggestedMethodFor('EG'),
      CalcMethod.egyptian,
    );
  });

  group('fromDevice', () {
    test('denied asks once; denied forever does not ask; an error is '
        'unavailable', () async {
      final denied = _Source(GeoPermission.denied);
      expect(await svc(denied).fromDevice(), isA<Denied>());
      expect(denied.requests, 1);
      final never = _Source(GeoPermission.deniedForever);
      expect(await svc(never).fromDevice(), isA<DeniedForever>());
      expect(never.requests, 0);
      final s = _Source(GeoPermission.granted, const GeoPoint(1, 2))
        ..throws = true;
      expect(await svc(s).fromDevice(), isA<Unavailable>());
    });

    test('success pairs position with device zone', () async {
      final s = _Source(GeoPermission.granted, const GeoPoint(21.4, 39.8));
      final r = await svc(s, zone: 'Asia/Riyadh').fromDevice();
      final g = (r as Located).location;
      expect(g.lat, 21.4);
      expect(g.lng, 39.8);
      expect(g.tzName, 'Asia/Riyadh');
    });

    test('openSettings opens the app settings', () async {
      final s = _Source(GeoPermission.deniedForever);
      await svc(s).openSettings();
      expect(s.settingsOpened, 1);
    });
  });

  group('refreshOnResume', () {
    late MizanDatabase db;
    late SettingsRepository settings;
    setUp(() {
      db = MizanDatabase.forTesting(NativeDatabase.memory());
      settings = SettingsRepository(db);
    });
    tearDown(() => db.close());

    const home = GeoLocation(24.7, 46.7, 'Asia/Riyadh');

    test('updates a device-following location when the zone changed', () async {
      await settings.saveLocation(home);
      final s = _Source(GeoPermission.granted, const GeoPoint(24.7, 46.7));
      await svc(s, zone: 'Europe/London').refreshOnResume(settings);
      expect((await settings.location())!.tzName, 'Europe/London');
    });

    test('ignores small moves, applies large ones', () async {
      await settings.saveLocation(home);
      final near = _Source(GeoPermission.granted, const GeoPoint(24.705, 46.7));
      await svc(near).refreshOnResume(settings);
      expect((await settings.location())!.lat, 24.7);
      final far = _Source(GeoPermission.granted, const GeoPoint(21.4, 39.8));
      await svc(far).refreshOnResume(settings);
      expect((await settings.location())!.lat, 21.4);
    });

    test('leaves a manual city unchanged', () async {
      await settings.saveLocation(home, cityLabel: 'Riyadh');
      final s = _Source(GeoPermission.granted, const GeoPoint(51.5, -0.1));
      await svc(s, zone: 'Europe/London').refreshOnResume(settings);
      expect(await settings.location(), isA<GeoLocation>());
      expect((await settings.location())!.tzName, 'Asia/Riyadh');
    });

    test('a city or location saved during the GPS read wins', () async {
      for (final manual in [true, false]) {
        await settings.saveLocation(home);
        final gate = Completer<void>();
        final s = _Source(GeoPermission.granted, const GeoPoint(21.4, 39.8))
          ..gate = gate.future;
        final refresh = svc(s).refreshOnResume(settings);
        while (s.reads == 0) {
          await Future<void>.delayed(const Duration(milliseconds: 1));
        }
        const mecca = GeoLocation(21.42, 39.83, 'Asia/Riyadh');
        await settings.saveLocation(mecca, cityLabel: manual ? 'Mecca' : null);
        gate.complete();
        await refresh;
        expect(await settings.location(), mecca);
        expect(await settings.cityLabel(), manual ? 'Mecca' : null);
      }
    });

    test('concurrent resumes share one refresh', () async {
      await settings.saveLocation(home);
      final s = _Source(GeoPermission.granted, const GeoPoint(21.4, 39.8));
      final service = svc(s);
      await Future.wait([
        service.refreshOnResume(settings),
        service.refreshOnResume(settings),
      ]);
      expect(s.reads, 1);
      expect((await settings.location())!.lat, 21.4);
      await service.refreshOnResume(settings);
      expect(s.reads, 2);
    });

    test('never prompts: no fresh fix, whose settings check raises the '
        '"Location Accuracy" dialog, only the last known place; with none, '
        'the saved place is kept (R11)', () async {
      await settings.saveLocation(home);
      final s = _Source(GeoPermission.granted, const GeoPoint(21.4, 39.8));
      await svc(s).refreshOnResume(settings);
      expect((s.fixes, s.requests, s.reads), (0, 0, 1));
      expect((await settings.location())!.lat, 21.4);

      await settings.saveLocation(home);
      final none = _Source(GeoPermission.granted);
      await svc(none).refreshOnResume(settings);
      expect((none.fixes, none.requests), (0, 0));
      expect(await settings.location(), home);
    });

    test('never requests permission', () async {
      await settings.saveLocation(home);
      final s = _Source(GeoPermission.denied, const GeoPoint(51.5, -0.1));
      await svc(s, zone: 'Europe/London').refreshOnResume(settings);
      expect(s.requests, 0);
      expect((await settings.location())!.tzName, 'Asia/Riyadh');
    });
  });
}
