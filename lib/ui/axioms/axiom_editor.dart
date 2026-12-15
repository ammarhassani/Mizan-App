import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../app/providers.dart';
import '../../app/ui_providers.dart';
import '../../data/ids.dart';
import '../../design/look.dart';
import '../day/plan.dart' show shifted;
import '../editor/item_editor.dart';
import '../editor/repeat_step.dart' show weekdayCodes;
import '../editor/stop_link.dart';
import '../editor/timing_step.dart';
import '../wall.dart';

const axiomNameKey = ValueKey('axiomName');
const axiomSaveKey = ValueKey('axiomSave');
const addBlockKey = ValueKey('addBlock');
const bufferBeforeKey = ValueKey('bufferBefore');
const bufferAfterKey = ValueKey('bufferAfter');
ValueKey<String> breakLengthKey(PrayerId p) => ValueKey('break-${p.name}');
ValueKey<String> breakAtKey(PrayerId p) => ValueKey('breakAt-${p.name}');

/// "H:MM", what an axiom's break time and changed hours are stored as.
String hmText(int h, int m) => '$h:${m.toString().padLeft(2, '0')}';

TimeRef _by(TimeRef r, int minutes) =>
    (shifted(FixedTiming(r), Duration(minutes: minutes)) as FixedTiming).at;

/// An axiom as the editor shows it: blocks as the user meant them, the
/// travel buffer apart (it only widens the saved window), and the break
/// times as stored.
class AxiomDraft {
  AxiomDraft._(this.base);

  factory AxiomDraft.blank({required String id, required CivilDate startDate}) {
    final b = EditorDraft.blank(
      ItemKind.axiom,
      id: id,
      startDate: startDate,
      kept: const {},
    )..repeat = const WeekdaysRepeat({1, 2, 3, 4, 5});
    return AxiomDraft._(b)
      ..blocks = [(const ClockRef(9, 0), const ClockRef(17, 0))];
  }

  /// [i] as it stands: the buffer taken back off its windows. A fixed time
  /// with a length shows as a block; another repeat shows as every day.
  // ponytail: saving turns it into a weekday repeat; axioms are only ever
  // made here, which offers weekdays alone.
  factory AxiomDraft.of(Item i) {
    final b = EditorDraft.of(i);
    final buf = i.details['buffer'];
    int mins(String k) =>
        buf is Map && buf[k] is num ? (buf[k] as num).toInt() : 0;
    final a = AxiomDraft._(b)
      ..before = mins('before')
      ..after = mins('after');
    a.blocks = [
      for (final t in i.timings)
        switch (t) {
          WindowTiming(:final start, :final end) => (
            _by(start, a.before),
            _by(end, -a.after),
          ),
          FixedTiming(:final at, :final duration?) => (
            at,
            _by(at, duration.inMinutes),
          ),
          _ => null,
        },
    ].nonNulls.toList();
    // What is not a block (a fixed time with no length) is kept, and
    // validation says what is wrong with it.
    a.extra = [
      for (final t in i.timings)
        if (t is! WindowTiming && !(t is FixedTiming && t.duration != null)) t,
    ];
    final br = i.details['breakAt'];
    if (br is Map) {
      for (final e in br.entries) {
        if (clockRefOf(e.value) != null) a.breakAt['${e.key}'] = '${e.value}';
      }
    }
    if (b.repeat is! WeekdaysRepeat) {
      b.repeat = const WeekdaysRepeat({1, 2, 3, 4, 5, 6, 7});
    }
    return a;
  }

  final EditorDraft base;
  List<(TimeRef, TimeRef)> blocks = [];
  List<Timing> extra = [];
  int before = 0, after = 0;

  /// Prayer name to "H:MM".
  final Map<String, String> breakAt = {};

  Set<int> get weekdays => (base.repeat as WeekdaysRepeat).weekdays;
}

/// [a] as an axiom item: windows widened by the buffer, whose raw minutes
/// stay in `details['buffer']`, and the break times in `details['breakAt']`.
Item axiomItem(AxiomDraft a) {
  final d = a.base
    ..timed = true
    ..timings = [
      for (final (s, e) in a.blocks)
        WindowTiming(_by(s, -a.before), _by(e, a.after)),
      ...a.extra,
    ];
  final item = buildItem(d);
  return item.copyWith(
    details: {
      for (final e in item.details.entries)
        if (e.key != 'buffer' && e.key != 'breakAt') e.key: e.value,
      if (a.before > 0 || a.after > 0)
        'buffer': {'before': a.before, 'after': a.after},
      if (a.breakAt.isNotEmpty) 'breakAt': {...a.breakAt},
    },
  );
}

/// A fixed commitment (work, study, school) made or changed on one screen:
/// name, weekdays, hours, travel time and prayer breaks, then Save; one
/// already made can be stopped from today.
class AxiomEditor extends ConsumerStatefulWidget {
  const AxiomEditor({super.key, this.itemId});
  final String? itemId;

  @override
  ConsumerState<AxiomEditor> createState() => _AxiomEditorState();
}

class _AxiomEditorState extends ConsumerState<AxiomEditor> {
  AxiomDraft? _draft;
  Map<PrayerId, int>? _breaks;
  List<String> _problems = const [];
  var _busy = false;

  void _changed() => setState(() => _problems = const []);

