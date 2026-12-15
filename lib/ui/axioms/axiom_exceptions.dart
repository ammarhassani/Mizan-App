import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart';

import '../../app/l10n_ext.dart';
import '../../app/now_controller.dart';
import '../../data/ids.dart';
import '../../app/ui_providers.dart';
import '../../design/look.dart';
import '../day/plan.dart' show dateWords;
import '../wall.dart';
import 'axiom_editor.dart' show hmText;

const offTodayKey = ValueKey('offToday');
const hoursTodayKey = ValueKey('hoursToday');
const setHoursKey = ValueKey('setHours');
const periodKey = ValueKey('period');
const periodFromKey = ValueKey('periodFrom');
const periodToKey = ValueKey('periodTo');
const periodOffKey = ValueKey('periodOff');
const periodHoursKey = ValueKey('periodHours');
const periodApplyKey = ValueKey('periodApply');
const exStartKey = ValueKey('exStart');
const exEndKey = ValueKey('exEnd');

/// The longest exception period, in days.
const maxPeriodDays = 120;

/// One exception day, or the days of one period.
class ExceptionRow {
  ExceptionRow(
    this.kind,
    this.first,
    this.last,
    this.start,
    this.end,
    this.ids,
  );
  final EventKind kind;
  final CivilDate first, last;

  /// The other hours ("H:MM"), for [EventKind.axiomHoursChanged].
  final Object? start, end;

  /// The events to undo, one a day.
  final List<String> ids;
  int get days => ids.length;
}

/// [axiomId]'s exceptions from [today] on, as they stand: the later event
/// of a day wins. The days of one period (their `periodId`) are one row; an
/// exception without one is a row of its own.
List<ExceptionRow> exceptionRows(
  String axiomId,
  EffectiveEvents events,
  CivilDate today,
) {
  final byDay = <CivilDate, LogEvent>{};
  for (final e in events.forRef(ItemRef.item(axiomId))) {
    if ((e.kind == EventKind.axiomOff ||
            e.kind == EventKind.axiomHoursChanged) &&
        e.mizanDay.compareTo(today) >= 0) {
      byDay[e.mizanDay] = e;
    }
  }
  final days = byDay.keys.toList()..sort((a, b) => a.compareTo(b));
  final rows = <ExceptionRow>[];
  final periods = <Object, int>{};
  for (final d in days) {
    final e = byDay[d]!;
    final id = e.payload['periodId'];
    final at = id == null ? null : periods[id];
    if (at != null) {
      final r = rows[at];
      rows[at] = ExceptionRow(r.kind, r.first, d, r.start, r.end, [
        ...r.ids,
        e.id,
      ]);
      continue;
    }
    if (id != null) periods[id] = rows.length;
    rows.add(
      ExceptionRow(e.kind, d, d, e.payload['start'], e.payload['end'], [e.id]),
    );
  }
  return rows;
}

enum _Form { none, hours, period }

/// What changes for one fixed commitment: off today, other hours today, or
/// an exception period (Ramadan hours, a break, a trip), and what is
/// coming up, each undoable.
class AxiomExceptions extends ConsumerStatefulWidget {
  const AxiomExceptions(this.axiomId, {super.key});
  final String axiomId;

  @override
  ConsumerState<AxiomExceptions> createState() => _AxiomExceptionsState();
}

class _AxiomExceptionsState extends ConsumerState<AxiomExceptions> {
  var _form = _Form.none;
  var _from = 0, _to = 0;
  var _otherHours = false;
  ClockRef? _start, _end;
  var _busy = false;

  Future<void> _log(
    List<CivilDate> days,
    EventKind kind,
    Map<String, Object?> payload, {
    bool period = false,
  }) async {
    if (_busy) return;
    _busy = true;
    try {
      final a = await ref.read(logActionsProvider.future);
      final pid = period ? newEventId() : null;
      for (final d in days) {
        await a.logOn(
          d,
          kind,
          ref: ItemRef.item(widget.axiomId),
          payload: {...payload, 'periodId': ?pid},
        );
      }
    } finally {
      _busy = false;
    }
    if (mounted) setState(() => _form = _Form.none);
  }

