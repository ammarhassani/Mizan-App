import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'download_stub.dart' if (dart.library.js_interop) 'download_web.dart';
import 'strings.dart';
import 'tokens.dart';

/// Everything the owner tunes live: the tokens plus the app-level switches.
class PrototypeSettings extends ChangeNotifier {
  PrototypeSettings({
    MizanTokens? tokens,
    this.lang = Lang.en,
    bool? arabicDigits,
    this.themeMode = ThemeMode.system,
  }) : tokens = tokens ?? MizanTokens.defaults(),
       arabicDigits = arabicDigits ?? lang == Lang.ar;

  MizanTokens tokens;
  Lang lang;
  bool arabicDigits;
  ThemeMode themeMode;

  /// Changes token knobs (a null keeps the value); the Latin font follows
  /// the Arabic one. Goes through JSON so the knob ranges clamp.
  void setKnobs({
    String? arabicFont,
    Density? density,
    double? cardRadius,
    double? motionSpeed,
    double? skyIntensity,
    CardStyle? cardStyle,
  }) {
    tokens = MizanTokens.fromJson({
      ...tokens.toJson(),
      if (arabicFont != null) ...{
        'arabicFont': arabicFont,
        'latinFont': latinFor[arabicFont]!,
      },
      'density': ?density?.name,
      'cardRadius': ?cardRadius,
      'motionSpeed': ?motionSpeed,
      'skyIntensity': ?skyIntensity,
      'cardStyle': ?cardStyle?.name,
    });
    notifyListeners();
  }

  /// Digits follow a language switch, and can then be set on their own.
  void setLang(Lang l) {
    lang = l;
    arabicDigits = l == Lang.ar;
    notifyListeners();
  }

  void setDigits(bool arabic) {
    arabicDigits = arabic;
    notifyListeners();
  }

  void setTheme(ThemeMode m) {
    themeMode = m;
    notifyListeners();
  }

  /// What plan 04 reads: `Docs/prototype/chosen-tokens.json`.
  Map<String, Object?> export(DateTime now) => {
    'tokens': tokens.toJson(),
    'knobs': {
      'arabicFont': tokens.arabicFont,
      'latinFont': tokens.latinFont,
      'density': tokens.density.name,
      'cardRadius': tokens.cardRadius,
      'motionSpeed': tokens.motionSpeed,
      'skyIntensity': tokens.skyIntensity,
      'cardStyle': tokens.cardStyle.name,
      'locale': lang.name,
      'digits': arabicDigits ? 'arabic' : 'western',
      'theme': themeMode.name,
    },
    'exportedAt': now.toIso8601String(),
  };
}

/// A bottom sheet with the cards still visible above it: no scrim, so the
/// look can be judged while it is tuned.
Future<void> showKnobs(BuildContext context, PrototypeSettings settings) =>
    showModalBottomSheet<void>(
      context: context,
      barrierColor: noScrim,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .5,
      ),
      builder: (_) => KnobsPanel(settings),
    );

