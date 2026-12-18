import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/bootstrap.dart';
import 'package:mizan/app/clock.dart';
import 'package:mizan/app/providers.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/event_log.dart';
import 'package:mizan/data/repos/item_repository.dart';
import 'package:mizan/data/repos/settings_repository.dart';
import 'package:mizan/design/clay/slab.dart';
import 'package:mizan/design/tokens.dart';
import 'package:mizan/l10n/app_localizations.dart';
import 'package:mizan/services/backup_service.dart';
import 'package:mizan/ui/app.dart';
import 'package:mizan/ui/now/now_screen.dart';
import 'package:mizan/ui/onboarding/onboarding_flow.dart';
import 'package:mizan/ui/settings/data_screen.dart';
import 'package:mizan/ui/settings/settings_screen.dart';

import '../../fakes.dart';
import '../axioms/axiom_test.dart' show open, press, show;
import '../now/now_screen_test.dart' hide main;
import '../state/state_screen_test.dart' show words;

/// The share sheet and the picker, faked: what was shared, what to pick.
class FakePorts implements FilePorts {
  final shared = <File>[];
  File? picked;
  Object? pickError;
  var picks = 0;

  @override
  Future<void> share(File f) async => shared.add(f);

  @override
  Future<File?> pick() async {
    picks++;
    if (pickError case final e?) throw e;
    return picked;
  }
}

/// A backup service whose every import ends in [result], or throws [error].
class _Ends extends BackupService {
  _Ends()
    : super(
        db: () => throw UnimplementedError(),
        dbFile: File('unused'),
        outDir: Directory('unused'),
        reopen: () async {},
      );
  ImportResult result = const ImportResult.ok();
  Object? error;
  var calls = 0;

  /// While set and open, an import waits on it: mid-import.
  Completer<void>? gate;

  @override
  Future<ImportResult> importJson(File f) async {
    calls++;
    await gate?.future;
    if (error case final e?) throw e;
    return result;
  }
}

class _Zone extends DeviceTimeZone {
  @override
  Future<String> build() async => 'Asia/Riyadh';
}

const privacy =
    'Everything stays on this phone. After an import, the previous data is '
    'kept until you delete all.';

/// Each code's own sentence, verbatim.
const sentences = {
  ImportError.unreadable: 'This file could not be read. Nothing was changed.',
  ImportError.wrongFormat:
      'This file is not a Mizan backup. Nothing was changed.',
  ImportError.unsupportedVersion:
      'This backup is from a version of Mizan this one cannot read. Nothing '
      'was changed.',
  ImportError.invalidItem:
      'An item in this backup could not be read. Nothing was changed.',
  ImportError.invalidEvent:
      "An entry in this backup's history could not be read. Nothing was "
      'changed.',
  ImportError.invalidData:
      'Part of this backup could not be read or saved. Nothing was changed.',
  ImportError.swapFailed:
      'The backup could not be put in place. Your data is as it was.',
  ImportError.swapFailedRecoverable:
      'The backup could not be put in place. Your data is safe: close Mizan '
      'and open it again to get it back.',
};

late Directory dir;
late File file;
late Directory exports;
late FakePlatform alerts;
late FakePorts ports;
late MizanServices services;
ProviderContainer get c => services.container;

/// Real time passes and frames pump until [done], or fails: an import that
/// never finishes fails here instead of hanging.
Future<void> until(WidgetTester tester, bool Function() done) async {
  for (var i = 0; i < 300 && !done(); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump(const Duration(milliseconds: 10));
  }
  expect(done(), isTrue, reason: 'timed out');
}

bool shows(Finder f) => f.evaluate().isNotEmpty;

/// The app as [launch] starts it on a phone, from a database file holding
/// the fixture, onboarded in Riyadh, at 08:05 (the 08:00 Metformin due).
Future<void> start(
  WidgetTester tester, {
  String lang = 'en',
  double scale = 1,
  Size size = const Size(375, 812),
  List<Override> extra = const [],
}) async {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1
    ..padding = const FakeViewPadding(top: 47, bottom: 34);
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  dir = Directory.systemTemp.createTempSync('mizan_data');
  file = File('${dir.path}/mizan.sqlite');
  exports = Directory('${dir.path}/exports');
  alerts = FakePlatform();
  ports = FakePorts();
  await tester.runAsync(() async {
    final db = MizanDatabase(NativeDatabase(file));
    final repo = ItemRepository(db);
    for (final i in fixture()) {
      await repo.create(i, i.startDate);
    }
    await EventLog(db).appendAll(seed());
    final s = SettingsRepository(db);
    await s.saveLocation(riyadh);
    await s.savePrayerSettings(umm);
    await s.saveLanguageCode(lang);
    await s.setOnboardingDone();
    await db.close();
  });
  final shown = <Widget>[];
  services = (await tester.runAsync<MizanServices?>(
    () => launch(
      shown.add,
      database: file,
      exports: exports,
      overrides: [
        databaseExecutorProvider.overrideWithValue(NativeDatabase.new),
        clockProvider.overrideWithValue(FakeClock(at(8, 5))),
        contentProvider.overrideWithValue(AsyncData(noSeasons)),
        notificationPlatformProvider.overrideWithValue(alerts),
        widgetPlatformProvider.overrideWithValue(FakeWidgetPlatform()),
        deviceTimeZoneProvider.overrideWith(_Zone.new),
        filePortsProvider.overrideWithValue(ports),
        ...extra,
      ],
    ),
  ))!;
  await tester.pumpWidget(shown.single);
  await until(tester, () => shows(find.byKey(wallKey))); // Now, loaded
}

