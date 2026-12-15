import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/ui_providers.dart';
import '../../data/ids.dart';
import '../../design/look.dart';
import '../../design/route.dart';
import '../../l10n/app_localizations.dart';
import '../wall.dart';
import 'kind_fields.dart';
import 'preset_picker.dart';
import 'repeat_step.dart';
import 'stop_link.dart';
import 'timing_step.dart';

const editorNextKey = ValueKey('editorNext');
const editorSaveKey = ValueKey('editorSave');
const editorDoneKey = ValueKey('editorDone');
const nameFieldKey = ValueKey('editorName');
const addTimingKey = ValueKey('addTiming');
const makeHabitKey = ValueKey('makeHabit');
const remindersOffKey = ValueKey('remindersOff');
ValueKey<String> kindKey(ItemKind k) => ValueKey('kind-${k.name}');
ValueKey<String> hasTimeKey(bool yes) => ValueKey('hasTime-$yes');

/// The editor for an intake, a habit or a task (spec §6.1–§6.7, §6.12), a
/// screen of its own: a new item of [kind] (asked first when null), or the
/// item [itemId] as it stands, which can also be stopped from today.
/// Completes with the saved item's id, or null when left unsaved. Without
/// [askAlerts] (onboarding: no permission wall) saving never asks for
/// notifications; whoever opened it asks later.
Future<String?> showItemEditor(
  BuildContext context, {
  ItemKind? kind,
  String? itemId,
  bool askAlerts = true,
}) => Navigator.push<String>(
  context,
  ClayRoute<String>(
    context,
    builder: (_) =>
        ItemEditor(kind: kind, itemId: itemId, askAlerts: askAlerts),
  ),
);

/// Everything the editor asks, before it is an [Item]: [buildItem] makes it
/// one. Fields of another kind are kept while the user moves around and
/// dropped by [buildItem].
class EditorDraft {
  EditorDraft._(this.id, this.kind, this.startDate);

  /// A new item of [kind] with nothing chosen. Intake and tasks have no time
  /// and are due any time today; a habit comes after the first prayer the
  /// user keeps (spec §6.7), or any time if they keep none.
  factory EditorDraft.blank(
    ItemKind kind, {
    required String id,
    required CivilDate startDate,
    required Set<PrayerId> kept,
  }) {
    final d = EditorDraft._(id, kind, startDate);
    final p = _first(kept);
    if (kind == ItemKind.habit && p != null) {
      d
        ..timed = true
        ..timings = [AfterEventTiming(PrayerStartAnchor(p))];
    }
    if (kind == ItemKind.task) d.repeat = OnceRepeat(startDate);
    return d;
  }

  /// [i] as it stands. With [presets], an item made from a habit preset
  /// finds its floor again.
  factory EditorDraft.of(Item i, {PresetPack? presets}) {
    final only = i.timings.length == 1 ? i.timings.single : null;
    final d = EditorDraft._(i.id, i.kind, i.startDate)
      ..name = i.name
      ..icon = i.icon
      ..timed = only is! AnytimeTiming
      ..period = only is AnytimeTiming ? only.period : AnytimePeriod.day
      ..timings = only is AnytimeTiming ? [] : [...i.timings]
      ..repeat = i.repeat
      ..endDate = i.endDate
      ..amountType = i.amountType
      ..unit = i.unit
      ..target = i.target
      ..quickAdds = [...i.quickAdds]
      ..critical = i.critical
      ..showNameOnLockScreen = i.showNameOnLockScreen
      ..habitClass = i.habitClass ?? HabitClass.life
      ..night = i.tags.contains(kTagNight)
      ..deadline = i.deadline
      ..reminderLead = i.reminderLead
      ..allowedDuring = {...i.allowedDuring}
      ..tags = {...i.tags}
      ..mode = i.mode
      ..details = {...i.details}
      ..notes = '${i.details['notes'] ?? ''}'
      ..location = '${i.details['location'] ?? ''}'
      ..presetId = i.details['presetId'] as String?;
    final p = presets?.habits.where((h) => h.id == d.presetId).firstOrNull;
    if (p != null && i.kind == ItemKind.habit) {
      // ponytail: the floor whose amount and repeat the item has; store it
      // if two floors ever share both.
      d.floor = p.floors.where((f) {
        final x = presets!.toItem(
          p.id,
          id: i.id,
          startDate: i.startDate,
          floor: f,
        );
        return x.target == i.target && x.repeat == i.repeat;
      }).firstOrNull;
    }
    return d;
  }

