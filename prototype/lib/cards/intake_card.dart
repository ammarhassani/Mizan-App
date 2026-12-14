import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'card_shell.dart';

/// Timed, non-critical intake (a protein shake after the gym): swipe = done.
class IntakeCard extends StatelessWidget {
  const IntakeCard(this.input, {super.key});
  final CardIn input;

  @override
  Widget build(BuildContext context) {
    return SwipeCard(
      input: input,
      body: input.look.body(input.look.mark(MizanKind.intake), input.name, [
        input.timingPhrase,
      ]),
    );
  }
}
