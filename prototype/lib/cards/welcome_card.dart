import 'package:flutter/widgets.dart';

import 'card_shell.dart';

/// After a gap of a day or more: a warm start. No backlog, no miss count.
class WelcomeCard extends StatelessWidget {
  const WelcomeCard({super.key, required this.look, required this.onBegin});
  final Look look;
  final VoidCallback onBegin;

  @override
  Widget build(BuildContext context) {
    final s = look.s, t = look.t;
    return CardShell(
      key: cardKey,
      look: look,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          look.text(s.newDay, t.hero, weight: FontWeight.w600, display: true),
          look.text(
            s.bismillah,
            t.hero,
            weight: FontWeight.w600,
            display: true,
          ),
        ],
      ),
      footer: narrow(
        look.slab(s.begin, onBegin, key: primaryKey, accent: true),
      ),
    );
  }
}
