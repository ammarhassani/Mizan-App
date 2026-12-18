import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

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

  /// The user's digit setting here ([DigitScope]).
  bool get arabicDigits =>
      dependOnInheritedWidgetOfExactType<DigitScope>()?.arabic ?? false;

  /// [value] written in the user's digits.
  String n(Object value) => formatDigits('$value', arabic: arabicDigits);

  /// [t] as HH:MM in the user's digits.
  String hm(DateTime t) => clockWord(t, arabic: arabicDigits);

  /// An amount, as [amountText] writes it, in the user's digits.
  String qty(num v) => n(amountText(v));

  /// [p]'s name, or Jumu'ah.
  String prayerName(PrayerId p, {bool jumuah = false}) =>
      prayerWord(l10n, p, jumuah: jumuah);

  /// [anchorWord] in the UI language.
  String anchorName(AnchorRef a, Map<String, ItemHistory> items) =>
      anchorWord(l10n, a, items);

  /// [afterWord] in the UI language.
  String afterAnchor(AnchorRef a, Map<String, ItemHistory> items) =>
      afterWord(l10n, a, items);

  /// [afterOnWord] in the UI language and the user's digits.
  String afterOn(AnchorRef a, DayContext ctx, {CivilDate? day}) =>
      afterOnWord(l10n, a, ctx, arabic: arabicDigits, day: day);

  /// Bundled bilingual content ({en, ar}) in the UI language.
  String pick(Map<String, String> t) =>
      t[Localizations.localeOf(this).languageCode] ?? t['en'] ?? '';

  /// [items] joined with the language's comma: «، » in Arabic.
  String joinList(List<String> items) =>
      joinWords(items, Localizations.localeOf(this).languageCode);
}

/// An amount to at most two decimals, without float noise (0.1 + 0.2 is
/// "0.3") or trailing zeros; a whole number without a decimal point.
String amountText(num v) {
  final r = (v * 100).round() / 100;
  return r == r.roundToDouble()
      ? '${r.round()}'
      : r.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');
}

/// [t] as HH:MM, in Arabic-Indic digits when [arabic].
String clockWord(DateTime t, {required bool arabic}) => formatDigits(
  '${t.hour.toString().padLeft(2, '0')}:'
  '${t.minute.toString().padLeft(2, '0')}',
  arabic: arabic,
);

/// [a] in words, whatever its kind: "Fajr", "Fajr ends", "Sunrise", "Work
/// starts", "Work ends", "Gym is done"; [items] name a commitment or an
/// item.
String anchorWord(
  AppLocalizations l,
  AnchorRef a,
  Map<String, ItemHistory> items,
) {
  String name(String id) => items[id]?.latest.name ?? '';
  return switch (a) {
    PrayerStartAnchor(:final prayer) => prayerWord(l, prayer),
    PrayerEndAnchor(:final prayer) => l.anchorPrayerEnds(prayerWord(l, prayer)),
    SunriseAnchor() => l.sunrise,
    AxiomStartAnchor(:final axiomId) => l.anchorStarts(name(axiomId)),
    AxiomEndAnchor(:final axiomId) => l.anchorEnds(name(axiomId)),
    ItemDoneAnchor(:final itemId) => l.anchorDone(name(itemId)),
  };
}

/// "After …" for [a], every kind named ([anchorWord]).
String afterWord(
  AppLocalizations l,
  AnchorRef a,
  Map<String, ItemHistory> items,
) => a is SunriseAnchor
    ? l.afterSunrise
    : l.afterAnchor(anchorWord(l, a, items));

/// "After …" for [a] where [ctx]'s day is shown (Now, the muhasabah, the
/// widgets): as [afterWord], but while a state hides prayers (Excused) a
/// prayer anchor is its time on [day] (by default [ctx]'s), "After 14:47",
/// never the prayer's name (red line 10), as the day view has it.
String afterOnWord(
  AppLocalizations l,
  AnchorRef a,
  DayContext ctx, {
  required bool arabic,
  CivilDate? day,
}) {
  final p = switch (a) {
    PrayerStartAnchor(:final prayer) ||
    PrayerEndAnchor(:final prayer) => prayer,
    _ => null,
  };
  if (p == null ||
      coverageForPrayer(
            p,
            ctx.mizanDay,
            statePeriodsFrom(ctx.events),
            ctx.clock,
          ) !=
          Coverage.hidden) {
    return afterWord(l, a, ctx.items);
  }
  final at = TimeResolver(
    ctx.clock,
    day ?? ctx.mizanDay,
  ).anchored(a, Duration.zero)?.$1;
  // ponytail: a prayer's time always resolves; '' only guards the type.
  return l.afterAnchor(at == null ? '' : clockWord(at, arabic: arabic));
}

/// "+250 ml": a quick add of [q] [unit]; under a litre, in millilitres.
String plusAmountWord(
  AppLocalizations l,
  num q,
  String unit, {
  required bool arabic,
}) {
  final (v, u) = unit == 'L' && q < 1 ? ((q * 1000).round(), 'ml') : (q, unit);
  return l.plusAmount(
    formatDigits(amountText(v), arabic: arabic),
    l.unitName(v, u),
  );
}

/// [items] joined with [languageCode]'s comma: «، » in Arabic.
String joinWords(List<String> items, String languageCode) =>
    items.join(languageCode == 'ar' ? '، ' : ', ');

/// [p]'s name in [l]'s language, or Jumu'ah.
String prayerWord(AppLocalizations l, PrayerId p, {bool jumuah = false}) =>
    jumuah
    ? l.jumuah
    : switch (p) {
        PrayerId.fajr => l.prayerFajr,
        PrayerId.dhuhr => l.prayerDhuhr,
        PrayerId.asr => l.prayerAsr,
        PrayerId.maghrib => l.prayerMaghrib,
        PrayerId.isha => l.prayerIsha,
      };
