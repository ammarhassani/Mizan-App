import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show DebugSemanticsDumpOrder;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/design/clay/carved_squares.dart';
import 'package:mizan/design/clay/opening.dart';
import 'package:mizan/design/clay/slab.dart';
import 'package:mizan/design/clay/wheel.dart';
import 'package:mizan/design/look.dart';
import 'package:mizan/design/route.dart';
import 'package:mizan/design/sky.dart';
import 'package:mizan/design/tokens.dart';

final t = MizanTokens.defaults();

/// [child] under the app's plumbing: the tokens, a theme brightness, and
/// optionally reduce motion. A fresh app for each set of these, so no theme
/// animates over from the last pump and no pushed route stays.
Widget host(
  Widget child, {
  Brightness brightness = Brightness.light,
  bool reduceMotion = false,
}) => MaterialApp(
  key: ValueKey((brightness, reduceMotion)),
  theme: ThemeData(brightness: brightness, extensions: [t]),
  builder: (context, nav) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
    child: nav!,
  ),
  home: child,
);

void main() {
  setUpAll(() async {
    for (final (family, dir) in [
      ('Reem Kufi', 'reem_kufi'),
      ('Readex Pro', 'readex_pro'),
    ]) {
      final loader = FontLoader(family);
      for (final f in Directory('assets/fonts/$dir').listSync()) {
        if (f is File && f.path.endsWith('.ttf')) {
          loader.addFont(
            Future.value(ByteData.sublistView(f.readAsBytesSync())),
          );
        }
      }
      await loader.load();
    }
  });

  test("a wheel's values off the middle hold 3:1 on the wall, both themes "
      '(M7)', () {
    final t = MizanTokens.defaults();
    for (final b in Brightness.values) {
      final p = t.palette(b);
      final faint = Color.lerp(p.wall, p.ink, kWheelOffOpacity)!;
      expect(contrast(faint, p.wall), greaterThanOrEqualTo(3), reason: b.name);
    }
  });

  testWidgets('a slab is a button that answers a tap, Enter and Space', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final p = t.light;
    var taps = 0;
    await tester.pumpWidget(
      host(
        Center(
          child: Slab(
            onTap: () => taps++,
            fill: p.wall,
            pressedFill: p.wallShade,
            edge: p.inkSoft,
            focus: p.focus,
            child: const Text('Done'),
          ),
        ),
      ),
    );
    expect(
      tester.getSemantics(find.byType(Slab)),
      isSemantics(isButton: true, hasTapAction: true, isFocusable: true),
    );
    await tester.tap(find.byType(Slab));
    expect(taps, 1);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(taps, 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    expect(taps, 3);
    handle.dispose();
  });

  testWidgets('every mark is painted, never set from an icon font', (
    tester,
  ) async {
    for (final g in Glyph.values) {
      await tester.pumpWidget(
        host(Center(child: Mark(g, t.light.ink, lit: t.light.onAccent))),
      );
      final mark = find.byType(Mark);
      expect(tester.getSize(mark), const Size.square(28), reason: g.name);
      expect(
        tester.renderObject(
          find.descendant(of: mark, matching: find.byType(CustomPaint)),
        ),
        isNot(paintsNothing),
        reason: g.name,
      );
      expect(
        find.descendant(
          of: mark,
          matching: find.byWidgetPredicate(
            (w) => w is Icon || w is Text || w is RichText,
          ),
        ),
        findsNothing,
        reason: g.name,
      );
    }
  });

  testWidgets('the prayer name keeps a margin inside its opening', (
    tester,
  ) async {
    const name = 'العشاء';
    const skyKey = ValueKey('sky');
    for (final scale in [1.0, 2.0]) {
      // Three fifths of a 375 phone beside the English name; the whole
      // width in Arabic.
      for (final size in [const Size(196, 260), const Size(327, 300)]) {
        await tester.pumpWidget(
          host(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: Center(
                child: SizedBox.fromSize(
                  size: size,
                  child: Builder(
                    builder: (context) {
                      final look = Look.of(context);
                      return PrayerOpening(
                        skyKey: skyKey,
                        sky: look.sky,
                        wall: look.wall,
                        reveal: look.shade,
                        lit: look.lit,
                        seam: look.muted,
                        duration: Duration.zero,
                        child: Text(
                          name,
                          style: look.style(
                            t.prayerName,
                            name,
                            weight: FontWeight.w500,
                            color: look.sky.onSky,
                            display: true,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );
        final sky = tester.getRect(find.byKey(skyKey));
        final r = tester.getRect(find.text(name));
        final why = '${scale}x $size: $r in $sky';
        expect(r.left, greaterThan(sky.left + sky.width * .1), reason: why);
        expect(r.right, lessThan(sky.right - sky.width * .1), reason: why);
        expect(r.top, greaterThanOrEqualTo(sky.top), reason: why);
        expect(r.bottom, lessThanOrEqualTo(sky.bottom), reason: why);
      }
    }
  });

  testWidgets('the accent slab is outlined in inkSoft, both themes', (
    tester,
  ) async {
    for (final b in Brightness.values) {
      late Slab slab;
      await tester.pumpWidget(
        host(
          brightness: b,
          Builder(
            builder: (context) {
              slab =
                  Look.of(context).slab('Prayed', () {}, accent: true) as Slab;
              return const SizedBox();
            },
          ),
        ),
      );
      final p = t.palette(b);
      expect(slab.fill, p.accent, reason: b.name);
      expect(slab.edge, p.inkSoft, reason: b.name);
      expect(slab.focus, p.focus, reason: b.name);
    }
    // The night accent itself is the design's: under 3:1 on the wall.
    expect(contrast(t.dark.accent, t.dark.wall), lessThan(3));
  });

  const page = ValueKey('page');

  /// The home's context, in an app with or without reduce motion.
  Future<BuildContext> home(WidgetTester tester, {bool reduce = false}) async {
    late BuildContext context;
    await tester.pumpWidget(
      host(
        reduceMotion: reduce,
        Builder(
          builder: (c) {
            context = c;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    return context;
  }

  double dy(WidgetTester tester) => tester.getTopLeft(find.byKey(page)).dy;

  testWidgets('a page rises 24 px as it fades in (enter), and sinks as it '
      'fades out (exit)', (tester) async {
    final context = await home(tester);
    Navigator.of(context).push(
      ClayRoute<void>(
        context,
        builder: (_) => const SizedBox.expand(key: page),
      ),
    );
    await tester.pump();
    await tester.pump(t.standard ~/ 4);
    // A quarter of the time in: the enter curve, in time.
    expect(dy(tester), closeTo(24 * (1 - t.enter.transform(.25)), .5));
    final fade = tester.widget<FadeTransition>(
      find
          .ancestor(of: find.byKey(page), matching: find.byType(FadeTransition))
          .first,
    );
    expect(fade.opacity.value, inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(dy(tester), 0);

    Navigator.of(context).pop();
    await tester.pump();
    await tester.pump(t.standard ~/ 4);
    // A quarter of the way out: the exit curve, in time.
    expect(dy(tester), closeTo(24 * t.exit.transform(.25), .5));
    await tester.pumpAndSettle();
    expect(find.byKey(page), findsNothing);
  });

  testWidgets('with reduce motion a page arrives and leaves at once', (
    tester,
  ) async {
    final context = await home(tester, reduce: true);
    final route = ClayRoute<void>(
      context,
      builder: (_) => const SizedBox.expand(key: page),
    );
    Navigator.of(context).push(route);
    await tester.pump();
    expect(route.animation!.status, AnimationStatus.completed);
    expect(dy(tester), 0);
    Navigator.of(context).pop();
    await tester.pump();
    expect(find.byKey(page), findsNothing);
  });

  testWidgets('the text face is only asked for the weights it bundles', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        Builder(
          builder: (context) {
            final look = Look.of(context);
            return Column(
              children: [
                look.body(look.mark(MizanKind.task), 'Title', [
                  'Line',
                ], lead: 'Lead'),
                look.link('Link', () {}),
                look.slab('Done', () {}),
                look.slab('Chosen', () {}, sunk: true),
              ],
            );
          },
        ),
      ),
    );
    // pubspec.yaml bundles Readex Pro at 400, 600 and 700 only; any other
    // weight falls back to one of those (CSS matching) and misleads.
    final texts = tester.widgetList<Text>(find.byType(Text));
    expect(texts, hasLength(6));
    for (final text in texts) {
      final style = text.style!;
      if (style.fontFamily != textFont) continue;
      expect(
        style.fontWeight,
        isIn([FontWeight.w400, FontWeight.w600, FontWeight.w700]),
        reason: text.data,
      );
    }
  });

  testWidgets('carved squares: seven to a row from where reading starts, a '
      'done unit filled, any other carved and outlined in ink (on the shade '
      'only ink reads), both themes', (tester) async {
    for (final (p, dir) in [
      for (final p in [t.light, t.dark])
        for (final dir in TextDirection.values) (p, dir),
    ]) {
      await tester.pumpWidget(
        Directionality(
          textDirection: dir,
          child: Center(
            child: CarvedSquares(
              [true, false, ...List.filled(6, true)],
              fill: p.ink,
              recess: p.wallShade,
            ),
          ),
        ),
      );
      final f = find.byType(CarvedSquares);
      // 8 units: two rows, seven across (20 px squares, 4 px apart).
      expect(tester.getSize(f), const Size(164, 44));
      final ltr = dir == TextDirection.ltr;
      Rect at(double x, double y) =>
          Rect.fromLTWH(ltr ? x : 164 - x - 20, y, 20, 20);
      expect(
        find.descendant(of: f, matching: find.byType(CustomPaint)),
        paints
          ..rect(rect: at(0, 0), color: p.ink)
          ..rect(rect: at(24, 0), color: p.wallShade)
          ..rect(rect: at(24, 0).deflate(.5), color: p.ink)
          ..rect(rect: at(48, 0), color: p.ink),
      );
    }
  });

  testWidgets('clock wheels read hour then minute, in Arabic too, with no '
      'stop on the colon (a11y walk)', (tester) async {
    final handle = tester.ensureSemantics();
    for (final dir in TextDirection.values) {
      await tester.pumpWidget(
        Directionality(
          textDirection: dir,
          // A screen's node, reading in [dir].
          child: Semantics(
            container: true,
            textDirection: dir,
            child: ClockWheels(
              hour: 9,
              minute: 0,
              onChanged: (_, _) {},
              hourName: 'Hour',
              minuteName: 'Minute',
              digits: (s) => s,
              style: const TextStyle(fontSize: 18),
              recess: t.light.wallShade,
              edge: t.light.inkSoft,
            ),
          ),
        ),
      );
      final wheels = tester
          .getSemantics(find.byType(ClockWheels))
          .debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder);
      expect(
        [for (final n in wheels) n.label],
        ['Hour', 'Minute'],
        reason: '$dir',
      );
    }
    handle.dispose();
  });
}
