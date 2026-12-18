import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/l10n/app_localizations.dart';
import 'package:mizan/ui/app.dart';
import 'package:mizan/ui/onboarding/onboarding_flow.dart';
import 'package:mizan/ui/settings/data_screen.dart' show filePortsProvider;
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../fakes.dart';
import 'settings/data_screen_test.dart' show FakePorts;

class _Zone extends DeviceTimeZone {
  @override
  Future<String> build() async => 'Asia/Riyadh';
}

void main() {
  late Directory dir;
  late File file;
  late Directory exports;
  late FakePorts ports;
  setUp(() {
    ports = FakePorts();
    initEngineTimeZones();
    dir = Directory.systemTemp.createTempSync('mizan_recovery');
    file = File('${dir.path}/mizan.sqlite');
    exports = Directory('${dir.path}/exports');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  List<Override> fakes({QueryExecutor Function(File)? open}) => [
    databaseExecutorProvider.overrideWithValue(open ?? NativeDatabase.new),
    clockProvider.overrideWithValue(
      FakeClock(tz.TZDateTime.utc(2026, 12, 14, 6)),
    ),
    notificationPlatformProvider.overrideWithValue(FakePlatform()),
    widgetPlatformProvider.overrideWithValue(FakeWidgetPlatform()),
    deviceTimeZoneProvider.overrideWith(_Zone.new),
    filePortsProvider.overrideWithValue(ports),
  ];

  /// Real time passes and frames pump until [done]: the database answers
  /// on the real event loop, the widgets in the test's fake one.
  Future<void> until(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 300 && !done(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(const Duration(milliseconds: 10));
    }
    expect(done(), isTrue);
  }

  /// Closes the database a launch left open, so the temp dir can go.
  Future<void> close(WidgetTester tester, ProviderContainer c) async {
    var closed = false;
    unawaited(c.read(databaseProvider).close().then((_) => closed = true));
    await until(tester, () => closed);
  }

  testWidgets('a corrupt event row: launch shows the recovery screen, whose '
      'Export raw data writes every row, the corrupt one too, and shares it', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final db = MizanDatabase(NativeDatabase(file));
      await db.customStatement(
        "INSERT INTO events (id, occurred_at_utc, mizan_day, hijri, tz_name, "
        "ref_key, kind, payload) VALUES ('bad', 1, '2026-12-14', "
        "'1448-06-03', 'UTC', 'item:h1', 'bogus', '{}')",
      );
      await db.close();
    });
    final shown = <Widget>[];
    final services = await tester.runAsync(
      () => launch(
        shown.add,
        database: file,
        exports: exports,
        overrides: fakes(),
      ),
    );
    try {
      await tester.pumpWidget(shown.single);
      await tester.pumpAndSettle();
      expect(find.byType(RecoveryScreen), findsOneWidget);
      expect(find.text('Your data could not be read'), findsOneWidget);

      final raw = File('${exports.path}/mizan-raw.json');
      await tester.tap(find.text('Export raw data'));
      await until(tester, () => find.text(raw.path).evaluate().isNotEmpty);
      expect(find.text('Exported to:'), findsOneWidget);
      // Out of the app's private folder: to the share sheet.
      expect([for (final f in ports.shared) f.path], [raw.path]);
      final json = jsonDecode(raw.readAsStringSync()) as Map<String, dynamic>;
      expect(
        json.keys,
        containsAll(['events', 'item_revisions', 'settings_kv']),
      );
      expect((json['events'] as List).single, containsPair('kind', 'bogus'));
    } finally {
      await close(tester, services!.container);
      services.dispose();
    }
  });

  testWidgets('the recovery screen follows the saved language while the '
      'settings can still be read', (tester) async {
    await tester.runAsync(() async {
      final db = MizanDatabase(NativeDatabase(file));
      await db.customStatement(
        "INSERT INTO settings_kv (key, json) VALUES ('languageCode', '\"ar\"')",
      );
      await db.customStatement(
        "INSERT INTO events (id, occurred_at_utc, mizan_day, hijri, tz_name, "
        "ref_key, kind, payload) VALUES ('bad', 1, '2026-12-14', "
        "'1448-06-03', 'UTC', 'item:h1', 'bogus', '{}')",
      );
      await db.close();
    });
    final shown = <Widget>[];
    final services = await tester.runAsync(
      () => launch(
        shown.add,
        database: file,
        exports: exports,
        overrides: fakes(),
      ),
    );
    try {
      await tester.pumpWidget(shown.single);
      await tester.pumpAndSettle();
      expect(find.byType(RecoveryScreen), findsOneWidget);
      final ar = lookupAppLocalizations(const Locale('ar'));
      expect(find.text(ar.recoveryTitle), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.byType(RecoveryScreen))),
        TextDirection.rtl,
      );
    } finally {
      await close(tester, services!.container);
      services.dispose();
    }
  });

  testWidgets('a boot failure (not a database file): Export the raw file '
      'copies it byte for byte; Try again boots afresh', (tester) async {
    file.writeAsStringSync('not a database ' * 64);
    File('${file.path}-wal').writeAsStringSync('wal bytes');
    final shown = <Widget>[];
    final services = await tester.runAsync(
      () => launch(
        shown.add,
        database: file,
        exports: exports,
        overrides: fakes(),
      ),
    );
    expect(services, isNull);
    await tester.pumpWidget(shown.single);
    await tester.pumpAndSettle();
    expect(find.byType(RecoveryScreen), findsOneWidget);
    expect(find.text('Export raw data'), findsNothing);

    final copy = File('${exports.path}/mizan-raw.sqlite');
    await tester.tap(find.text('Export the raw file'));
    await until(tester, () => find.text(copy.path).evaluate().isNotEmpty);
    expect(copy.readAsBytesSync(), file.readAsBytesSync());
    expect(File('${copy.path}-wal').readAsStringSync(), 'wal bytes');
    // sqlite made a -shm for the -wal when it tried the file: copied too.
    expect(
      File('${copy.path}-shm').existsSync(),
      File('${file.path}-shm').existsSync(),
    );

    // Fixed: the next boot starts a fresh database.
    for (final f in [
      file,
      File('${file.path}-wal'),
      File('${file.path}-shm'),
    ]) {
      if (f.existsSync()) f.deleteSync();
    }
    await tester.tap(find.text('Try again'));
    await until(tester, () => shown.length > 1);
    await tester.pumpWidget(shown.last);
    await until(
      tester,
      () => find.byType(OnboardingFlow).evaluate().isNotEmpty,
    );
    expect(find.byType(MizanApp), findsOneWidget);
    expect(find.byType(RecoveryScreen), findsNothing);
    final c = ProviderScope.containerOf(tester.element(find.byType(MizanApp)));
    await close(tester, c);
    c.dispose();
  });

  testWidgets('failed migration keeps the data: a .bak-v1 copy, the live '
      'file byte for byte, and the recovery screen shares an export', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final db = MizanDatabase(NativeDatabase(file));
      await db.customStatement(
        "INSERT INTO events (id, occurred_at_utc, mizan_day, hijri, tz_name, "
        "ref_key, kind, payload) VALUES ('kept', 1, '2026-12-14', "
        "'1448-06-03', 'UTC', 'item:h1', 'done', '{}')",
      );
      await db.close();
    });
    final before = file.readAsBytesSync();
    final shown = <Widget>[];
    final services = await tester.runAsync(
      () => launch(
        shown.add,
        database: file,
        exports: exports,
        overrides: [
          ...fakes(),
          // A test-only v2 whose migration writes, then throws.
          schemaVersionProvider.overrideWithValue(2),
          databaseProvider.overrideWith((ref) {
            late final MizanDatabase db;
            db = MizanDatabase.forTesting(
              NativeDatabase(ref.watch(databaseFileProvider)),
              schemaVersion: 2,
              onUpgrade: (m, from, to) async {
                await db.customStatement(
                  'ALTER TABLE events ADD COLUMN note TEXT',
                );
                throw StateError('migration failed');
              },
            );
            ref.onDispose(db.close);
            return db;
          }),
        ],
      ),
    );
    try {
      expect(File('${file.path}.bak-v1').readAsBytesSync(), before);
      expect(file.readAsBytesSync(), before);
      await tester.pumpWidget(shown.single);
      await tester.pumpAndSettle();
      expect(find.byType(RecoveryScreen), findsOneWidget);

      final copy = File('${exports.path}/mizan-raw.sqlite');
      await tester.tap(find.text('Export raw data'));
      await until(tester, () => find.text(copy.path).evaluate().isNotEmpty);
      expect([for (final f in ports.shared) f.path], [copy.path]);
      expect(copy.readAsBytesSync(), before);
    } finally {
      await close(tester, services!.container);
      services.dispose();
    }
  });

  testWidgets('the database will not open: Export raw data falls back to '
      'copying the file', (tester) async {
    await tester.runAsync(() async {
      final db = MizanDatabase(NativeDatabase(file));
      await db.customStatement('SELECT 1');
      await db.close();
    });
    final shown = <Widget>[];
    final services = await tester.runAsync(
      () => launch(
        shown.add,
        database: file,
        exports: exports,
        overrides: fakes(
          open: (_) => throw const FileSystemException('cannot open'),
        ),
      ),
    );
    await tester.pumpWidget(shown.single);
    await tester.pumpAndSettle();
    expect(find.byType(RecoveryScreen), findsOneWidget);

    final copy = File('${exports.path}/mizan-raw.sqlite');
    await tester.tap(find.text('Export raw data'));
    await until(tester, () => find.text(copy.path).evaluate().isNotEmpty);
    expect(copy.readAsBytesSync(), file.readAsBytesSync());
    services!.dispose();
  });
}
