import 'package:flutter/material.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../tokens.dart';
import 'card_shell.dart';

/// The queue ends here: "Done until Maghrib · 17:06", what is left on
/// Today's list as a count, and nothing behind it (§6.2, red line 9).
class EndCard extends StatelessWidget {
  const EndCard({
    super.key,
    required this.look,
    required this.queue,
    required this.onOpenList,
    required this.onSeeDay,
  });
  final Look look;
  final NowQueue queue;
  final VoidCallback onOpenList, onSeeDay;

  @override
  Widget build(BuildContext context) {
    final s = look.s;
    final open = queue.todaysList.openCount;
    return CardShell(
      key: cardKey,
      look: look,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Mark(MizanKind.prayer.shape, look.accent(MizanKind.prayer)),
          look.gap(5),
          look.text(
            s.doneUntil(queue.nextPrayer, queue.nextPrayerAt),
            look.t.display,
            weight: FontWeight.w600,
          ),
        ],
      ),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (open > 0) ...[
            look.outline(s.leftOnList(open), onOpenList, key: primaryKey),
            look.quiet(s.seeWholeDay, onSeeDay),
          ] else
            look.outline(s.seeWholeDay, onSeeDay, key: primaryKey),
        ],
      ),
    );
  }
}
