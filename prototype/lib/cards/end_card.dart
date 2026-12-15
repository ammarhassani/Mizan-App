import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../tokens.dart';
import 'card_shell.dart';

/// The queue ends here: "Done until Maghrib", and nothing behind it (§6.2,
/// red line 9). The Then line under the band says when Maghrib begins, and
/// Today's list is a link there.
class EndCard extends StatelessWidget {
  const EndCard({super.key, required this.look, required this.queue});
  final Look look;
  final NowQueue queue;

  @override
  Widget build(BuildContext context) => CardShell(
    key: cardKey,
    look: look,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        look.mark(MizanKind.prayer, color: look.muted),
        look.gap(3),
        look.text(
          // ponytail: no Excused on the prototype's Now, so always named.
          look.s.doneUntil(queue.nextPrayer!),
          look.t.hero,
          weight: FontWeight.w600,
          display: true,
        ),
      ],
    ),
    footer: const SizedBox.shrink(),
  );
}
