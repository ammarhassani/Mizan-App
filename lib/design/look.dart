import 'package:flutter/material.dart';

import 'clay/marks.dart';
import 'clay/slab.dart';
import 'sky.dart';
import 'tokens.dart';

export 'clay/marks.dart' show Mark;

/// Everything an item needs to write itself on the wall: the palette for
/// this brightness and the type roles. Words come in already localized.
class Look {
  const Look(this.t, this.sky, this.brightness, {this.arabic = false});

  /// From the theme: the tokens, its brightness and the locale. Without a
  /// [sky], openings are bare recesses.
  factory Look.of(BuildContext context, {SkyColors? sky}) {
    final t = context.tokens;
    final b = Theme.of(context).brightness;
    final p = t.palette(b);
    return Look(
      t,
      sky ?? SkyColors(p.wallShade, p.wallShade, p.ink),
      b,
      arabic: Localizations.maybeLocaleOf(context)?.languageCode == 'ar',
    );
  }

  final MizanTokens t;
  final SkyColors sky;
  final Brightness brightness;

  /// The UI language is Arabic: every line takes Arabic line heights.
  final bool arabic;

  MizanPalette get pal => t.palette(brightness);
  Color get wall => pal.wall;
  Color get shade => pal.wallShade;
  Color get ink => pal.ink;
  Color get muted => pal.inkSoft;
  Color get accent => pal.accent;
  Color get focus => pal.focus;

  /// The lip of a cut where the light catches it. Derived, not a seventh
  /// token: by day the palest plaster there is (onAccent, the near-white of
  /// a sunlit edge); at night a lamp barely reaches it, so only the shade.
  Color get lit =>
      brightness == Brightness.light ? pal.onAccent : pal.wallShade;

  static final _arabic = RegExp(r'[؀-ۿ]');

  /// [step] for [sample]: Arabic gets taller lines, even inside the English
  /// UI (a user's Arabic item name). [display] sets it in the display face
  /// (Reem Kufi), for prayer names and the one title.
  TextStyle style(
    TypeStep step,
    String sample, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    bool display = false,
  }) {
    final ar = arabic || _arabic.hasMatch(sample);
    return TextStyle(
      fontFamily: display ? t.displayFont : textFont,
      fontFamilyFallback: const [textFont],
      fontSize: step.size,
      height: ar ? step.arabicHeight : step.latinHeight,
      fontWeight: weight,
      // The display face is one variable file: weight is its axis.
      fontVariations: [FontVariation('wght', weight.value.toDouble())],
      fontFeatures: const [FontFeature.tabularFigures()],
      color: color ?? ink,
      decoration: TextDecoration.none,
    );
  }

  Text text(
    String v,
    TypeStep step, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    TextAlign? align,
    bool display = false,
    int? maxLines,
  }) => Text(
    v,
    style: style(step, v, weight: weight, color: color, display: display),
    textAlign: align,
    maxLines: maxLines,
    overflow: maxLines == null ? null : TextOverflow.ellipsis,
  );

  Widget gap(int step) => SizedBox.square(dimension: t.space(step));

  /// [g] cut into the wall.
  Widget glyph(Glyph g, {double size = 28, Color? color}) =>
      Mark(g, color ?? ink, lit: lit, size: size);

  /// [kind]'s mark.
  Widget mark(MizanKind kind, {double size = 28, Color? color}) =>
      glyph(kind.glyph, size: size, color: color);

  /// Mark, the title in the display face, a stronger [lead] line if any,
  /// then quiet lines: every item but prayer's, written on the wall.
  Widget body(
    Widget mark,
    String title,
    List<String?> lines, {
    String? lead,
    List<Widget> extra = const [],
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      mark,
      gap(3),
      text(title, t.hero, weight: FontWeight.w600, display: true),
      if (lead != null) ...[
        gap(2),
        // Stronger by size and ink, not weight: w400 is what the approved
        // prototype rendered (it asked for 500; Readex Pro has 400/600/700
        // and font matching takes 400 first).
        text(lead, t.title),
      ],
      for (final l in lines.nonNulls) ...[
        gap(1),
        text(l, t.body, color: muted),
      ],
      ...extra,
    ],
  );

  /// A carved slab. [accent] is the one primary action on screen; on a
  /// shaded panel the slab stands out by its wall-colored face. Every slab
  /// is outlined in inkSoft: at night the accent face alone is under 3:1
  /// on the wall, its outline is not.
  Widget slab(
    String label,
    VoidCallback onTap, {
    Key? key,
    bool accent = false,
    bool small = false,
    bool fit = false,
    bool? sunk,
  }) {
    final words = Text(
      label,
      textAlign: TextAlign.center,
      maxLines: fit ? 1 : null,
      softWrap: !fit,
      style: style(
        small ? t.secondary : t.body,
        label,
        weight: sunk ?? false ? FontWeight.w700 : FontWeight.w600,
        color: accent ? pal.onAccent : ink,
      ),
    );
    return Slab(
      key: key,
      onTap: onTap,
      fill: accent ? pal.accent : wall,
      pressedFill: accent ? pal.accent : shade,
      // A chosen choice is sunk and outlined in ink: at night the sunk face
      // is lighter than a raised one, so depth alone would not tell.
      edge: sunk ?? false ? ink : muted,
      focus: pal.focus,
      radius: t.radius,
      minHeight: small ? 44 : 52,
      sunk: sunk,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: t.space(small ? 1 : 4),
        vertical: t.space(2),
      ),
      // [fit]: one line that shrinks to the slab, never a word broken.
      child: fit ? FittedBox(fit: BoxFit.scaleDown, child: words) : words,
    );
  }

  /// A quiet link: underlined words, a full-height touch target.
  Widget link(String label, VoidCallback onTap, {Key? key, TypeStep? step}) =>
      Tap(
        key: key,
        onTap: onTap,
        focus: pal.focus,
        radius: t.radius,
        builder: (context, down) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 44),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 1,
            child: Text(
              label,
              style:
                  // Quiet: w400, as the prototype rendered (see [body]).
                  style(
                    step ?? t.secondary,
                    label,
                    color: down ? muted : ink,
                  ).copyWith(
                    decoration: TextDecoration.underline,
                    decorationColor: muted,
                  ),
            ),
          ),
        ),
      );
}
