import 'package:flutter/widgets.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../../app/l10n_ext.dart';
import '../../../design/clay/slab.dart';
import '../../../design/look.dart';
import '../../../design/tokens.dart';
import 'card_input.dart';

/// The queue ends here: "Done until Dhuhr, 11:48" (while Excused, "Done
/// until 11:48"), and nothing behind it (§6.2, red line 9). No Then line
/// repeats it (REVIEW 3). [ask] is the occasional wellbeing question, here
/// and nowhere else.
class EndCard extends StatelessWidget {
  const EndCard(this.queue, {super.key, this.ask});
  final NowQueue queue;
  final Widget? ask;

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
            // While Excused the next prayer is a time alone (red line 10).
            switch (queue.nextPrayer) {
              final p? => context.l10n.endCardUntil(
                context.prayerName(p),
                context.hm(queue.nextPrayerAt),
              ),
              null => context.l10n.doneUntil(context.hm(queue.nextPrayerAt)),
            },
            look.t.hero,
            weight: FontWeight.w600,
            display: true,
          ),
        ],
      ),
      footer: ask ?? const SizedBox.shrink(),
    );
  }
}

/// "Is Mizan helping you or pressuring you?" (§6.17): two plain slabs, the
/// answer ('helps' or 'pressures') kept on the device, and "Not now"
/// ('later'), which sets it aside as long as an answer does. Stats count
/// only the answers.
class WellbeingQuestion extends StatelessWidget {
  const WellbeingQuestion({super.key, required this.onAnswer});
  final ValueChanged<String> onAnswer;

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        look.text(l.wellbeingQuestion, look.t.body),
        look.gap(2),
        even([
          look.slab(l.wellbeingHelps, () => onAnswer('helps')),
          look.slab(l.wellbeingPressures, () => onAnswer('pressures')),
        ], look.gap(2)),
        look.gap(2),
        narrow(look.slab(l.notNow, () => onAnswer('later'))),
      ],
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
