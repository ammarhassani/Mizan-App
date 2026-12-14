import 'package:flutter/material.dart';

import '../tokens.dart';
import 'card_shell.dart';

/// After a gap of a day or more: a warm start. No backlog, no miss count.
class WelcomeCard extends StatelessWidget {
  const WelcomeCard({super.key, required this.look, required this.onBegin});
  final Look look;
  final VoidCallback onBegin;

  @override
  Widget build(BuildContext context) {
    final s = look.s;
    final accent = look.accent(MizanKind.prayer);
    return CardShell(
      key: cardKey,
      look: look,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          look.text(s.newDay, look.t.display, weight: FontWeight.w600),
          look.text(
            s.bismillah,
            look.t.display,
            weight: FontWeight.w600,
            color: accent,
          ),
        ],
      ),
      footer: look.solid(s.begin, accent, onBegin, key: primaryKey),
    );
  }
}
