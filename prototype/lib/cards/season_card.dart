import 'package:flutter/widgets.dart';

import '../fixture.dart';
import '../tokens.dart';
import 'card_shell.dart';

/// A Hijri-season card: worship, so the habit's frond (no crescent: the
/// design keeps clear of that cliché), with its source.
class SeasonCard extends StatelessWidget {
  const SeasonCard(this.input, {super.key});
  final CardIn input;

  @override
  Widget build(BuildContext context) {
    final CardIn(:look, :s, :card) = input;
    final def = fixtureSeasons.cards.firstWhere((d) => d.id == card.ref.id);
    return SwipeCard(
      input: input,
      body: look.body(look.mark(MizanKind.habit), s.title(def.title), [
        if (card.optional) s.optional,
        def.references.join(s.ar ? '، ' : ', '),
      ]),
    );
  }
}
