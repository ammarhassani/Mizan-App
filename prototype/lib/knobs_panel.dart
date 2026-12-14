import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart' show SelectableText, Theme, ThemeMode;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'cards/card_shell.dart';
import 'clay/edges.dart';
import 'clay/slab.dart';
import 'clay/sun_arc.dart';
import 'download_stub.dart' if (dart.library.js_interop) 'download_web.dart';
import 'sky.dart';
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
  /// the Arabic one, and a wall tone writes its walls into both palettes.
  /// Goes through JSON so the knob ranges clamp.
  void setKnobs({
    String? arabicFont,
    Density? density,
    WallTone? wallTone,
    double? motionSpeed,
    double? skyIntensity,
  }) {
    final t = wallTone == null ? tokens : tokens.withWallTone(wallTone);
    tokens = MizanTokens.fromJson({
      ...t.toJson(),
      if (arabicFont != null) ...{
        'arabicFont': arabicFont,
        'latinFont': latinFor[arabicFont]!,
      },
      'density': ?density?.name,
      'motionSpeed': ?motionSpeed,
      'skyIntensity': ?skyIntensity,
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
      'wallTone': tokens.wallTone.name,
      'motionSpeed': tokens.motionSpeed,
      'skyIntensity': tokens.skyIntensity,
      'locale': lang.name,
      'digits': arabicDigits ? 'arabic' : 'western',
      'theme': themeMode.name,
    },
    'exportedAt': now.toIso8601String(),
  };
}

/// The knobs on a plaster sheet over the lower half, the screen still
/// visible above it (no scrim) so the look can be judged while it is tuned.
/// A route of its own: Back, Close or a tap above it closes it.
Future<void> showKnobs(BuildContext context, PrototypeSettings settings) {
  final t = settings.tokens;
  return Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: noScrim,
      barrierLabel: S(settings.lang).close,
      transitionDuration: t.motion(context, t.standard),
      reverseTransitionDuration: t.motion(context, t.quick),
      pageBuilder: (_, _, _) => KnobsPanel(settings),
      transitionsBuilder: (_, a, _, child) => SlideTransition(
        position: Tween(
          begin: const Offset(0, 1),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ),
  );
}

class KnobsPanel extends StatefulWidget {
  const KnobsPanel(this.settings, {super.key});
  final PrototypeSettings settings;

  @override
  State<KnobsPanel> createState() => _KnobsPanelState();
}

