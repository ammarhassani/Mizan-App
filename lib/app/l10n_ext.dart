import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import '../l10n/digits.dart';

/// The user's digit setting for everything below it. MizanApp puts it above
/// every screen from `arabicDigitsProvider`; a change rebuilds every widget
/// that wrote a number with `context.n`.
class DigitScope extends InheritedWidget {
  const DigitScope({super.key, required this.arabic, required super.child});
  final bool arabic;

  @override
  bool updateShouldNotify(DigitScope old) => old.arabic != arabic;
}

extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;

  /// [value] written in the user's digits.
  String n(Object value) => formatDigits(
    '$value',
    arabic: dependOnInheritedWidgetOfExactType<DigitScope>()?.arabic ?? false,
  );

  /// [items] joined with the language's comma: «، » in Arabic.
  String joinList(List<String> items) => items.join(
    Localizations.localeOf(this).languageCode == 'ar' ? '، ' : ', ',
  );
}
