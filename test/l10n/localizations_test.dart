import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/l10n/app_localizations.dart';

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
}
