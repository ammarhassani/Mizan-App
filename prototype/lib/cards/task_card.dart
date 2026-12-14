import 'package:flutter/material.dart';

import '../tokens.dart';
import 'card_shell.dart';

/// A timed task shows its own time and length, never the engine deadline,
/// which includes grace (Q11).
class TaskCard extends StatelessWidget {
  const TaskCard(this.input, {super.key});
  final CardIn input;

  @override
  Widget build(BuildContext context) {
    final accent = input.look.accent(MizanKind.task);
    return SwipeCard(
      input: input,
      accent: accent,
      body: input.look.body(Mark(MizanKind.task.shape, accent), input.name, [
        input.appointment,
      ]),
    );
  }
}
