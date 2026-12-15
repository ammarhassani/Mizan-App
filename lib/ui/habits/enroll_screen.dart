import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/ui_providers.dart';
import '../../data/ids.dart';
import '../../design/look.dart';
import '../editor/item_editor.dart';
import '../wall.dart';
import 'habit_screen.dart';

const enrollSaveKey = ValueKey('enrollSave');
const ifThenKey = ValueKey('ifThen');

/// Starting [def] (spec §6.7, §6.8): one of its 2–3 floors, the smallest
/// first; the prayer it comes after, from the prayers the user keeps (a
/// fast or a habit with its own times has none to choose); the if-then
/// sentence they make; then Save, which writes the habit from the path's
/// preset and its enrollment. A habit of the user's already made from this
/// path joins it instead, its real history counted as a head start.
class EnrollScreen extends ConsumerStatefulWidget {
  const EnrollScreen(this.def, {super.key});
  final PathDef def;

  @override
  ConsumerState<EnrollScreen> createState() => _EnrollScreenState();
}

class _EnrollScreenState extends ConsumerState<EnrollScreen> {
  EditorDraft? _draft;
  late double _floor = widget.def.floors.first;

  /// The user's own habit joining the path, if there is one.
  ItemHistory? _existing;
  var _busy = false, _failed = false;

  EditorDraft _start(
    HabitPreset p,
    PresetPack pack,
    DayContext ctx,
    Map<String, PathEnrollment> enrolled,
    Set<PrayerId> kept,
  ) {
    _existing = ctx.items.values
        .where(
          (h) =>
              h.latest.kind == ItemKind.habit &&
              !h.latest.archived &&
              !enrolled.containsKey(h.id) &&
              (h.latest.details['pathId'] == widget.def.id ||
                  h.latest.details['presetId'] == p.id),
        )
        .firstOrNull;
    final d = _existing == null
        ? EditorDraft.preset(
            pack,
            p.id,
            id: newEventId(),
            startDate: ctx.mizanDay,
            lang: Localizations.localeOf(context).languageCode,
          )
        : (EditorDraft.of(_existing!.latest)..presetId = p.id);
    // A new habit never starts after a prayer the user does not keep.
    if (_existing == null &&
        d.timings.any(
          (t) => t is AfterEventTiming && _unkept(t.anchor, kept),
        )) {
      d
        ..timed = false
        ..timings = []
        ..period = AnytimePeriod.day;
    }
    return d..setFloor(pack, _floor);
  }

