import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/day_context_loader.dart';
import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/ui_providers.dart';
import '../../design/look.dart';
import '../../design/route.dart';
import '../../design/tokens.dart';
import '../editor/item_editor.dart';
import '../wall.dart';
import 'enroll_screen.dart';
import 'habit_screen.dart';

ValueKey<String> pathKey(String id) => ValueKey('path-$id');
ValueKey<String> habitRowKey(String id) => ValueKey('habit-$id');
const ownHabitKey = ValueKey('ownHabit');
const taperKeepKey = ValueKey('taperKeep');

/// Habits (spec §6.7, §6.8): the user's own, each opening its screen; then
/// every path, Worship then Life, each starting it (or opening the habit
/// already on it); then "Your own habit", which the editor makes and a
/// generated path takes.
class HabitLibrary extends ConsumerStatefulWidget {
  const HabitLibrary({super.key});

  @override
  ConsumerState<HabitLibrary> createState() => _HabitLibraryState();
}

/// "Your own habit": the editor, then the new habit on the path it was made
/// from, or on a path generated for it.
Future<void> addOwnHabit(BuildContext context, WidgetRef ref) async {
  final id = await showItemEditor(context, kind: ItemKind.habit);
  if (id == null || !context.mounted) return;
  try {
    final content = await ref.read(contentProvider.future);
    final i = (await ref.read(itemRepositoryProvider).loadAll())[id]?.latest;
    if (i == null || i.kind != ItemKind.habit) return;
    final def = content.paths[i.details['pathId']];
    await ref
        .read(enrollmentRepositoryProvider)
        .enroll(
          PathEnrollment(
            itemId: id,
            pathId: def?.id ?? kCustomPath,
            contentVersion: def?.version ?? 1,
            floor: def == null
                ? customFloor(i)
                : EditorDraft.of(i, presets: content.presets).floor ??
                      def.floors.first,
            startedOn: i.startDate,
          ),
        );
  } catch (e) {
    debugPrint('Mizan: putting $id on a path failed: $e');
  }
}