class _KnobsPanelState extends State<KnobsPanel> {
  /// The export, once asked for; and whether it has been copied.
  String? _json;
  var _copied = false;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.settings,
    builder: (context, _) {
      final st = widget.settings, t = st.tokens;
      final s = S(st.lang, arabicDigits: st.arabicDigits);
      final b = Theme.of(context).brightness, p = t.palette(b);
      final look = Look(t, SkyColors(p.wallShade, p.wallShade, p.ink), s, b);
      return Directionality(
        textDirection: s.ar ? TextDirection.rtl : TextDirection.ltr,
        child: DefaultTextStyle(
          style: look.style(t.body, ''),
          child: Align(
            alignment: AlignmentDirectional.bottomCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 480,
                maxHeight: MediaQuery.sizeOf(context).height * .5,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ShurafatEdge(look.shade),
                  Flexible(
                    child: ColoredBox(
                      color: look.shade,
                      child: SafeArea(
                        top: false,
                        child: SingleChildScrollView(
                          padding: EdgeInsetsDirectional.fromSTEB(
                            t.space(5),
                            t.space(2),
                            t.space(5),
                            t.space(5),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: look.text(
                                      s.knobsTitle,
                                      t.title,
                                      weight: FontWeight.w600,
                                      display: true,
                                    ),
                                  ),
                                  look.link(
                                    s.close,
                                    () => Navigator.maybePop(context),
                                    key: const ValueKey('knob:close'),
                                  ),
                                ],
                              ),
                              look.gap(3),
                              ..._knobs(look, st),
                              ..._export(look, st, s),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _group(Look look, String label, Widget child) => Padding(
    padding: EdgeInsetsDirectional.only(bottom: look.t.space(4)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        look.text(label, look.t.label, weight: FontWeight.w600),
        look.gap(1),
        child,
      ],
    ),
  );

  /// Carved choices: the chosen one sunk into the panel.
  Widget _choice<T>(
    Look look,
    String name,
    List<(T, String)> options,
    T value,
    void Function(T) pick,
  ) => even([
    for (final (v, label) in options)
      look.slab(
        label,
        () => pick(v),
        key: ValueKey('knob:$name${v is Enum ? v.name : v}'),
        small: true,
        fit: true,
        sunk: v == value,
      ),
  ], look.gap(1));

  /// The sun on its arc, as the scrubber is: [step] a key press.
  Widget _arc(
    Look look,
    String name,
    String label,
    (double, double, double) range,
    double value,
    String Function(double) shown,
    void Function(double) set,
  ) {
    final (min, max, step) = range;
    double at(double v) => v.clamp(min, max);
    return Row(
      children: [
        Expanded(
          child: SunArc(
            key: ValueKey('knob:$name'),
            value: (value - min) / (max - min),
            onChanged: (f) => set(at(min + f * (max - min))),
            onStep: (d) => set(at(value + d * step)),
            sunrise: 0,
            noon: .5,
            sunset: 1,
            ink: look.ink,
            soft: look.ink,
            focus: look.accent,
            label: label,
            valueText: shown(value),
            laterText: shown(at(value + step)),
            earlierText: shown(at(value - step)),
            height: 44,
          ),
        ),
        look.gap(3),
        SizedBox(
          width: 56,
          child: look.text(
            shown(value),
            look.t.secondary,
            align: TextAlign.end,
          ),
        ),
      ],
    );
  }

  List<Widget> _knobs(Look look, PrototypeSettings st) {
    final s = look.s;
    Widget group(String label, Widget child) => _group(look, label, child);
    final t = st.tokens;
    return [
      group(
        s.knobFont,
        _choice(
          look,
          'font',
          [for (final f in arabicFonts) (f, f)],
          t.arabicFont,
          (f) => st.setKnobs(arabicFont: f),
        ),
      ),
      group(
        s.knobDensity,
        _choice(
          look,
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
        s.knobWall,
        _choice(
          look,
          'wallTone',
          [
            (WallTone.mud, s.mud),
            (WallTone.gypsum, s.gypsum),
            (WallTone.redEarth, s.redEarth),
          ],
          t.wallTone,
          (w) => st.setKnobs(wallTone: w),
        ),
      ),
      group(
        s.knobMotion,
        _arc(
          look,
          'motionSpeed',
          s.knobMotion,
          (.5, 1.5, .1),
          t.motionSpeed,
          (v) => '${s.n(v.toStringAsFixed(1))}×',
          (v) => st.setKnobs(motionSpeed: (v * 10).roundToDouble() / 10),
        ),
      ),
      group(
        s.knobSky,
        _arc(
          look,
          'skyIntensity',
          s.knobSky,
          (0, 1, .05),
          t.skyIntensity,
          (v) => s.n(v.toStringAsFixed(2)),
          (v) => st.setKnobs(skyIntensity: (v * 20).roundToDouble() / 20),
        ),
      ),
      group(
        s.knobLocale,
        _choice(
          look,
          'locale',
          // Endonyms: each language names itself, so these are not translated.
          [(Lang.en, 'English'), (Lang.ar, 'العربية')],
          st.lang,
          st.setLang,
        ),
      ),
      group(
        s.knobDigits,
        _choice(
          look,
          'digits',
          [('western', s.western), ('arabic', s.arabicNumerals)],
          st.arabicDigits ? 'arabic' : 'western',
          (d) => st.setDigits(d == 'arabic'),
        ),
      ),
      group(
        s.knobTheme,
        _choice(
          look,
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
    ];
  }

  /// Export: the JSON written out on the panel, Copy (and Download on the
  /// web), and "Copied" beside them once it is.
  List<Widget> _export(Look look, PrototypeSettings st, S s) {
    final t = look.t, json = _json;
    return [
      look.gap(1),
      look.slab(
        s.exportTokens,
        () => setState(() {
          _copied = false;
          _json = json != null
              ? null
              : const JsonEncoder.withIndent(
                  '  ',
                ).convert(st.export(DateTime.now().toUtc()));
        }),
        key: const ValueKey('knob:export'),
      ),
      if (json != null) ...[
        look.gap(3),
        look.text(s.exportHint, t.secondary),
        look.gap(2),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 160),
          child: ColoredBox(
            color: look.wall,
            child: SingleChildScrollView(
              padding: EdgeInsetsDirectional.all(t.space(2)),
              child: SelectableText(
                json,
                textDirection: TextDirection.ltr,
                style: look.style(t.label, json),
              ),
            ),
          ),
        ),
        look.gap(2),
        Row(
          children: [
            look.slab(
              s.copy,
              () async {
                await Clipboard.setData(ClipboardData(text: json));
                if (mounted) setState(() => _copied = true);
              },
              key: const ValueKey('knob:copy'),
              small: true,
            ),
            if (kIsWeb) ...[
              look.gap(2),
              look.slab(
                s.download,
                () => downloadJson('chosen-tokens.json', json),
                key: const ValueKey('knob:download'),
                small: true,
              ),
            ],
            if (_copied) ...[
              look.gap(3),
              Semantics(
                liveRegion: true,
                child: look.text(s.copied, t.secondary),
              ),
            ],
          ],
        ),
      ],
    ];
  }
}