  /// [presetId] from [pack], at its first floor, named in [lang]: toItem
  /// names it in English.
  factory EditorDraft.preset(
    PresetPack pack,
    String presetId, {
    required String id,
    required CivilDate startDate,
    required String lang,
  }) {
    final item = pack.toItem(presetId, id: id, startDate: startDate);
    final title = [
      for (final p in pack.intake) (p.id, p.title),
      for (final p in pack.habits) (p.id, p.title),
      for (final p in pack.tasks) (p.id, p.title),
    ].firstWhere((x) => x.$1 == presetId).$2;
    return EditorDraft.of(item)
      ..presetId = presetId
      ..name = title[lang] ?? item.name
      ..floor = pack.habits
          .where((p) => p.id == presetId)
          .firstOrNull
          ?.floors
          .firstOrNull;
  }

  final String id;
  ItemKind kind;
  String name = '';
  String? icon;

  /// The bundled preset this item was made from, if any.
  String? presetId;

  /// "Does this have a time?" No: due any time in [period], and that is its
  /// only timing (spec §6.1.2). Yes: [timings].
  bool timed = false;
  AnytimePeriod period = AnytimePeriod.day;
  List<Timing> timings = [];
  RepeatRule repeat = const DailyRepeat();
  CivilDate startDate;
  CivilDate? endDate;

  AmountType amountType = AmountType.tick;
  String? unit;
  double? target;
  List<double> quickAdds = [];
  bool critical = false;

  /// Off by default: a critical dose shows only "Reminder" (red line 4).
  bool showNameOnLockScreen = false;

  HabitClass habitClass = HabitClass.life;

  /// A habit preset's floor (its smallest size).
  double? floor;

  /// A night wird: a worship habit that may be made up the next morning
  /// (Muslim 747), tagged [kTagNight].
  bool night = false;

  String notes = '', location = '';
  CivilDate? deadline;

  /// An hour by default, for a timed task (spec §6.12).
  Duration? reminderLead = const Duration(hours: 1);
  Set<String> allowedDuring = {};
  Set<String> tags = {};
  ItemMode mode = ItemMode.normal;
  Map<String, Object?> details = {};

  /// A new time: after the first kept prayer for a habit, else 09:00. A
  /// fast's times are set around an anchor (see [clockAllowed]).
  Timing newTiming(Set<PrayerId> kept) => switch ((kind, _first(kept))) {
    (ItemKind.habit, final PrayerId p) => AfterEventTiming(
      PrayerStartAnchor(p),
    ),
    _ => FixedTiming(newRef),
  };

  TimeRef get newRef => clockAllowed
      ? const ClockRef(9, 0)
      : const AnchorOffsetRef(
          PrayerStartAnchor(PrayerId.fajr),
          Duration(minutes: -30),
        );

  /// A clock time after midnight for a fast would serve the day before
  /// (the engine resolves it on the same day), so a fast's times are given
  /// only around an anchor: suhoor as "Fajr − 30 min".
  // ponytail: lift when the engine serves a fast's small hours by the next
  // day.
  bool get clockAllowed => !tags.contains(kTagFast);

  /// "Does this have a time?" answered. A first time is suggested; a timed
  /// task reminds an hour ahead unless told otherwise.
  void setTimed(bool v, Set<PrayerId> kept) {
    timed = v;
    if (!v) return;
    if (timings.isEmpty) timings = [newTiming(kept)];
    if (kind == ItemKind.task) reminderLead ??= const Duration(hours: 1);
  }

  /// This preset habit at [floor], rebuilt through `toItem(floor:)` (plan
  /// 05 R5): its amount always, and its repeat and timings when that floor
  /// has its own (rawatib's prayers, a frequency path's count), so a time
  /// the user chose for a floor-free preset stays.
  void setFloor(PresetPack pack, double floor) {
    final rebuilt = pack.toItem(
      presetId!,
      id: id,
      startDate: startDate,
      floor: floor,
    );
    final plan = pack.habits
        .firstWhere((p) => p.id == presetId)
        .perFloor[floor];
    this.floor = floor;
    target = rebuilt.target;
    if (plan?.repeat != null) repeat = rebuilt.repeat;
    if (plan?.timings != null) {
      timed = true;
      timings = [...rebuilt.timings];
    }
  }
}

