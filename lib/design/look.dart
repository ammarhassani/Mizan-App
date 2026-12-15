import 'package:flutter/material.dart';

import 'clay/field.dart';
import 'clay/marks.dart';
import 'clay/slab.dart';
import 'clay/wheel.dart';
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
    bool toggle = false,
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
      toggle: toggle,
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: t.space(small ? 1 : 4),
        vertical: t.space(2),
      ),
      // [fit]: one line that shrinks to the slab, never a word broken.
      child: fit ? FittedBox(fit: BoxFit.scaleDown, child: words) : words,
    );
  }

  /// Carved choices: each of [options] a slab, the [chosen] ones sunk.
  /// [keyOf] keys each slab by its value.
  Widget choices<T>(
    List<(T, String)> options,
    bool Function(T) chosen,
    ValueChanged<T> onPick, {
    Key Function(T)? keyOf,
  }) => Wrap(
    spacing: t.space(2),
    runSpacing: t.space(2),
    children: [
      for (final (v, label) in options)
        slab(
          label,
          () => onPick(v),
          key: keyOf?.call(v),
          small: true,
          sunk: chosen(v),
        ),
    ],
  );

  /// A switch: [label] on a slab, sunk while [on].
  Widget toggle(String label, bool on, VoidCallback onTap, {Key? key}) =>
      slab(label, onTap, key: key, small: true, sunk: on, toggle: true);

  /// A recess to type into, [label] above it.
  Widget field(
    String label,
    String initial,
    ValueChanged<String> onChanged, {
    Key? key,
    bool number = false,
  }) => ClayField(
    key: key,
    label: label,
    initial: initial,
    onChanged: onChanged,
    number: number,
    style: style(t.body, initial),
    labelStyle: style(t.secondary, label, color: muted),
    // On the shade only ink reads (MizanPalette.ink).
    fill: shade,
    edge: muted,
    focus: focus,
    radius: t.radius,
  );

  /// A wheel of [count] values named [name], [label] writing each.
  Widget wheel({
    required int count,
    required int value,
    required String Function(int) label,
    required ValueChanged<int> onChanged,
    required String name,
    Key? key,
  }) => ClayWheel(
    key: key,
    count: count,
    value: value,
    label: label,
    onChanged: onChanged,
    name: name,
    style: style(t.body, label(value), weight: FontWeight.w600),
    recess: shade,
    edge: muted,
    radius: t.radius,
  );

  /// A clock time on two wheels, [digits] writing each number.
  Widget clock(
    int hour,
    int minute,
    void Function(int hour, int minute) onChanged, {
    required String hourName,
    required String minuteName,
    required String Function(String) digits,
    Key? key,
  }) => ClockWheels(
    key: key,
    hour: hour,
    minute: minute,
    onChanged: onChanged,
    hourName: hourName,
    minuteName: minuteName,
    digits: digits,
    style: style(t.body, '00', weight: FontWeight.w600),
    recess: shade,
    edge: muted,
    radius: t.radius,
  );

  /// A place to go: [g] cut into the wall, then [label]; pressed, the row
  /// sinks into the wall's shade.
  Widget row(Glyph g, String label, VoidCallback onTap, {Key? key}) => Tap(
    key: key,
    onTap: onTap,
    focus: focus,
    radius: t.radius,
    builder: (context, down) => DecoratedBox(
      decoration: BoxDecoration(
        color: down ? shade : wall,
        borderRadius: BorderRadius.circular(t.radius),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: t.space(2),
          vertical: t.space(3),
        ),
        child: Row(
          children: [
            glyph(g),
            gap(4),
            Expanded(child: text(label, t.title)),
          ],
        ),
      ),
    ),
  );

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