  Future<void> _undo(ExceptionRow r) async {
    if (_busy) return;
    _busy = true;
    try {
      final a = await ref.read(logActionsProvider.future);
      for (final id in r.ids) {
        await a.undo(id);
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final view = ref.watch(nowViewProvider).value;
    final axiom = view?.ctx.items[widget.axiomId]?.latest;
    if (view == null || axiom == null) return const WallScreen(children: []);
    final today = view.ctx.mizanDay;
    final look = Look.of(context), t = look.t, l = context.l10n;
    final n = context.n;
    Widget label(String v) => look.text(v, t.secondary, color: look.muted);

    // Today's other hours start from the commitment's own, if clocks.
    final own = axiom.timings.whereType<WindowTiming>().firstOrNull;
    final start = _start ??= own?.start is ClockRef
        ? own!.start as ClockRef
        : const ClockRef(9, 0);
    final end = _end ??= own?.end is ClockRef
        ? own!.end as ClockRef
        : const ClockRef(17, 0);
    Widget hours() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        label(l.windowFrom),
        look.clock(
          start.hour,
          start.minute,
          (h, m) => setState(() => _start = ClockRef(h, m)),
          key: exStartKey,
          hourName: l.hourName,
          minuteName: l.minuteName,
          digits: n,
        ),
        look.gap(3),
        label(l.windowUntil),
        look.clock(
          end.hour,
          end.minute,
          (h, m) => setState(() => _end = ClockRef(h, m)),
          key: exEndKey,
          hourName: l.hourName,
          minuteName: l.minuteName,
          digits: n,
        ),
      ],
    );
    final payload = {
      'start': hmText(start.hour, start.minute),
      'end': hmText(end.hour, end.minute),
    };
    String date(int i) => dateWords(l, today.addDays(i), n);

    final first = today.addDays(_from);
    final rows = exceptionRows(widget.axiomId, view.ctx.events, today);
    return WallScreen(
      children: [
        look.text(
          l.exceptionsTitle(axiom.name),
          t.title,
          weight: FontWeight.w600,
        ),
        look.gap(4),
        look.choices(
          [
            (_Form.none, l.exOffToday),
            (_Form.hours, l.exHoursToday),
            (_Form.period, l.exPeriod),
          ],
          (f) => f == _form && f != _Form.none,
          (f) {
            if (f == _Form.none) {
              _log([today], EventKind.axiomOff, {});
            } else {
              setState(() => _form = f);
            }
          },
          keyOf: (f) => switch (f) {
            _Form.none => offTodayKey,
            _Form.hours => hoursTodayKey,
            _Form.period => periodKey,
          },
        ),
        if (_form == _Form.hours) ...[
          look.gap(4),
          hours(),
          look.gap(4),
          look.slab(
            l.exSetHours,
            () => _log([today], EventKind.axiomHoursChanged, payload),
            key: setHoursKey,
            accent: true,
          ),
        ],
        if (_form == _Form.period) ...[
          look.gap(4),
          label(l.exFirstDay),
          look.wheel(
            key: periodFromKey,
            count: 366,
            value: _from,
            label: date,
            onChanged: (i) => setState(() => _from = i),
            name: l.exFirstDay,
          ),
          look.gap(3),
          label(l.exLastDay),
          look.wheel(
            key: periodToKey,
            count: maxPeriodDays,
            value: _to,
            label: (i) => dateWords(l, first.addDays(i), n),
            onChanged: (i) => setState(() => _to = i),
            name: l.exLastDay,
          ),
          look.gap(3),
          look.choices(
            [(false, l.exPeriodOff), (true, l.exPeriodHours)],
            (v) => v == _otherHours,
            (v) => setState(() => _otherHours = v),
            keyOf: (v) => v ? periodHoursKey : periodOffKey,
          ),
          if (_otherHours) ...[look.gap(3), hours()],
          look.gap(4),
          look.slab(
            l.exApply,
            () => _log(
              [for (var i = 0; i <= _to; i++) first.addDays(i)],
              _otherHours ? EventKind.axiomHoursChanged : EventKind.axiomOff,
              _otherHours ? payload : const {},
              period: true,
            ),
            key: periodApplyKey,
            accent: true,
          ),
        ],
        look.gap(6),
        look.text(l.exUpcoming, t.title, weight: FontWeight.w600),
        look.gap(2),
        if (rows.isEmpty) look.text(l.exNone, t.body, color: look.muted),
        for (final r in rows) ...[
          look.gap(3),
          look.text(
            r.kind == EventKind.axiomOff
                ? l.exPeriodOff
                : l.exRowHours(
                    context.n('${r.start}'.padLeft(5, '0')),
                    context.n('${r.end}'.padLeft(5, '0')),
                  ),
            t.body,
            weight: FontWeight.w600,
          ),
          look.text(
            r.days == 1
                ? dateWords(l, r.first, n)
                : l.exRowRange(
                    dateWords(l, r.first, n),
                    dateWords(l, r.last, n),
                  ),
            t.body,
            color: look.muted,
          ),
          if (r.days > 1)
            look.text(
              l.exRowDays(r.days, n(r.days)),
              t.secondary,
              color: look.muted,
            ),
          look.link(r.days > 1 ? l.exUndoPeriod : l.exUndo, () => _undo(r)),
        ],
      ],
    );
  }
}
