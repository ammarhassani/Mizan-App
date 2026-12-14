import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../../app/l10n_ext.dart';
import '../../../design/look.dart';
import '../../../design/tokens.dart';
import 'card_input.dart';

/// The queue ends here: "Done until Dhuhr, 11:48", and nothing behind it
/// (§6.2, red line 9). No Then line repeats it (REVIEW 3).
class EndCard extends StatelessWidget {
  const EndCard(this.queue, {super.key});
  final NowQueue queue;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context);
    return CardShell(
      key: cardKey,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          look.mark(MizanKind.prayer, color: look.muted),
          look.gap(3),
          look.text(
            context.l10n.endCardUntil(
              context.prayerName(queue.nextPrayer),
              context.hm(queue.nextPrayerAt),
            ),
            look.t.hero,
            weight: FontWeight.w600,
            display: true,
          ),
        ],
      ),
      footer: const SizedBox.shrink(),
    );
  }
}

/// After a gap of a day or more: a warm start. No backlog, no count.
class WelcomeCard extends StatelessWidget {
  const WelcomeCard({super.key, required this.onBegin});
  final VoidCallback onBegin;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), l = context.l10n;
    return CardShell(
      key: cardKey,
      body: look.text(
        l.welcomeBack,
        look.t.hero,
        weight: FontWeight.w600,
        display: true,
      ),
      footer: narrow(
        look.slab(l.begin, onBegin, key: primaryKey, accent: true),
      ),
    );
  }
}