  Future<void> _save(EditorScope s, PrayerSettings settings) async {
    if (_busy) return;
    final l = context.l10n;
    final item = axiomItem(_draft!);
    final problems = [
      ...{
        if (item.name.isEmpty) l.nameNeeded,
        for (final e in item.validate()) problemText(l, e),
      },
    ];
    if (problems.isNotEmpty) return setState(() => _problems = problems);
    _busy = true;
    final repo = ref.read(itemRepositoryProvider);
    try {
      // Settings first: if the item then fails nothing half-saved shows.
      final breaks = _breaks!;
      if (breaks.entries.any((e) => settings.breakMinutes[e.key] != e.value)) {
        await ref
            .read(settingsRepositoryProvider)
            .savePrayerSettings(settings.copyWith(breakMinutes: breaks));
      }
      if (s.items[item.id] case final h?) {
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
    if (mounted) Navigator.pop(context);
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
    final settings = view.ctx.clock.settings;
    final s = EditorScope(
      items: items,
      presets: content.presets,
      kept: kept,
      clock: view.ctx.clock,
      today: view.ctx.mizanDay,
    );
    final a = _draft ??= id != null
        ? AxiomDraft.of(items[id]!.latest)
        : AxiomDraft.blank(id: newEventId(), startDate: s.today);
    final breaks = _breaks ??= {...settings.breakMinutes};
    final look = Look.of(context), t = look.t, l = context.l10n;
    Widget label(String v) => look.text(v, t.secondary, color: look.muted);
    Widget heading(String v) => look.text(v, t.title, weight: FontWeight.w600);
    final d = a.base;
    final many = a.blocks.length > 1;

    Widget minutes(Key key, String name, int value, ValueChanged<int> to) =>
        look.wheel(
          key: key,
          count: 25,
          value: (value / 5).round().clamp(0, 24),
          label: (k) =>
              k == 0 ? l.travelNone : l.minutesLong(k * 5, context.n(k * 5)),
          onChanged: (k) {
            to(k * 5);
            _changed();
          },
          name: name,
        );

    return WallScreen(
      children: [
        heading(l.axiomTitle),
        look.gap(4),
        look.field(l.nameLabel, d.name, (v) => d.name = v, key: axiomNameKey),
        look.gap(5),
        label(l.axiomDays),
        look.gap(2),
        Wrap(
          spacing: t.space(2),
          runSpacing: t.space(2),
          children: [
            for (var w = 1; w <= 7; w++)
              look.toggle(
                l.weekday(weekdayCodes[w - 1]),
                a.weekdays.contains(w),
                () {
                  final next = {...a.weekdays};
                  if (!next.remove(w)) next.add(w);
                  d.repeat = WeekdaysRepeat(next);
                  _changed();
                },
              ),
          ],
        ),
        for (final (i, (start, end)) in a.blocks.indexed) ...[
          look.gap(5),
          if (many) ...[
            look.text(
              l.axiomBlockNumber(context.n(i + 1)),
              t.body,
              weight: FontWeight.w600,
            ),
            look.gap(2),
          ],
          label(l.windowFrom),
          ...timeRefPicker(context, d, s, start, (r) {
            a.blocks[i] = (r, end);
            _changed();
          }, slot: 'b$i-start'),
          look.gap(3),
          label(l.windowUntil),
          ...timeRefPicker(context, d, s, end, (r) {
            a.blocks[i] = (start, r);
            _changed();
          }, slot: 'b$i-end'),
          if (many)
            look.link(l.removeBlock, () {
              a.blocks.removeAt(i);
              _changed();
            }),
        ],
        look.gap(3),
        look.link(l.addBlock, () {
          a.blocks.add((const ClockRef(9, 0), const ClockRef(17, 0)));
          _changed();
        }, key: addBlockKey),
        look.gap(5),
        heading(l.travelTitle),
        look.gap(2),
        label(l.travelBefore),
        minutes(bufferBeforeKey, l.travelBefore, a.before, (v) => a.before = v),
        look.gap(3),
        label(l.travelAfter),
        minutes(bufferAfterKey, l.travelAfter, a.after, (v) => a.after = v),
        look.gap(5),
        heading(l.breaksTitle),
        for (final p in PrayerId.values) ...[
          look.gap(3),
          look.wheel(
            key: breakLengthKey(p),
            count: 13,
            value: ((breaks[p] ?? 0) / 5).round().clamp(0, 12),
            label: (k) =>
                k == 0 ? l.travelNone : l.minutesLong(k * 5, context.n(k * 5)),
            onChanged: (k) {
              breaks[p] = k * 5;
              _changed();
            },
            name: l.breakLength(context.prayerName(p)),
          ),
          if (clockRefOf(a.breakAt[p.name]) case final at?) ...[
            look.gap(2),
            label(l.breakAtLabel(context.prayerName(p))),
            look.clock(
              at.hour,
              at.minute,
              (h, m) {
                a.breakAt[p.name] = hmText(h, m);
                _changed();
              },
              key: ValueKey('break-${p.name}-clock'),
              hourName: l.hourName,
              minuteName: l.minuteName,
              digits: context.n,
            ),
            look.link(l.breakAtUse(context.prayerName(p)), () {
              a.breakAt.remove(p.name);
              _changed();
            }),
          ] else
            look.link(l.breakAtSet(context.prayerName(p)), () {
              final start = s.clock.prayerDay(s.today).start[p]!;
              a.breakAt[p.name] = hmText(start.hour, start.minute);
              _changed();
            }, key: breakAtKey(p)),
        ],
        for (final p in _problems) ...[look.gap(3), look.text(p, t.body)],
        look.gap(6),
        look.slab(
          l.save,
          () => _save(s, settings),
          key: axiomSaveKey,
          accent: true,
        ),
        if (id != null) ...[
          look.gap(5),
          StopLink(
            onStop: () async {
              await stopItem(ref, items[id]!, s.today);
              if (context.mounted) Navigator.pop(context);
            },
          ),
        ],
      ],
    );
  }
}
