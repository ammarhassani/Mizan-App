import 'dart:math' as math;
import 'dart:ui' show Brightness;

import 'package:intl/intl.dart' show Bidi;
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../design/tokens.dart';
import '../l10n/app_localizations.dart';
import '../l10n/digits.dart';
import 'l10n_ext.dart';

/// What every home-screen widget shows, version 1, every word and number
/// already written in the user's language and digits. A contract: the
/// native widgets read its JSON (plan 06, Tasks 5 and 13).
class WidgetSnapshot {
  const WidgetSnapshot(this._json);
  final Map<String, Object?> _json;
  Map<String, Object?> toJson() => _json;
}

const _maxNext = 8, _maxToday = 5;

typedef _Entry = ({
  int seq,
  tz.TZDateTime from,
  tz.TZDateTime until,
  String title,
  String when,
  String kind,
  String? action,
  PrayerId? prayer,
});

/// The snapshot at [now]: [today] is its Mizan day, [tomorrow] the next.
///
/// `next` is the timed cards the Now queue shows over the two days, each
/// as the queue has it when it comes up, by start; a prayer goes ahead of
/// every item its window overlaps (red line 1). A widget shows the first
/// entry in list order with `from <= now < until`, else the one with the
/// smallest `from > now`; an empty or unreadable snapshot is its neutral
/// state. Anytime items are only in `today` (red line 9). A critical dose
/// never has a Done, and its name shows nowhere, an anchor included, unless
/// the user chose so for the lock screen (red line 4). While prayers are
/// hidden (Excused) none is named (red line 10). Nothing republishes at
/// Fajr or Maghrib, so `todayUntil` (the next Fajr) and `hijriUntil` (the
/// next Maghrib) say when `today` and `hijri` stop holding; tomorrow's
/// cards carry no Done.
WidgetSnapshot buildWidgetSnapshot({
  required tz.TZDateTime now,
  required DayContext today,
  required DayContext tomorrow,
  required AppLocalizations l,
  required bool arabicDigits,
  required MizanTokens tokens,
}) {
  final clock = today.clock;
  String hm(DateTime t) => clockWord(t, arabic: arabicDigits);
  String digits(int n) => formatDigits('$n', arabic: arabicDigits);
  // A critical dose is named only if the user chose so for the lock screen.
  bool unnamed(Item? i) => i != null && i.critical && !i.showNameOnLockScreen;
  String title(Item i) => unnamed(i) ? l.reminderGeneric : i.name;
  // The scheme widget taps send back (Task 4).
  String uri(String action, Map<String, String> q) => Uri(
    scheme: 'mizan',
    host: 'widget',
    path: '/$action',
    queryParameters: q,
  ).toString();

  final entries = <String, _Entry>{};
  for (final ctx in [today, tomorrow]) {
    final day = ctx.mizanDay;
    final periods = statePeriodsFrom(ctx.events);
    final road = onTheRoad(clock.mizanDayWindow(day).start, periods);
    // Every instant a card can come up at: now, each prayer, each timed
    // occurrence. The queue there says whether it shows and how.
    // ponytail: a card held back at its start (during a commitment) and
    // shown at the commitment's end is missed until the next publish.
    final instants = {
      now,
      ...clock.prayerDay(day).start.values,
      for (final o in expandOccurrences(
        day,
        items: ctx.items.values,
        clock: clock,
        events: ctx.events,
        weekStart: clock.settings.weekStart,
        travelling: road,
        coveredBySick: sickAxiomIds(day, ctx.items.values, periods, clock),
      ))
        ?o.start,
    }.where((t) => !t.isBefore(now) && clock.mizanDayOf(t) == day);
    for (final t in instants) {
      for (final c in buildNowQueue(t, ctx).cards) {
        if (c.level == Ladder.season || entries.containsKey(c.occurrenceKey)) {
          continue;
        }
        final prayer = c.ref.type == RefType.prayer
            ? PrayerId.values.byName(c.ref.id)
            : null;
        final item = prayer == null ? ctx.items[c.ref.id]!.at(day)! : null;
        entries[c.occurrenceKey] = (
          seq: entries.length,
          from: c.start!,
          // A prayer shows as long as it is owed, as its card does.
          until: prayer == null
              ? c.deadline!
              : clock
                    .prayerDay(day)
                    .fullWindow(prayer, travelling: onTheRoad(t, periods))
                    .end,
          title: prayer != null
              ? prayerWord(l, prayer, jumuah: c.isJumuah)
              : title(item!),
          when: switch (item?.timings[c.index]) {
            // "After <dose> is done" would name it: its time instead.
            AfterEventTiming(anchor: ItemDoneAnchor(:final itemId))
                when unnamed(ctx.items[itemId]?.latest) =>
              hm(c.start!),
            AfterEventTiming(:final anchor) => afterOnWord(
              l,
              anchor,
              ctx,
              arabic: arabicDigits,
            ),
            _ => hm(c.dueAt ?? c.start!),
          },
          kind: item?.kind.name ?? 'prayer',
          prayer: prayer,
          // A prayer opens the app; a dose is answered there, never Done.
          // Tomorrow's would be stale until Fajr: the next publish has it.
          action: item == null || item.critical || day != today.mizanDay
              ? null
              : uri('done', {
                  'item': item.id,
                  'occ': c.occurrenceKey,
                  'day': day.toIso(),
                }),
        );
      }
    }
  }
  bool overlap(_Entry a, _Entry b) =>
      a.from.isBefore(b.until) && b.from.isBefore(a.until);
  final next = entries.values.toList()
    ..sort((a, b) {
      int prayerFirst(_Entry e) => e.kind == 'prayer' ? 0 : 1;
      final c = a.from.compareTo(b.from);
      final p = prayerFirst(a) - prayerFirst(b);
      // Then as the queue had them: combined prayers in order (R63).
      return c != 0 ? c : (p != 0 ? p : a.seq - b.seq);
    });
  // Red line 1: a prayer goes ahead of every item its window overlaps, so
  // at any instant the first entry covering it is a prayer if one does.
  for (var i = 0; i < next.length; i++) {
    if (next[i].kind != 'prayer') continue;
    final j = next.indexWhere((e) => e.kind != 'prayer' && overlap(e, next[i]));
    if (j >= 0 && j < i) next.insert(j, next.removeAt(i));
  }
  final shown = next.take(_maxNext).toList();
  final builtAt = now.millisecondsSinceEpoch;
  final cap = builtAt + const Duration(hours: 24).inMilliseconds;

  final queue = buildNowQueue(now, today);
  final list = queue.todaysList;
  bool open(TodayEntry e) => !e.done && e.answer == null;
  final all = [...list.intake, ...list.habits, ...list.tasks];
  final rows = [...all.where(open), ...all.where((e) => !open(e))];
  final more = math.max(0, rows.length - _maxToday);
  Map<String, Object?> row(TodayEntry e) {
    final item = today.items[e.ref.id]!.at(today.mizanDay)!;
    final day = today.mizanDay.toIso();
    final tickable = open(e) && !item.critical;
    // An amount is added, never ticked, as on Today's list.
    final measured =
        item.amountType == AmountType.measure && item.target != null;
    final q = item.quickAdds.firstOrNull;
    return {
      'title': title(item),
      'done': e.done,
      'action': tickable && !measured
          ? uri('done', {'item': item.id, 'occ': e.occurrenceKey, 'day': day})
          : null,
      'add': tickable && measured && q != null
          ? {
              'label': plusAmountWord(
                l,
                q,
                item.unit ?? '',
                arabic: arabicDigits,
              ),
              'uri': uri('add', {
                'item': item.id,
                'amount': amountText(q),
                'day': day,
              }),
            }
          : null,
    };
  }

  Map<String, int> colors(MizanPalette p) => {
    'wall': p.wall.toARGB32(),
    'wallShade': p.wallShade.toARGB32(),
    'ink': p.ink.toARGB32(),
    'inkSoft': p.inkSoft.toARGB32(),
    'accent': p.accent.toARGB32(),
    'onAccent': p.onAccent.toARGB32(),
  };

  final h = clock.hijriAt(now);
  // As hijriAt turns it: at the Maghrib of now's civil day, or the next.
  final local = tz.TZDateTime.from(now, clock.loc.zone);
  tz.TZDateTime maghrib(int d) => clock
      .prayerDay(CivilDate(local.year, local.month, local.day).addDays(d))
      .start[PrayerId.maghrib]!;
  final hijriUntil = now.isBefore(maghrib(0)) ? maghrib(0) : maghrib(1);
  return WidgetSnapshot({
    'v': 1,
    'rtl': Bidi.isRtlLanguage(l.localeName),
    'builtAt': builtAt,
    // The digit setting, for the native countdown, which writes the
    // device's digits: it shows only when they are the same (R10).
    'arabicDigits': arabicDigits,
    // The latest end shown, but no later than a day on.
    'validUntil': math.min(
      cap,
      shown.isEmpty
          ? cap
          : shown.map((e) => e.until.millisecondsSinceEpoch).reduce(math.max),
    ),
    'palette': {
      for (final b in Brightness.values) b.name: colors(tokens.palette(b)),
    },
    'strings': {
      'next': l.widgetNext,
      'nothingDue': l.widgetNothingDue,
      'openApp': l.widgetOpenApp,
      'done': l.done,
      'more': more == 0 ? '' : l.digestMore(digits(more)),
    },
    'next': [
      for (final e in shown)
        {
          'from': e.from.millisecondsSinceEpoch,
          'until': e.until.millisecondsSinceEpoch,
          'title': e.title,
          'when': e.when,
          'kind': e.kind,
          'action': e.action,
        },
    ],
    'today': [for (final e in rows.take(_maxToday)) row(e)],
    'todayMore': more,
    // Its Mizan day ends at the next Fajr: past it the list is yesterday's.
    'todayUntil': clock
        .mizanDayWindow(today.mizanDay)
        .end
        .millisecondsSinceEpoch,
    // Null while prayers are hidden: the countdown names none.
    'prayer': switch (queue.nextPrayer) {
      final p? => {
        // As its card names it: Jumu'ah on a Friday, unless on the road.
        'name':
            entries.values
                .where(
                  (e) =>
                      e.prayer == p &&
                      e.from.isAtSameMomentAs(queue.nextPrayerAt),
                )
                .firstOrNull
                ?.title ??
            prayerWord(l, p),
        'at': queue.nextPrayerAt.millisecondsSinceEpoch,
        'when': hm(queue.nextPrayerAt),
      },
      null => null,
    },
    'hijri': l.hijriDate(
      digits(h.day),
      l.hijriMonth('m${h.month}'),
      digits(h.year),
    ),
    'hijriUntil': hijriUntil.millisecondsSinceEpoch,
  });
}
