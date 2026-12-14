import 'package:flutter/material.dart';

import '../fixture.dart';
import '../tokens.dart';
import 'card_shell.dart';

/// A Hijri-season card under a crescent, with its source.
class SeasonCard extends StatelessWidget {
  const SeasonCard(this.input, {super.key});
  final CardIn input;

  @override
  Widget build(BuildContext context) {
    final CardIn(:look, :s, :card) = input;
    final def = fixtureSeasons.cards.firstWhere((d) => d.id == card.ref.id);
    final accent = look.accent(MizanKind.habit);
    return SwipeCard(
      input: input,
      accent: accent,
      body: look.body(Mark(null, accent), s.title(def.title), [
        if (card.optional) s.optional,
        def.references.join(s.ar ? '، ' : ', '),
      ]),
    );
  }
}
