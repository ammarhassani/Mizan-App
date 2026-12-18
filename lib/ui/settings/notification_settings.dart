import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/ui_providers.dart';
import '../../design/look.dart';
import '../../design/route.dart';
import '../../services/adhan_sounds.dart';
import '../wall.dart';
import 'reliability_screen.dart';
import 'settings_screen.dart';

const notificationsOffKey = ValueKey('notifications-off');
const exactAlarmsKey = ValueKey('notifications-exact');
const axiomReminderKey = ValueKey('notifications-axiom');
const digestsFullKey = ValueKey('notifications-digests-full');
const reliabilityRowKey = ValueKey('notifications-reliability');
Key adhanKey(PrayerId p) => ValueKey('notifications-adhan-${p.name}');
Key adhanSoundKey(String id) => ValueKey('notifications-adhan-sound-$id');
Key digestKey(PrayerId p) => ValueKey('notifications-digest-${p.name}');

/// Notifications (spec §6.14): adhan per prayer, the digests and the
/// commitment reminder. The first adhan switched on asks for notifications
/// (first need); after that nothing asks again. Denied, the switches keep
/// their place and one quiet line says so; exact alarms refused (Android),
/// one notice offers the system setting (Review Focus 3).
class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsState();
}

class _NotificationSettingsState
    extends ConsumerState<NotificationSettingsScreen> {
  var _granted = true, _exact = true, _asked = false;

  /// A fourth digest was refused: one quiet line says why.
  var _full = false;

  /// Back from the system settings, the state may have changed.
  late final _life = AppLifecycleListener(onResume: _refresh);

  @override
  void initState() {
    super.initState();
    _life;
    _refresh();
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    try {
      final svc = ref.read(notificationServiceProvider);
      final granted = await svc.permissionGranted();
      final exact = await svc.exactAlarmsAllowed();
      final asked = await ref
          .read(settingsRepositoryProvider)
          .notificationsAsked();
      if (mounted) {
        setState(() {
          _granted = granted;
          _exact = exact;
          _asked = asked;
        });
      }
    } catch (e) {
      debugPrint('Mizan: reading the notification state failed: $e');
    }
  }

  Future<void> _adhan(PrayerId p) async {
    var on = false;
    await editPrefs(ref, (x) {
      on = !(x.adhan[p] ?? false);
      return x.copyWith(adhan: {...x.adhan, p: on});
    });
    try {
      if (on &&
          !await ref.read(settingsRepositoryProvider).notificationsAsked()) {
        await ref.read(notificationSchedulerProvider).ensurePermission();
      }
    } catch (e) {
      debugPrint('Mizan: asking for notifications failed: $e');
    }
    await _refresh();
  }

  /// A digest after [p] on or off. A fourth is refused: nothing written,
  /// one quiet line.
  void _digest(PrayerId p, NotificationPrefs shown) {
    final on = !shown.digestAfter.contains(p);
    final full = on && shown.digestAfter.length >= kMaxDigestsPerDay;
    setState(() => _full = full);
    if (full) return;
    editPrefs(
      ref,
      (x) => x.copyWith(
        digestAfter: [
          for (final q in PrayerId.values)
            if (q == p ? on : x.digestAfter.contains(q)) q,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = ref.watch(notificationPrefsProvider).value;
    final items = ref.watch(itemsProvider).value;
    final sounds = ref.watch(adhanSoundsProvider);
    if (prefs == null || items == null) return const WallScreen(children: []);
    final look = Look.of(context), t = look.t, l = context.l10n;
    final critical = items.values.any(
      (h) => h.latest.critical && !h.latest.archived,
    );
    Widget wrap(List<Widget> c) =>
        Wrap(spacing: t.space(2), runSpacing: t.space(2), children: c);
    Widget quiet(String v, {Key? key}) => KeyedSubtree(
      key: key,
      child: look.text(v, t.secondary, color: look.muted),
    );

    return WallScreen(
      children: [
        look.text(l.settingsNotifications, t.title, weight: FontWeight.w600),
        if (_asked && !_granted) ...[
          look.gap(2),
          quiet(l.notificationsOffLine, key: notificationsOffKey),
        ],
        if (!_exact && (critical || prefs.adhan.containsValue(true))) ...[
          look.gap(4),
          look.text(l.exactNotice, t.body),
          look.gap(2),
          look.slab(
            l.exactAllow,
            () async {
              await ref.read(notificationServiceProvider).requestExactAlarms();
              await _refresh();
            },
            key: exactAlarmsKey,
            small: true,
          ),
        ],
        look.gap(6),
        look.text(l.adhanTitle, t.body, weight: FontWeight.w600),
        look.gap(2),
        wrap([
          for (final p in PrayerId.values)
            look.toggle(
              context.prayerName(p),
              prefs.adhan[p] ?? false,
              () => _adhan(p),
              key: adhanKey(p),
            ),
        ]),
        // Only cleared sounds (adhanSoundsProvider) are ever offered.
        if (sounds.isNotEmpty && prefs.adhan.containsValue(true)) ...[
          look.gap(4),
          look.text(l.adhanSoundTitle, t.body, weight: FontWeight.w600),
          look.gap(2),
          look.choices<String>(
            [
              ('default', l.adhanSoundDefault),
              for (final s in sounds) (s.id, s.id),
            ],
            (id) => id == resolveAdhanSound(prefs.adhanSound, sounds),
            (id) => editPrefs(ref, (x) => x.copyWith(adhanSound: id)),
            keyOf: adhanSoundKey,
          ),
        ],
        look.gap(6),
        look.text(l.digestsTitle, t.body, weight: FontWeight.w600),
        look.gap(1),
        quiet(l.digestsHint),
        look.gap(2),
        wrap([
          for (final p in PrayerId.values)
            look.toggle(
              context.prayerName(p),
              prefs.digestAfter.contains(p),
              () => _digest(p, prefs),
              key: digestKey(p),
            ),
        ]),
        if (_full) ...[look.gap(2), quiet(l.digestsFull, key: digestsFullKey)],
        look.gap(6),
        look.toggle(
          l.axiomReminder,
          prefs.axiomStartReminder,
          () => editPrefs(
            ref,
            (x) => x.copyWith(axiomStartReminder: !x.axiomStartReminder),
          ),
          key: axiomReminderKey,
        ),
        // Battery savers that hold reminders back are an Android matter.
        if (defaultTargetPlatform == TargetPlatform.android) ...[
          look.gap(6),
          look.link(
            l.reliabilityTitle,
            () => Navigator.push(
              context,
              ClayRoute<void>(
                context,
                builder: (_) => const ReliabilityScreen(),
              ),
            ),
            key: reliabilityRowKey,
          ),
        ],
      ],
    );
  }
}
