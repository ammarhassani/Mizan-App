import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/ui/app.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../fakes.dart';

class _Zone extends DeviceTimeZone {
  @override
  Future<String> build() async => 'Asia/Riyadh';
}

void main() {
  late Directory dir;
  late File file;
  late Directory exports;
  setUp(() {
    initEngineTimeZones();
    dir = Directory.systemTemp.createTempSync('mizan_recovery');
    file = File('${dir.path}/mizan.sqlite');
    exports = Directory('${dir.path}/exports');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  List<Override> fakes() => [
    databaseExecutorProvider.overrideWithValue(NativeDatabase.new),
    clockProvider.overrideWithValue(
      FakeClock(tz.TZDateTime.utc(2026, 12, 14, 6)),
    ),
    notificationPlatformProvider.overrideWithValue(FakePlatform()),
    deviceTimeZoneProvider.overrideWith(_Zone.new),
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
      'Export raw data writes every row, the corrupt one too', (tester) async {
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

  testWidgets('a boot failure (not a database file): recovery with nothing to '
      'export; Try again boots afresh', (tester) async {
    file.writeAsStringSync('not a database ' * 64);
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

    file.deleteSync(); // fixed: the next boot starts a fresh database
    await tester.tap(find.text('Try again'));
    await until(tester, () => shown.length > 1);
    await tester.pumpWidget(shown.last);
    await until(tester, () => find.byType(ComingSoon).evaluate().isNotEmpty);
    expect(find.byType(MizanApp), findsOneWidget);
    expect(find.byType(RecoveryScreen), findsNothing);
    final c = ProviderScope.containerOf(tester.element(find.byType(MizanApp)));
    await close(tester, c);
    c.dispose();
  });
}