/// [testWidgets] on the launched app, then the database closed and the
/// services stopped, whatever happened.
void testData(String d, Future<void> Function(WidgetTester) body) =>
    testWidgets(d, (tester) async {
      try {
        await body(tester);
      } finally {
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
        var closed = false;
        unawaited(c.read(databaseProvider).close().then((_) => closed = true));
        await until(tester, () => closed);
        services.dispose();
        dir.deleteSync(recursive: true);
      }
    }, timeout: const Timeout(Duration(minutes: 1)));

/// Now, menu, Settings, Your data.
Future<void> openData(WidgetTester tester) async {
  await tap(tester, find.bySemanticsLabel('Menu'));
  await tap(tester, find.text('Settings'));
  await press(tester, find.byKey(dataRowKey));
  expect(find.byType(DataScreen), findsOneWidget);
}

/// Back to the first screen.
Future<void> home(WidgetTester tester) async {
  tester
      .state<NavigatorState>(find.byType(Navigator))
      .popUntil((r) => r.isFirst);
  await settle(tester);
}

Future<File> exported(WidgetTester tester, Key k) async {
  final n = ports.shared.length;
  await press(tester, find.byKey(k));
  await until(tester, () => ports.shared.length > n);
  return ports.shared.last;
}

void main() {
  setUpAll(loadContentAndFonts);

  testData('export: everything as JSON and the history as CSV, each handed '
      'to the share sheet from <temp>/exports; the privacy line', (
    tester,
  ) async {
    await start(tester);
    await openData(tester);
    expect(find.text('Your data'), findsOneWidget);
    expect(find.text(privacy), findsOneWidget);
    expect(ports.shared, isEmpty, reason: 'nothing leaves before a tap');

    final json = await exported(tester, exportJsonKey);
    expect(json.parent.path, exports.path);
    final backup = jsonDecode(json.readAsStringSync()) as Map<String, Object?>;
    expect(backup['format'], 'mizan-backup');
    expect(backup['events'], hasLength(seed().length));

    final csv = await exported(tester, exportCsvKey);
    expect(csv.parent.path, exports.path);
    final lines = csv.readAsLinesSync();
    expect(lines.first, startsWith('id,occurred_at_utc,'));
    expect(lines, hasLength(seed().length + 1));
    expect(ports.shared, hasLength(2));
    expect(ports.picks, 0);
  });

  testData('import: it first says it replaces everything, with Replace; '
      'then Restored, within the timeout, and Now rebuilds from the restored '
      'data', (tester) async {
    await start(tester);
    expect(find.text('Metformin'), findsOneWidget);
    await openData(tester);
    ports.picked = (await exported(
      tester,
      exportJsonKey,
    )).copySync('${dir.path}/shared.json');

    // After the export: the dose taken on Now.
    await home(tester);
    await tap(tester, find.byKey(primaryKey));
    expect(find.text('Metformin'), findsNothing);

    await openData(tester);
    await press(tester, find.byKey(importKey));
    expect(
      find.text(
        'An import replaces everything on this phone with the backup you '
        'choose.',
      ),
      findsOneWidget,
    );
    expect(ports.picks, 0, reason: 'asked before the picker opens');
    await press(tester, find.byKey(replaceKey));
    await until(tester, () => shows(find.text('Restored')));
    expect(find.byType(DataScreen), findsOneWidget);
    expect(ports.picks, 1);
    // The previous data is kept until delete all (the privacy line).
    expect(File('${file.path}.pre-import').existsSync(), isTrue);

    await home(tester);
    await until(tester, () => shows(find.text('Metformin')));
    expect(find.byType(NowScreen), findsOneWidget);
  });

  testData('import errors: each code its own sentence, never the detail; an '
      'I/O failure reads as invalidData; no file chosen, no change', (
    tester,
  ) async {
    expect(sentences.keys, ImportError.values);
    expect(sentences.values.toSet(), hasLength(sentences.length));
    final ends = _Ends();
    await start(tester, extra: [backupServiceProvider.overrideWithValue(ends)]);
    await openData(tester);

    Future<void> importing() async {
      await press(tester, find.byKey(importKey));
      await press(tester, find.byKey(replaceKey));
      await settle(tester);
    }

    await importing(); // the picker closed with no file
    expect(ports.picks, 1);
    expect(ends.calls, 0);
    expect(find.byKey(noteKey), findsNothing);

    ports.picked = File('${dir.path}/backup.json');
    for (final MapEntry(key: code, value: sentence) in sentences.entries) {
      ends.result = ImportResult.failed(code, 'detail for the log');
      await importing();
      expect(textOf(tester, noteKey), sentence, reason: '$code');
      expect(find.textContaining('detail for the log'), findsNothing);
      expect(badCopy(sentence), isFalse, reason: sentence);
    }

    ends.error = const FileSystemException('disk I/O error');
    await importing();
    expect(textOf(tester, noteKey), sentences[ImportError.invalidData]);

    ends.error = null;
    ports.pickError = const FileSystemException('picker');
    await importing();
    expect(textOf(tester, noteKey), sentences[ImportError.invalidData]);
  });

  testData('import: a quiet "Restoring…" from Replace to the result', (
    tester,
  ) async {
    final ends = _Ends()..gate = Completer<void>();
    await start(tester, extra: [backupServiceProvider.overrideWithValue(ends)]);
    ports.picked = File('${dir.path}/backup.json');
    await openData(tester);
    expect(find.text('Restoring…'), findsNothing);
    await press(tester, find.byKey(importKey));
    await press(tester, find.byKey(replaceKey));
    await settle(tester);
    expect(ends.calls, 1, reason: 'mid-import');
    expect(textOf(tester, noteKey), 'Restoring…');

    ends.gate!.complete();
    await settle(tester);
    expect(textOf(tester, noteKey), 'Restored');
    expect(find.text('Restoring…'), findsNothing);
  });

  test('each import error has its own Arabic sentence', () {
    final ar = lookupAppLocalizations(const Locale('ar'));
    final texts = {for (final e in ImportError.values) importErrorText(ar, e)};
    expect(texts, hasLength(ImportError.values.length));
    for (final s in texts) {
      expect(badCopy(s), isFalse, reason: s);
    }
  });

  testData('delete all: asks twice, the second a plain-ink "Delete '
      'everything"; then onboarding, every alarm cancelled, no copies left', (
    tester,
  ) async {
    await start(tester);
    await until(tester, () => alerts.scheduled.isNotEmpty);
    await openData(tester);
    await exported(tester, exportJsonKey);
    File('${file.path}.pre-import').writeAsStringSync('as after an import');

    // The back mark is a no.
    await press(tester, find.byKey(deleteAllKey));
    expect(find.textContaining('This deletes everything'), findsOneWidget);
    await press(tester, find.byType(BackMark));
    expect(find.byType(DataScreen), findsOneWidget);
    expect(exports.listSync(), isNotEmpty);

    await press(tester, find.byKey(deleteAllKey));
    expect(find.byKey(deleteEverythingKey), findsNothing);
    await press(tester, find.byKey(continueKey));
    expect(
      find.text(
        'This cannot be undone. Mizan starts again from the '
        'beginning.',
      ),
      findsOneWidget,
    );
    final pal = MizanTokens.defaults().light;
    final slab = tester.widget<Slab>(find.byKey(deleteEverythingKey));
    expect(slab.fill, pal.wall, reason: 'plain, never the accent or red');
    final label = tester.widget<Text>(
      find.descendant(
        of: find.byKey(deleteEverythingKey),
        matching: find.byType(Text),
      ),
    );
    expect(label.data, 'Delete everything');
    expect(label.style!.color, pal.ink);

    final cancels = alerts.cancels;
    await press(tester, find.byKey(deleteEverythingKey));
    await until(tester, () => shows(find.byType(OnboardingFlow)));
    expect(find.byType(DataScreen), findsNothing);
    expect(find.byType(SettingsScreen), findsNothing);
    await until(
      tester,
      () => alerts.cancels > cancels && alerts.scheduled.isEmpty,
    );
    expect(exports.listSync(), isEmpty);
    expect(File('${file.path}.pre-import').existsSync(), isFalse);
  });

  testData('2x Arabic on 360x640: the row, every action and each confirm '
      'is reachable', (tester) async {
    await start(tester, lang: 'ar', scale: 2, size: const Size(360, 640));
    await open(tester, const SettingsScreen());
    await press(tester, find.byKey(dataRowKey));
    expect(find.text('بياناتك'), findsOneWidget);
    for (final k in [exportJsonKey, exportCsvKey, importKey, deleteAllKey]) {
      await show(tester, find.byKey(k));
      expect(find.byKey(k).hitTestable(), findsOneWidget, reason: '$k');
    }
    for (final w in words(tester)) {
      expect(badCopy(w), isFalse, reason: w);
    }

    await press(tester, find.byKey(importKey));
    await show(tester, find.byKey(replaceKey));
    expect(find.byKey(replaceKey).hitTestable(), findsOneWidget);
    await press(tester, find.byType(BackMark));

    await press(tester, find.byKey(deleteAllKey));
    await press(tester, find.byKey(continueKey));
    await show(tester, find.byKey(deleteEverythingKey));
    expect(find.byKey(deleteEverythingKey).hitTestable(), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byKey(deleteEverythingKey))),
      TextDirection.rtl,
    );
  });
}
