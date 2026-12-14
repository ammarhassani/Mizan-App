import 'package:flutter/material.dart';

import '../tokens.dart';
import 'card_shell.dart';

/// Timed, non-critical intake (a protein shake after the gym): swipe = done.
class IntakeCard extends StatelessWidget {
  const IntakeCard(this.input, {super.key});
  final CardIn input;

  @override
  Widget build(BuildContext context) {
    final accent = input.look.accent(MizanKind.intake);
    return SwipeCard(
      input: input,
      accent: accent,
      body: input.look.body(Mark(MizanKind.intake.shape, accent), input.name, [
        input.timingPhrase,
      ]),
    );
  }
}
