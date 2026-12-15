import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/l10n_ext.dart';
import 'package:mizan/l10n/app_localizations.dart';
import 'package:mizan_engine/mizan_engine.dart';

Future<AppLocalizations> _load(WidgetTester tester, String code) async {
  late AppLocalizations l;
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(code),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) {
          l = AppLocalizations.of(context)!;
          return const SizedBox();
        },
      ),
    ),
  );
  return l;
}

void main() {
  anchorTests();

  testWidgets('Arabic locale loads and is RTL', (tester) async {
    late TextDirection dir;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            dir = Directionality.of(context);
            return Text(AppLocalizations.of(context)!.alhamdulillah);
          },
        ),
      ),
    );
    expect(find.text('الحمد لله'), findsOneWidget);
    expect(dir, TextDirection.rtl);
  });

  testWidgets('English plurals and placeholders interpolate', (tester) async {
    final l = await _load(tester, 'en');
    expect(l.digestTitle(1), '1 reminder');
    expect(l.digestTitle(3), '3 reminders');
    expect(l.digestTitle(11), '11 reminders');
    expect(l.todaysListLeft(2), '2 left today');
    expect(l.factCountSinceRamadan(40), '40 days since Ramadan');
    expect(l.factCountSinceMonth(0), '0 days this month');
    expect(l.factStepReached(3, 5), 'Step 3 of 5');
    expect(l.factBestRun(6), 'Longest run: 6');
    expect(l.endCardUntil('Maghrib', '17:06'), 'Done until Maghrib, 17:06');
    expect(l.reminderNamed('Metformin'), 'Reminder: Metformin');
    // Now screen plurals: an int picks the form, a string carries the
    // digits as the user writes them.
    expect(l.khatmaPerDay(1, '1'), '1 page a day');
    expect(l.khatmaPerDay(22, '22'), '22 pages a day');
    expect(l.keepPages(1, '1'), 'Keep your 1 page a day');
    expect(l.yourPace(2, '2'), 'Your pace: 2 pages a day');
    expect(l.unitName(1, 'pages'), 'page');
    expect(l.unitName(4, 'pages'), 'pages');
    expect(l.unitName(1, 'rakahs'), "rak'ah");
    expect(l.unitName(3, 'mg'), 'mg');
    expect(l.unitName(2, 'laps'), 'laps'); // the user's own unit
    expect(l.forMinutes(45, '16:30', '45'), '16:30 for 45 min');
    expect(l.moreBefore(2, '2', 'Isha'), '2 more before Isha');
  });

  testWidgets('Arabic plurals and placeholders interpolate', (tester) async {
    final l = await _load(tester, 'ar');
    expect(l.digestTitle(1), 'تذكير واحد');
    expect(l.digestTitle(3), '3 تذكيرات');
    expect(l.digestTitle(11), '11 تذكيرًا');
    expect(l.todaysListLeft(2), 'متبقّيان اليوم');
    expect(l.factCountSinceRamadan(40), '40 يومًا منذ رمضان');
    expect(l.factCountSinceMonth(0), 'لا أيام هذا الشهر');
    expect(l.factStepReached(3, 5), 'الخطوة 3 من 5');
    expect(l.factBestRun(6), 'أطول تتابع: 6');
    expect(l.endCardUntil('Maghrib', '17:06'), 'تمّ كل شيء حتى Maghrib، 17:06');
    expect(l.reminderNamed('Metformin'), 'تذكير: Metformin');
    expect(l.khatmaPerDay(1, '١'), 'صفحة واحدة في اليوم');
    expect(l.khatmaPerDay(2, '٢'), 'صفحتان في اليوم');
    expect(l.khatmaPerDay(3, '٣'), '٣ صفحات في اليوم');
    expect(l.khatmaPerDay(22, '٢٢'), '٢٢ صفحة في اليوم');
    expect(l.unitName(2, 'pages'), 'صفحتان');
    expect(l.unitName(5, 'pages'), 'صفحات');
    expect(l.unitName(12, 'pages'), 'صفحة');
    expect(l.forMinutes(5, '16:30', '٥'), '16:30 لمدة ٥ دقائق');
    expect(l.forMinutes(45, '16:30', '٤٥'), '16:30 لمدة ٤٥ دقيقة');
    expect(l.forMinutes(2, '16:30', '٢'), '16:30 لمدة دقيقتين');
    expect(l.moreBefore(2, '٢', 'العشاء'), 'بقي أمران قبل العشاء');
    expect(l.moreBefore(3, '٣', 'العشاء'), 'بقيت ٣ أمور قبل العشاء');
    expect(l.moreBefore(11, '١١', 'العشاء'), 'بقي ١١ أمرًا قبل العشاء');
  });
}

/// Every anchor kind, named after "After" by the one helper the cards, the
/// enrol screen and the muhasabah use (I4): never "After " alone.
void anchorTests() {
  final items = {
    for (final (id, name, kind) in [
      ('work', 'Work', ItemKind.axiom),
      ('gym', 'Gym', ItemKind.habit),
    ])
      id: ItemHistory(id, [
        ItemRevision(
          const CivilDate(2026, 12, 1),
          Item(
            id: id,
            kind: kind,
            name: name,
            timings: const [AnytimeTiming(AnytimePeriod.day)],
            repeat: const DailyRepeat(),
            startDate: const CivilDate(2026, 12, 1),
          ),
        ),
      ]),
  };
  const anchors = [
    PrayerStartAnchor(PrayerId.asr),
    PrayerEndAnchor(PrayerId.fajr),
    SunriseAnchor(),
    AxiomStartAnchor('work'),
    AxiomEndAnchor('work'),
    ItemDoneAnchor('gym'),
  ];
  for (final (code, words) in [
    (
      'en',
      [
        'After Asr',
        'After Fajr ends',
        'After sunrise',
        'After Work starts',
        'After Work ends',
        'After Gym is done',
      ],
    ),
    (
      'ar',
      [
        'بعد العصر',
        'بعد انتهاء وقت الفجر',
        'بعد الشروق',
        'بعد بداية Work',
        'بعد نهاية Work',
        'بعد إتمام Gym',
      ],
    ),
  ]) {
    testWidgets('every anchor named after "After" ($code)', (tester) async {
      late List<String> got;
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(code),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              got = [for (final a in anchors) context.afterAnchor(a, items)];
              return const SizedBox();
            },
          ),
        ),
      );
      expect(got, words);
    });
  }
}