class _HabitLibraryState extends ConsumerState<HabitLibrary> {
  void _go(Widget screen) =>
      Navigator.push(context, ClayRoute<void>(context, builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(nowViewProvider).value;
    final content = ref.watch(contentProvider).value;
    final enrolled = ref.watch(enrollmentsProvider).value;
    final look = Look.of(context), t = look.t, l = context.l10n;
    final head = look.text(l.menuHabits, t.title, weight: FontWeight.w600);
    if (view == null || content == null || enrolled == null) {
      return WallScreen(children: [head]);
    }
    final items = view.ctx.items;
    final habits = [
      for (final h in items.values)
        if (h.latest.kind == ItemKind.habit && !h.latest.archived) h.latest,
    ]..sort((a, b) => a.name.compareTo(b.name));
    final onPath = {
      for (final e in enrolled.values)
        if (items[e.itemId]?.latest.archived == false) e.pathId: e.itemId,
    };
    Widget section(String title) => Padding(
      padding: EdgeInsetsDirectional.only(top: t.space(5), bottom: t.space(1)),
      child: look.text(title, t.secondary, weight: FontWeight.w600),
    );
    List<Widget> paths(HabitClass c) => [
      for (final p in content.paths.values)
        if (p.habitClass == c)
          look.row(
            Glyph.frond,
            context.pick(p.title),
            () => _go(
              onPath[p.id] == null
                  ? EnrollScreen(p)
                  : HabitScreen(onPath[p.id]!),
            ),
            key: pathKey(p.id),
          ),
    ];
    return WallScreen(
      children: [
        head,
        if (habits.isNotEmpty) ...[
          section(l.yourHabits),
          for (final i in habits)
            look.row(
              Glyph.frond,
              i.name,
              () => _go(HabitScreen(i.id)),
              key: habitRowKey(i.id),
            ),
        ],
        section(l.classWorship),
        ...paths(HabitClass.worshipVoluntary),
        section(l.classLife),
        ...paths(HabitClass.life),
        look.gap(5),
        look.row(
          Glyph.plus,
          l.ownHabit,
          () => addOwnHabit(context, ref),
          key: ownHabitKey,
        ),
      ],
    );
  }
}

/// Habits kept in this Hijri year's Ramadan (credited on a day of it) that
/// a path can hold: the one they are on, or the one they were made from;
/// each with [item], itself at the path's smallest floor. One that floor
/// cannot be written on is not offered, so a habit and its enrollment never
/// disagree. Empty: the Eid card offers nothing (spec §6.11).
List<({ItemHistory h, PathDef def, Item item})> taperChoices(
  DayContext ctx,
  ContentBundle content,
  Map<String, PathEnrollment> enrolled,
) {
  final clock = ctx.clock, off = clock.settings.hijriOffsetDays;
  final y = clock.hijriDaytime(ctx.mizanDay).year;
  final from = civilOf(HijriDate(y, 9, 1), offsetDays: off);
  final eid = civilOf(HijriDate(y, 10, 1), offsetDays: off);
  return [
    for (final h in ctx.items.values)
      if (h.latest case final i when i.kind == ItemKind.habit && !i.archived)
        if (pathOf(content, enrolled[h.id], i) ??
                content.paths[i.details['pathId']]
            case final def?)
          if (atFloor(i, def.floors.first, content.presets, pathId: def.id)
              case final kept?)
            if (creditedDays(
              h,
              ctx.events,
              clock,
            ).any((d) => d.compareTo(from) >= 0 && d.compareTo(eid) < 0))
              (h: h, def: def, item: kept),
  ]..sort((a, b) => a.h.latest.name.compareTo(b.h.latest.name));
}

/// The Eid taper (spec §6.11): one habit kept in Ramadan, kept on at its
/// path's smallest floor; the others stay as they are.
class EidTaperScreen extends ConsumerStatefulWidget {
  const EidTaperScreen({super.key});

  @override
  ConsumerState<EidTaperScreen> createState() => _EidTaperScreenState();
}

class _EidTaperScreenState extends ConsumerState<EidTaperScreen> {
  String? _picked;
  var _busy = false;

  Future<void> _keep(
    ({ItemHistory h, PathDef def, Item item}) c,
    PathEnrollment? e,
    DayContext ctx,
  ) async {
    if (_busy) return;
    _busy = true;
    final h = c.h;
    try {
      await keepAtFloor(
        ref,
        h: h,
        item: c.item,
        def: c.def,
        e: e,
        floor: c.def.floors.first,
        ctx: ctx,
      );
    } catch (err) {
      debugPrint('Mizan: keeping ${h.id} failed: $err');
      _busy = false;
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(nowViewProvider).value;
    final content = ref.watch(contentProvider).value;
    final enrolled = ref.watch(enrollmentsProvider).value;
    final look = Look.of(context), t = look.t, l = context.l10n;
    final head = look.text(l.taperTitle, t.title, weight: FontWeight.w600);
    if (view == null || content == null || enrolled == null) {
      return WallScreen(children: [head]);
    }
    final choices = taperChoices(view.ctx, content, enrolled);
    final picked = choices.where((c) => c.h.id == _picked).firstOrNull;
    return WallScreen(
      children: [
        head,
        look.gap(2),
        look.text(l.taperHint, t.body, color: look.muted),
        look.gap(5),
        look.choices(
          [for (final c in choices) (c.h.id, c.h.latest.name)],
          (id) => id == _picked,
          (id) => setState(() => _picked = id),
        ),
        if (picked != null) ...[
          look.gap(6),
          look.slab(
            l.taperKeep,
            () => _keep(picked, enrolled[picked.h.id], view.ctx),
            key: taperKeepKey,
            accent: true,
          ),
        ],
      ],
    );
  }
}