  Future<void> _save(Item item, DayContext ctx) async {
    if (_busy) return;
    _busy = true;
    final def = widget.def;
    try {
      if (ctx.items[item.id] case final h?) {
        await revise(ref, h, item, ctx.mizanDay);
      } else {
        await ref.read(itemRepositoryProvider).create(item, item.startDate);
      }
      await ref
          .read(enrollmentRepositoryProvider)
          .enroll(
            PathEnrollment(
              itemId: item.id,
              pathId: def.id,
              contentVersion: def.version,
              floor: _floor,
              startedOn: ctx.mizanDay,
            ),
          );
    } catch (e) {
      debugPrint('Mizan: enrolling ${item.id} on ${def.id} failed: $e');
      _busy = false;
      if (mounted) setState(() => _failed = true);
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(nowViewProvider).value;
    final content = ref.watch(contentProvider).value;
    final enrolled = ref.watch(enrollmentsProvider).value;
    final kept = ref.watch(keptPrayersProvider).value;
    final def = widget.def;
    final look = Look.of(context), t = look.t, l = context.l10n;
    final title = look.text(
      context.pick(def.title),
      t.title,
      weight: FontWeight.w600,
    );
    final p = content?.presets.habits
        .where((p) => p.pathId == def.id)
        .firstOrNull;
    if (view == null ||
        content == null ||
        enrolled == null ||
        kept == null ||
        p == null) {
      return WallScreen(children: [title]);
    }
    final ctx = view.ctx, pack = content.presets;
    final d = _draft ??= _start(p, pack, ctx, enrolled, kept);
    final item = buildItem(d);

    Widget label(String v) => look.text(v, t.secondary, color: look.muted);
    void changed(VoidCallback f) => setState(() {
      f();
      _failed = false;
    });

    // A head start from the habit's own history, never invented (§6.8).
    final head = <String>[];
    if (_existing case final h?) {
      final at = pathProgress(
        def,
        PathEnrollment(
          itemId: h.id,
          pathId: def.id,
          contentVersion: def.version,
          floor: _floor,
          startedOn: ctx.mizanDay,
        ),
        item: h,
        events: ctx.events,
        clock: ctx.clock,
        today: ctx.mizanDay,
      );
      final r = def.rungs[at.rungIndex];
      if (at.rungValue > 0 || at.completedRungs > 0) {
        head
          ..add(rungTitle(context, def, r, content.copy))
          ..add(l.headStart(context.qty(at.rungValue), context.qty(r.target)));
      }
    }

    // After a prayer the user keeps, the path's own suggestion unless it is
    // a prayer they do not keep (spec §6.7), or any time.
    final anchors = <AnchorRef?>[
      for (final x in PrayerId.values)
        if (kept.contains(x)) PrayerStartAnchor(x),
    ];
    if (p.suggestedAnchor case final a?
        when !anchors.contains(a) && !_unkept(a, kept)) {
      anchors.add(a);
    }
    anchors.add(null);
    final anchored = p.timings == null && !p.tags.contains(kTagFast);

    return WallScreen(
      children: [
        title,
        if (def.references.isNotEmpty) ...[
          look.gap(1),
          label(context.joinList(def.references)),
        ],
        for (final (i, v) in head.indexed) ...[
          look.gap(i == 0 ? 4 : 1),
          look.text(v, t.body),
        ],
        look.gap(5),
        label(l.floorTitle),
        look.gap(2),
        look.choices(
          [
            // Never past a Sunnah ceiling (red line 8).
            for (final f in def.floors.where(def.ceilings.allows))
              (
                f,
                floorWords(
                  context,
                  pack.toItem(p.id, id: d.id, startDate: d.startDate, floor: f),
                  f,
                  def.unit,
                ),
              ),
          ],
          (f) => f == _floor,
          (f) => changed(() {
            _floor = f;
            d.setFloor(pack, f);
          }),
        ),
        if (anchored) ...[
          look.gap(5),
          label(l.timingTitle),
          look.gap(2),
          look.choices(
            [
              for (final a in anchors)
                (
                  a,
                  a == null
                      ? l.anyTime
                      : context.afterAnchor(a, view.ctx.items),
                ),
            ],
            (a) => a == null
                ? !d.timed
                : d.timed &&
                      d.timings.length == 1 &&
                      d.timings.single == AfterEventTiming(a),
            (a) => changed(() {
              d.timed = a != null;
              d.period = AnytimePeriod.day;
              d.timings = [if (a != null) AfterEventTiming(a)];
            }),
          ),
        ],
        look.gap(5),
        KeyedSubtree(
          key: ifThenKey,
          child: look.text(
            planWords(context, def, item, _floor, view.ctx.items),
            t.body,
          ),
        ),
        if (_failed) ...[look.gap(3), look.text(l.errCannotSave, t.body)],
        look.gap(6),
        look.slab(
          l.save,
          () => _save(item, ctx),
          key: enrollSaveKey,
          accent: true,
        ),
      ],
    );
  }
}

/// [a] is a prayer's start or end, and the user does not keep that prayer.
bool _unkept(AnchorRef a, Set<PrayerId> kept) => switch (a) {
  PrayerStartAnchor(:final prayer) ||
  PrayerEndAnchor(:final prayer) => !kept.contains(prayer),
  _ => false,
};
