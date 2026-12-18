import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/l10n_ext.dart';
import '../../design/look.dart';
import '../../l10n/app_localizations.dart';
import '../../services/platform_service.dart';
import '../wall.dart';

const batteryKey = ValueKey('reliability-battery');
const batteryFallbackKey = ValueKey('reliability-fallback');

/// The steps for a phone made by [maker] (`Build.MANUFACTURER`), one a line.
String batterySteps(AppLocalizations l, String maker) =>
    switch (maker.toLowerCase()) {
      'samsung' => l.batteryStepsSamsung,
      'xiaomi' || 'redmi' || 'poco' => l.batteryStepsXiaomi,
      'huawei' || 'honor' => l.batteryStepsHuawei,
      'oneplus' || 'oppo' || 'realme' => l.batteryStepsOneplus,
      'vivo' => l.batteryStepsVivo,
      _ => l.batteryStepsGeneric,
    };

/// Reminders not arriving (Android): plain steps for this phone's maker and
/// one slab to its battery settings. No new permission (plan 06).
class ReliabilityScreen extends ConsumerStatefulWidget {
  const ReliabilityScreen({super.key});

  @override
  ConsumerState<ReliabilityScreen> createState() => _ReliabilityState();
}

class _ReliabilityState extends ConsumerState<ReliabilityScreen> {
  late final _maker = ref.read(platformServiceProvider).manufacturer();

  /// The settings did not open: one quiet line says where they are.
  var _fallback = false;

  Future<void> _open() async {
    final ok = await ref.read(platformServiceProvider).openBatterySettings();
    if (mounted) setState(() => _fallback = !ok);
  }

  @override
  Widget build(BuildContext context) {
    final look = Look.of(context), t = look.t, l = context.l10n;
    return FutureBuilder(
      future: _maker,
      builder: (context, maker) => WallScreen(
        children: [
          look.text(l.reliabilityTitle, t.title, weight: FontWeight.w600),
          look.gap(2),
          look.text(l.reliabilityIntro, t.body),
          // Until the maker is known, no steps: never the wrong phone's.
          if (maker.data case final m?)
            for (final s in batterySteps(l, m).split('\n')) ...[
              look.gap(4),
              look.text(s, t.body),
            ],
          look.gap(6),
          look.slab(l.batteryOpen, _open, key: batteryKey, accent: true),
          if (_fallback) ...[
            look.gap(2),
            KeyedSubtree(
              key: batteryFallbackKey,
              child: look.text(
                l.batteryFallback,
                t.secondary,
                color: look.muted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
