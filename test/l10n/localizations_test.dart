import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/l10n/app_localizations.dart';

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
    expect(
      l.endCardUntil('Maghrib', '17:06'),
      'That is all until Maghrib at 17:06.',
    );
    expect(l.reminderNamed('Metformin'), 'Reminder: Metformin');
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
    expect(
      l.endCardUntil('Maghrib', '17:06'),
      'هذا كل شيء حتى Maghrib في 17:06.',
    );
    expect(l.reminderNamed('Metformin'), 'تذكير: Metformin');
  });
}