PrayerId? _first(Set<PrayerId> kept) =>
    PrayerId.values.where(kept.contains).firstOrNull;

/// [d] as an item. Anytime is always the only timing; fields of another
/// kind are dropped; a once item happens on its start day; the night tag
/// only on a worship habit.
Item buildItem(EditorDraft d) {
  final intake = d.kind == ItemKind.intake;
  final habit = d.kind == ItemKind.habit;
  final task = d.kind == ItemKind.task;
  final once = d.repeat is OnceRepeat;
  String? text(String? s) => (s ?? '').trim().isEmpty ? null : s!.trim();
  const own = {'notes', 'location', 'presetId'};
  return Item(
    id: d.id,
    kind: d.kind,
    name: d.name.trim(),
    icon: d.icon,
    timings: d.timed ? [...d.timings] : [AnytimeTiming(d.period)],
    repeat: once ? OnceRepeat(d.startDate) : d.repeat,
    startDate: d.startDate,
    endDate: once ? null : d.endDate,
    amountType: d.amountType,
    unit: text(d.unit),
    target: d.target,
    quickAdds: [...d.quickAdds],
    critical: intake && d.critical,
    showNameOnLockScreen: intake && d.critical && d.showNameOnLockScreen,
    habitClass: habit ? d.habitClass : null,
    deadline: task ? d.deadline : null,
    reminderLead: task && d.timed ? d.reminderLead : null,
    allowedDuring: {...d.allowedDuring},
    tags: {
      ...d.tags.where((t) => t != kTagNight),
      if (habit && d.habitClass == HabitClass.worshipVoluntary && d.night)
        kTagNight,
    },
    mode: d.mode,
    details: {
      for (final e in d.details.entries)
        if (!own.contains(e.key)) e.key: e.value,
      'notes': ?text(d.notes),
      'location': ?text(d.location),
      'presetId': ?d.presetId,
    },
  );
}

/// Whether [i] needs notifications allowed: a critical dose, or a timed
/// task with a reminder (spec §6.14). Never a non-critical intake.
bool needsAlerts(Item i) =>
    !i.archived &&
    ((i.kind == ItemKind.intake && i.critical) ||
        (i.kind == ItemKind.task &&
            i.reminderLead != null &&
            i.timings.any((t) => t is! AnytimeTiming)));

/// [message] from `Item.validate()` in words.
String problemText(AppLocalizations l, String message) => switch (message) {
  'timings must not be empty' => l.errNoTimes,
  'measure needs a unit' => l.errUnit,
  'target must be > 0' => l.errTarget,
  'weekdays must not be empty' => l.errWeekdays,
  'hijri days must not be empty' => l.errHijriDays,
  'once date is before startDate' => l.errOnceDate,
  _ => l.errCannotSave,
};

/// For a worship-voluntary habit timed at a fixed time or a window's start
/// inside one of [day]'s disliked times (Bukhari 586, Muslim 831): the first
/// such timing, and the nearest whole minute outside every disliked time.
/// The Fajr Sunnah is exempt inside [Fajr, sunrise) (plan 05 R8). Null when
/// none.
({int index, tz.TZDateTime nearest})? dislikedAt(
  Item item,
  DayClock clock,
  CivilDate day,
) {
  if (item.kind != ItemKind.habit ||
      item.habitClass != HabitClass.worshipVoluntary) {
    return null;
  }
  final r = TimeResolver(clock, day);
  final pd = r.pd, bad = pd.dislikedTimes;
  final dawn = TimeWindow(pd.start[PrayerId.fajr]!, pd.sunrise);
  TimeWindow? hit(tz.TZDateTime t) =>
      bad.where((w) => w.contains(t)).firstOrNull;
  tz.TZDateTime floor(tz.TZDateTime t) => t.subtract(
    Duration(
      seconds: t.second,
      milliseconds: t.millisecond,
      microseconds: t.microsecond,
    ),
  );
  const minute = Duration(minutes: 1);
  for (final (i, t) in item.timings.indexed) {
    final at = switch (t) {
      FixedTiming(:final at) => r.resolve(at),
      WindowTiming(:final start) => r.resolve(start),
      _ => null,
    };
    if (at == null || hit(at) == null) continue;
    if (item.tags.contains(kTagFajrSunnah) && dawn.contains(at)) continue;
    // Out either way, past any window that touches the one left.
    var back = at, ahead = at;
    for (var w = hit(back); w != null; w = hit(back)) {
      back = floor(w.start).subtract(minute);
    }
    for (var w = hit(ahead); w != null; w = hit(ahead)) {
      final e = floor(w.end);
      ahead = e == w.end ? e : e.add(minute);
    }
    final nearest = at.difference(back) <= ahead.difference(at) ? back : ahead;
    return (index: i, nearest: nearest);
  }
  return null;
}

