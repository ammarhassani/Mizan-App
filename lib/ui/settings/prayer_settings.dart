import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../design/clay/slab.dart' show even;
import '../../design/look.dart';
import '../wall.dart';
import 'settings_screen.dart';

const jumuahKey = ValueKey('prayer-jumuah');
const combineKey = ValueKey('prayer-combine');
const anchorsOnlyKey = ValueKey('prayer-anchors-only');
const quranExcusedKey = ValueKey('prayer-quran-excused');
const hanafiNoteKey = ValueKey('prayer-hanafi-note');
Key methodKey(CalcMethod m) => ValueKey('prayer-method-${m.name}');
Key asrKey(AsrMadhab a) => ValueKey('prayer-asr-${a.name}');
Key highLatKey(HighLatRule r) => ValueKey('prayer-highlat-${r.name}');
Key stayKey(TravelStayRule r) => ValueKey('prayer-stay-${r.name}');
Key weekStartKey(int day) => ValueKey('prayer-week-$day');

/// [p]'s minutes move one at a time, [step] being -1 or 1.
Key adjustKey(PrayerId p, int step) =>
    ValueKey('prayer-adjust-${p.name}-$step');

/// A prayer time moves at most this many minutes either way.
const maxAdjust = 30;

/// Prayer settings (spec §6.4): how times are worked out, and how prayers
/// sit in the day. Every change is saved at once and the notifications
/// re-planned. Shows what is in use: the fallback if the saved ones cannot
/// be read.
class PrayerSettingsScreen extends ConsumerWidget {
  const PrayerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(dayClockProvider).value?.settings;
    if (s == null) return const WallScreen(children: []);
    final look = Look.of(context), t = look.t, l = context.l10n, n = context.n;
    void edit(PrayerSettings Function(PrayerSettings) f) => editPrayer(ref, f);
    Widget toggle(
      String label,
      bool on,
      Key key,
      PrayerSettings Function(PrayerSettings) f,
    ) => Padding(
      padding: EdgeInsetsDirectional.only(top: t.space(4)),
      child: look.toggle(label, on, () => edit(f), key: key),
    );

    return WallScreen(
      children: [
        look.text(l.settingsPrayer, t.title, weight: FontWeight.w600),
        ...section(
          look,
          l.onboardingMethodTitle,
          look.choices(
            [for (final m in CalcMethod.values) (m, l.calcMethod(m.name))],
            (m) => m == s.method,
            (m) => edit((p) => p.copyWith(method: m)),
            keyOf: methodKey,
          ),
        ),
        ...section(
          look,
          l.asrTitle,
          look.choices(
            [
              (AsrMadhab.shafii, l.asrStandard),
              (AsrMadhab.hanafi, l.asrHanafi),
            ],
            (a) => a == s.asr,
            // Hanafi turns combining off (R91, spec §6.4).
            (a) => edit((p) => p.copyWith(asr: a)),
            keyOf: asrKey,
          ),
        ),
        look.gap(2),
        KeyedSubtree(
          key: hanafiNoteKey,
          child: look.text(l.asrHanafiNote, t.secondary, color: look.muted),
        ),
        ...section(
          look,
          l.highLatTitle,
          look.choices(
            [for (final r in HighLatRule.values) (r, l.highLatRule(r.name))],
            (r) => r == s.highLat,
            (r) => edit((p) => p.copyWith(highLat: r)),
            keyOf: highLatKey,
          ),
        ),
        ...section(
          look,
          l.adjustTitle,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final p in PrayerId.values) ...[
                look.gap(2),
                Row(
                  children: [
                    Expanded(child: look.text(context.prayerName(p), t.body)),
                    look.text(
                      l.adjustMinutes(n(signed(s.adjustments[p] ?? 0))),
                      t.body,
                    ),
                  ],
                ),
                look.gap(1),
                even([
                  for (final (step, label) in [
                    (-1, l.adjustEarlier),
                    (1, l.adjustLater),
                  ])
                    look.slab(
                      label,
                      () => edit((x) {
                        final v = ((x.adjustments[p] ?? 0) + step).clamp(
                          -maxAdjust,
                          maxAdjust,
                        );
                        return x.copyWith(
                          adjustments: {...x.adjustments, p: v},
                        );
                      }),
                      key: adjustKey(p, step),
                      small: true,
                    ),
                ], look.gap(2)),
              ],
            ],
          ),
        ),
        toggle(
          l.jumuahKeepDhuhr,
          s.jumuahAsDhuhr,
          jumuahKey,
          (x) => x.copyWith(jumuahAsDhuhr: !x.jumuahAsDhuhr),
        ),
        toggle(
          l.travelCombine,
          s.travelCombining,
          combineKey,
          (x) => x.copyWith(travelCombining: !x.travelCombining),
        ),
        ...section(
          look,
          l.stayRuleTitle,
          look.choices(
            [
              (TravelStayRule.ibnBaz4Days, l.stayIbnBaz(n(4))),
              (TravelStayRule.noLimit, l.stayNoLimit),
            ],
            (r) => r == s.travelStayRule,
            (r) => edit((p) => p.copyWith(travelStayRule: r)),
            keyOf: stayKey,
          ),
        ),
        toggle(
          l.anchorsOnly,
          !s.logPrayers,
          anchorsOnlyKey,
          (x) => x.copyWith(logPrayers: !x.logPrayers),
        ),
        toggle(
          l.stateQuran,
          s.quranInExcused,
          quranExcusedKey,
          (x) => x.copyWith(quranInExcused: !x.quranInExcused),
        ),
        ...section(
          look,
          l.weekStartTitle,
          look.choices(
            [
              (DateTime.saturday, l.weekday('sat')),
              (DateTime.sunday, l.weekday('sun')),
              (DateTime.monday, l.weekday('mon')),
            ],
            (d) => d == s.weekStart,
            (d) => edit((p) => p.copyWith(weekStart: d)),
            keyOf: weekStartKey,
          ),
        ),
      ],
    );
  }
}
