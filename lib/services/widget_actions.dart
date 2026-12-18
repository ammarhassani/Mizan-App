import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

import '../app/headless.dart';
import '../app/l10n_ext.dart' show amountText;
import '../app/now_controller.dart';
import '../app/providers.dart';

/// What came of a widget tap. Stale: the tap no longer matches a fresh
/// queue. Refused: a critical dose or a prayer. Invalid: not one of ours.
enum WidgetActionResult { logged, stale, refused, invalid }

/// Answers a widget's Done or quick-add, as the snapshot writes them:
/// `mizan://widget/done?item=<id>&occ=<occurrenceKey>&day=<yyyy-mm-dd>` and
/// `mizan://widget/add?item=<id>&amount=<n>&day=<yyyy-mm-dd>`. Logs only what
/// a fresh queue still offers on that Mizan day, through [LogActions.log]:
/// a plain append, no read inside the write, as the app may hold the file.
Future<WidgetActionResult> handleWidgetUri(
  ProviderContainer c,
  Uri? uri,
) async {
  final q = uri?.queryParameters ?? const <String, String>{};
  final id = q['item'], occ = q['occ'], amount = q['amount'], day = q['day'];
  final action = uri?.scheme == 'mizan' && uri?.host == 'widget'
      ? uri?.path
      : null;
  final done = action == '/done';
  if ((!done && action != '/add') ||
      id == null ||
      DateTime.tryParse(day ?? '') == null ||
      (done ? occ == null : amount == null)) {
    return WidgetActionResult.invalid;
  }
  // A prayer is answered in the app: its widget tap only opens it.
  bool prayer(String? s) => s?.startsWith('${RefType.prayer.name}:') ?? false;
  if (prayer(id) || prayer(occ)) return WidgetActionResult.refused;
  final ref = ItemRef.item(id);
  if (done && !occ!.startsWith('${ref.key}|')) {
    return WidgetActionResult.invalid; // another item's occurrence
  }

  final loader = await c.read(dayContextLoaderProvider.future);
  final clock = loader.clock;
  final now = tz.TZDateTime.from(c.read(clockProvider).now(), clock.loc.zone);
  final today = clock.mizanDayOf(now);
  final h = loader.items[id];
  if (h == null) return WidgetActionResult.stale; // deleted since
  final item = h.at(today) ?? h.latest;
  // Red line 4: a dose is never Done from a widget.
  if (item.critical) return WidgetActionResult.refused;
  final amountAdded = item.quickAdds
      .where((x) => amountText(x) == amount)
      .firstOrNull;
  if (!done && amountAdded == null) return WidgetActionResult.invalid;
  if (day != today.toIso()) return WidgetActionResult.stale;

  // The queue only offers a live item due today, not yet done.
  final ctx = loader.load(today);
  final key = done
      ? (_offers(ctx, now, occ!) ? occ : null)
      : _open(
          buildNowQueue(now, ctx),
        ).where((e) => e.ref == ref).firstOrNull?.occurrenceKey;
  if (key == null) return WidgetActionResult.stale;
  await (await c.read(logActionsProvider.future)).log(
    done ? EventKind.done : EventKind.amountAdded,
    ref: ref,
    occurrenceKey: key,
    amount: amountAdded,
  );
  return WidgetActionResult.logged;
}

/// Today's list rows neither done nor answered.
Iterable<TodayEntry> _open(NowQueue q) => [
  ...q.todaysList.intake,
  ...q.todaysList.habits,
  ...q.todaysList.tasks,
].where((e) => !e.done && e.answer == null);

/// Whether a fresh queue offers occurrence [occ]: now, or at its start later
/// today (a widget shows the next card coming, with its Done).
bool _offers(DayContext ctx, tz.TZDateTime now, String occ) {
  bool at(tz.TZDateTime t) {
    final q = buildNowQueue(t, ctx);
    return q.cards.any((c) => c.occurrenceKey == occ) ||
        _open(q).any((e) => e.occurrenceKey == occ);
  }

  if (at(now)) return true;
  final DayContext(:clock, mizanDay: day, :events, :items) = ctx;
  final periods = statePeriodsFrom(events);
  // Found as the snapshot finds its instants.
  final start = expandOccurrences(
    day,
    items: items.values,
    clock: clock,
    events: events,
    weekStart: clock.settings.weekStart,
    travelling: onTheRoad(clock.mizanDayWindow(day).start, periods),
    coveredBySick: sickAxiomIds(day, items.values, periods, clock),
  ).where((o) => o.key == occ).firstOrNull?.start;
  return start != null &&
      start.isAfter(now) &&
      clock.mizanDayOf(start) == day &&
      at(start);
}

// Android sends taps queued before the engine started all at once: one at a
// time, so a double tap meets the first one's write.
Future<void> _taps = Future.value();

/// The widgets' background entry point (home_widget). Boots the services
/// without screens, answers [uri], then replans and republishes whatever
/// came of it. Never throws. [database] and [overrides] are for tests.
@pragma('vm:entry-point')
Future<void> widgetCallback(
  Uri? uri, {
  File? database,
  List<Override> overrides = const [],
}) => _taps = _taps.then((_) => _tap(uri, database, overrides));

Future<void> _tap(Uri? uri, File? database, List<Override> overrides) async {
  try {
    await runHeadless(
      (c) async {
        try {
          if (await handleWidgetUri(c, uri) == WidgetActionResult.logged) {
            // Drift reports the write a moment later; the replan reads it now.
            c.invalidate(eventsProvider);
          }
        } finally {
          await c.read(notificationSchedulerProvider).runNow();
        }
      },
      database: database,
      overrides: overrides,
    );
  } catch (e) {
    debugPrint('Mizan widget tap failed: $e');
  }
}