/// What the steps read besides the draft.
class EditorScope {
  const EditorScope({
    required this.items,
    required this.presets,
    required this.kept,
    required this.clock,
    required this.today,
  });
  final Map<String, ItemHistory> items;
  final PresetPack presets;
  final Set<PrayerId> kept;
  final DayClock clock;

  /// Today's Mizan day.
  final CivilDate today;

  /// Every live item but [self], by name.
  List<Item> others(String self) => [
    for (final h in items.values)
      if (!h.latest.archived && h.id != self) h.latest,
  ]..sort((a, b) => a.name.compareTo(b.name));
}

enum _Step { kind, name, hasTime, timing, repeat, fields }

/// One wall page a step: kind, name or preset, "Does this have a time?",
/// the timing, the repeat, then the kind's own fields and Save. The back
/// mark goes a step back.
class ItemEditor extends ConsumerStatefulWidget {
  const ItemEditor({super.key, this.kind, this.itemId, this.askAlerts = true});
  final ItemKind? kind;
  final String? itemId;
  final bool askAlerts;

  @override
  ConsumerState<ItemEditor> createState() => _ItemEditorState();
}

class _ItemEditorState extends ConsumerState<ItemEditor> {
  late final _firstStep = widget.kind == null && widget.itemId == null
      ? _Step.kind
      : _Step.name;
  late var _step = _firstStep;
  late var _kind = widget.kind ?? ItemKind.intake;
  EditorDraft? _draft;
  List<String> _problems = const [];

  /// Saving, then saved with notifications not allowed (one quiet line).
  var _busy = false, _denied = false;

  void _changed() => setState(() => _problems = const []);

  void _go(_Step s) => setState(() {
    _step = s;
    _problems = const [];
  });

  void _next(AppLocalizations l) {
    if (_step == _Step.name && _draft!.name.trim().isEmpty) {
      return setState(() => _problems = [l.nameNeeded]);
    }
    _go(_Step.values[_step.index + 1]);
  }