class KnobsPanel extends StatelessWidget {
  const KnobsPanel(this.settings, {super.key});
  final PrototypeSettings settings;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: settings,
    builder: (context, _) {
      final st = settings, t = st.tokens;
      final s = S(st.lang, arabicDigits: st.arabicDigits);
      final text = Theme.of(context).textTheme;
      Widget group(String label, Widget child) => Padding(
        padding: const EdgeInsetsDirectional.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: text.labelLarge),
            child,
          ],
        ),
      );
      Widget choice<T>(
        String name,
        List<(T, String)> options,
        T value,
        void Function(T) pick,
      ) => Wrap(
        spacing: 8,
        children: [
          for (final (v, label) in options)
            ChoiceChip(
              key: ValueKey('knob:$name${v is Enum ? v.name : v}'),
              label: Text(label),
              selected: v == value,
              onSelected: (_) => pick(v),
            ),
        ],
      );
      Widget slider(
        String name,
        double value,
        double min,
        double max,
        String shown,
        void Function(double) set,
      ) => Row(
        children: [
          Expanded(
            child: Slider(
              key: ValueKey('knob:$name'),
              value: value,
              min: min,
              max: max,
              onChanged: set,
            ),
          ),
          SizedBox(width: 48, child: Text(shown, textAlign: TextAlign.end)),
        ],
      );
      return SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.knobsTitle, style: text.titleLarge),
            const SizedBox(height: 16),
            group(
              s.knobFont,
              choice(
                'font',
                [for (final f in arabicFonts) (f, f)],
                t.arabicFont,
                (f) => st.setKnobs(arabicFont: f),
              ),
            ),
            group(
              s.knobDensity,
              choice(
                'density',
                [
                  (Density.compact, s.compact),
                  (Density.regular, s.regular),
                  (Density.airy, s.airy),
                ],
                t.density,
                (d) => st.setKnobs(density: d),
              ),
            ),
            group(
              s.knobRadius,
              slider(
                'cardRadius',
                t.cardRadius,
                8,
                32,
                s.n(t.cardRadius.round()),
                (v) => st.setKnobs(cardRadius: v.roundToDouble()),
              ),
            ),
            group(
              s.knobMotion,
              slider(
                'motionSpeed',
                t.motionSpeed,
                .5,
                1.5,
                '${s.n(t.motionSpeed.toStringAsFixed(1))}×',
                (v) => st.setKnobs(motionSpeed: (v * 10).roundToDouble() / 10),
              ),
            ),
            group(
              s.knobSky,
              slider(
                'skyIntensity',
                t.skyIntensity,
                0,
                1,
                s.n(t.skyIntensity.toStringAsFixed(2)),
                (v) => st.setKnobs(skyIntensity: (v * 20).roundToDouble() / 20),
              ),
            ),
            group(
              s.knobCard,
              choice(
                'cardStyle',
                [
                  (CardStyle.solid, s.solid),
                  (CardStyle.glass, s.glass),
                  (CardStyle.outline, s.outlined),
                ],
                t.cardStyle,
                (c) => st.setKnobs(cardStyle: c),
              ),
            ),
            group(
              s.knobLocale,
              choice(
                'locale',
                // Endonyms: each language names itself, so these are not translated.
                [(Lang.en, 'English'), (Lang.ar, 'العربية')],
                st.lang,
                st.setLang,
              ),
            ),
            group(
              s.knobDigits,
              choice(
                'digits',
                [('western', s.western), ('arabic', s.arabicNumerals)],
                st.arabicDigits ? 'arabic' : 'western',
                (d) => st.setDigits(d == 'arabic'),
              ),
            ),
            group(
              s.knobTheme,
              choice(
                'theme',
                [
                  (ThemeMode.light, s.light),
                  (ThemeMode.dark, s.dark),
                  (ThemeMode.system, s.system),
                ],
                st.themeMode,
                st.setTheme,
              ),
            ),
            FilledButton.icon(
              key: const ValueKey('knob:export'),
              onPressed: () => _export(context, st, s),
              icon: const Icon(Icons.ios_share),
              label: Text(s.exportTokens),
            ),
          ],
        ),
      );
    },
  );

  void _export(BuildContext context, PrototypeSettings st, S s) {
    final json = const JsonEncoder.withIndent(
      '  ',
    ).convert(st.export(DateTime.now().toUtc()));
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(s.exportTokens),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(s.exportHint),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: SelectableText(
                    json,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('knob:copy'),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: json));
              if (context.mounted) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(s.copied)));
              }
            },
            child: Text(s.copy),
          ),
          if (kIsWeb)
            TextButton(
              key: const ValueKey('knob:download'),
              onPressed: () => downloadJson('chosen-tokens.json', json),
              child: Text(s.download),
            ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.close),
          ),
        ],
      ),
    );
  }
}
