import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../design/look.dart';

const stopKey = ValueKey('stop');
const stopConfirmKey = ValueKey('stopConfirm');

/// [h] stopped from [today], or from its latest revision's day when that is
/// later: an archived revision, so its cards and alarms go from that day on
/// and every past day and event stays (spec §7.3). The notifications
/// follow the item change.
Future<void> stopItem(WidgetRef ref, ItemHistory h, CivilDate today) {
  final since = h.revisions.last.effectiveFrom;
  return ref
      .read(itemRepositoryProvider)
      .archive(h.id, today.compareTo(since) < 0 ? since : today);
}

/// A quiet "Stop" that asks once, in place: "Stop it from today?", then
/// [onStop], or "Keep it". Never a dialog.
class StopLink extends StatefulWidget {
  const StopLink({super.key, required this.onStop});
  final Future<void> Function() onStop;

  @override
  State<StopLink> createState() => _StopLinkState();
}

class _StopLinkState extends State<StopLink> {
  var _asking = false, _busy = false;

  Future<void> _stop() async {
    if (_busy) return;
    _busy = true;
    try {
      await widget.onStop();
    } catch (e) {
      debugPrint('Mizan: stopping failed: $e');
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), l = context.l10n;
    if (!_asking) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: look.link(
          l.stopItem,
          () => setState(() => _asking = true),
          key: stopKey,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        look.text(l.stopNote, look.t.body),
        look.gap(2),
        look.slab(l.stopFromToday, _stop, key: stopConfirmKey, small: true),
        look.link(l.keepIt, () => setState(() => _asking = false)),
      ],
    );
  }
}