  Future<void> _save(EditorScope s) async {
    if (_busy) return;
    final l = context.l10n;
    final item = buildItem(_draft!);
    final problems = [
      ...{
        if (item.name.isEmpty) l.nameNeeded,
        for (final e in item.validate()) problemText(l, e),
      },
    ];
    if (problems.isNotEmpty) return setState(() => _problems = problems);
    _busy = true;
    final repo = ref.read(itemRepositoryProvider);
    var ask = false;
    try {
      // Asked on first need only: nothing asked before (an item,
      // onboarding, adhan).
      ask =
          widget.askAlerts &&
          needsAlerts(item) &&
          !await ref.read(settingsRepositoryProvider).notificationsAsked();
      if (s.items[item.id] case final h?) {
        // From today, or from a later revision's day: never before it.
        final since = h.revisions.last.effectiveFrom;
        await repo.update(item, s.today.compareTo(since) < 0 ? since : s.today);
      } else {
        await repo.create(item, item.startDate);
      }
    } catch (e) {
      debugPrint('Mizan: saving ${item.id} failed: $e');
      _busy = false;
      if (mounted) setState(() => _problems = [l.errCannotSave]);
      return;
    }
    var granted = true;
    if (ask) {
      try {
        granted = await ref
            .read(notificationSchedulerProvider)
            .ensurePermission();
      } catch (e) {
        debugPrint('Mizan: asking for notifications failed: $e');
        granted = false;
      }
    }
    if (!mounted) return;
    if (granted) return Navigator.pop(context, item.id);
    setState(() => _denied = true);
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(nowViewProvider).value;
    final items = ref.watch(itemsProvider).value;
    final content = ref.watch(contentProvider).value;
    final kept = ref.watch(keptPrayersProvider).value;
    final id = widget.itemId;
    if (view == null ||
        items == null ||
        content == null ||
        kept == null ||
        (id != null && items[id] == null && _draft == null)) {
      return const WallScreen(children: []);
    }
    final s = EditorScope(
      items: items,
      presets: content.presets,
      kept: kept,
      clock: view.ctx.clock,
      today: view.ctx.mizanDay,
    );
    final d = _draft ??= id != null
        ? EditorDraft.of(items[id]!.latest, presets: s.presets)
        : EditorDraft.blank(
            _kind,
            id: newEventId(),
            startDate: s.today,
            kept: kept,
          );
    final look = Look.of(context), t = look.t, l = context.l10n;
    final (title, body) = switch (_step) {
      _Step.kind => (
        l.editorKindTitle,
        [
          look.choices(
            [
              (ItemKind.intake, l.kindIntake),
              (ItemKind.habit, l.kindHabit),
              (ItemKind.task, l.kindTask),
            ],
            (k) => k == _kind,
            (k) => setState(() {
              _kind = k;
              _draft = null;
            }),
            keyOf: kindKey,
          ),
        ],
      ),
      _Step.name => (
        l.editorNameTitle,
        nameStep(
          context,
          d,
          s,
          editing: id != null,
          onPreset: (p) {
            _draft = EditorDraft.preset(
              s.presets,
              p,
              id: d.id,
              startDate: d.startDate,
              lang: Localizations.localeOf(context).languageCode,
            );
            _go(_Step.hasTime);
          },
        ),
      ),
      _Step.hasTime => (l.hasTimeTitle, hasTimeStep(context, d, s, _changed)),
      _Step.timing => (
        d.timed ? l.timingTitle : l.anytimeTitle,
        timingStep(context, d, s, _changed),
      ),
      _Step.repeat => (
        l.repeatTitle,
        repeatStep(context, d, s, _changed, editing: id != null),
      ),
      _Step.fields => (
        l.detailsTitle,
        [
          ...kindFields(context, d, s, _changed),
          if (id != null &&
              ((d.kind == ItemKind.intake && !d.critical) ||
                  (d.kind == ItemKind.task && d.repeat is! OnceRepeat))) ...[
            look.gap(4),
            look.link(l.makeHabit, () {
              d
                ..kind = ItemKind.habit
                ..habitClass = HabitClass.life;
              _changed();
            }, key: makeHabitKey),
          ],
        ],
      ),
    };
    final last = _step == _Step.fields;
    return PopScope(
      canPop: _step == _firstStep || _denied,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(_Step.values[_step.index - 1]);
      },
      child: WallScreen(
        children: [
          look.text(title, t.title, weight: FontWeight.w600),
          look.gap(4),
          ...body,
          for (final p in _problems) ...[look.gap(3), look.text(p, t.body)],
          if (_denied) ...[
            look.gap(3),
            KeyedSubtree(
              key: remindersOffKey,
              child: look.text(l.remindersOff, t.body, color: look.muted),
            ),
          ],
          look.gap(6),
          if (!last)
            look.slab(l.next, () => _next(l), key: editorNextKey, accent: true)
          else if (_denied)
            look.slab(
              l.done,
              () => Navigator.pop(context, d.id),
              key: editorDoneKey,
              accent: true,
            )
          else
            look.slab(l.save, () => _save(s), key: editorSaveKey, accent: true),
          // An item as it stands can be stopped from today, on the page an
          // edit opens on.
          if (id != null && _step == _firstStep) ...[
            look.gap(5),
            StopLink(
              onStop: () async {
                await stopItem(ref, items[id]!, s.today);
                if (context.mounted) Navigator.pop(context);
              },
            ),
          ],
        ],
      ),
    );
  }
}
