import 'package:flutter/widgets.dart';

import '../tokens.dart';
import 'card_shell.dart';

/// A timed task shows its own time and length, never the engine deadline,
/// which includes grace (Q11).
class TaskCard extends StatelessWidget {
  const TaskCard(this.input, {super.key});
  final CardIn input;

  @override
  Widget build(BuildContext context) {
    return SwipeCard(
      input: input,
      body: input.look.body(input.look.mark(MizanKind.task), input.name, [
        input.appointment,
      ]),
    );
  }
}
