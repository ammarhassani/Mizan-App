import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mizan_engine/mizan_engine.dart' hide SeasonCard;

import '../../../app/l10n_ext.dart';
import '../../../app/providers.dart';
import '../../../app/ui_providers.dart';
import '../../../design/look.dart';
import '../../../design/route.dart';
import '../../../design/tokens.dart';
import '../../habits/habit_library.dart';
import 'card_input.dart';

/// A Hijri-season card: worship, so the habit's frond (no crescent: the
/// design keeps clear of that cliché), its body if it has one, the
/// scholars-differ note, its progress when capped ("2 of 6"), and its
/// sources. [also] are cards shown as this one (new_moon with
/// monthly_recap): their title and body follow.
class SeasonCard extends ConsumerWidget {
  const SeasonCard(this.input, {super.key, this.also = const []});
  final CardInput input;
  final List<NowCard> also;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final look = Look.of(context), l = context.l10n;
    final content = ref.watch(contentProvider).requireValue;
    final CardInput(:card, :ctx) = input;
    SeasonCardDef? def(String id) =>
        content.seasons.cards.where((d) => d.id == id).firstOrNull;
    final d = def(card.ref.id);
    final others = [for (final c in also) ?def(c.ref.id)];
    final h = ctx.clock.hijriDaytime(ctx.mizanDay);

    final lines = <String?>[
      // The engine's own fresh-start card has no definition.
      if (d == null) context.pick(content.copy.freshStart),
      if (d?.body case final body?) context.pick(body),
      if (d?.scholarsDiffer ?? false) context.pick(content.copy.scholarsDiffer),
      if (card.optional) l.optional,
      if (d?.maxCompletionsInWindow case final max?)
        l.ofCount(
          context.n(
            ctx.events
                .forRef(card.ref)
                .where((e) => e.kind == EventKind.done)
                .where((e) {
                  final eh = ctx.clock.hijriDaytime(e.mizanDay);
                  return eh.year == h.year && eh.month == h.month;
                })
                .length,
          ),
          context.n(max),
        ),
    ];
    final extra = <Widget>[];
    if (card.ref.id == 'ramadan_khatma') {
      final (plan, floor) = _khatma(
        ctx,
        ref.watch(enrollmentsProvider).value ?? const {},
      );
      // Once the user chose their own floor this Ramadan, the card keeps
      // it, with no offer, until Eid.
      final kept = ctx.events.forRef(card.ref).any((e) {
        final eh = ctx.clock.hijriDaytime(e.mizanDay);
        return e.kind == EventKind.skipped &&
            e.payload['keepFloor'] == true &&
            eh.year == h.year &&
            eh.month == 9;
      });
      if (floor != null && kept) {
        lines.add(l.yourPace(floor.round(), context.qty(floor)));
      } else {
        final pages = plan.pagesPerDay;
        lines.add(l.khatmaPerDay(pages.round(), context.qty(pages)));
        if (floor != null && plan.stretch) {
          // No pressure: keeping one's own floor ends the card for today.
          extra.add(
            look.link(l.keepPages(floor.round(), context.qty(floor)), () {
              if (input.claim()) {
                input.log(EventKind.skipped, payload: {'keepFloor': true});
              }
            }),
          );
        }
      }
    }
    // Only with a habit kept in Ramadan to choose (spec §6.11).
    if (card.ref.id == 'eid_taper' &&
        taperChoices(
          ctx,
          content,
          ref.watch(enrollmentsProvider).value ?? const {},
        ).isNotEmpty) {
      extra.add(
        look.link(
          l.eidTaperChoose,
          () => Navigator.push(
            context,
            ClayRoute<void>(context, builder: (_) => const EidTaperScreen()),
          ),
        ),
      );
    }
    for (final o in others) {
      lines
        ..add(context.pick(o.title))
        ..add(o.body == null ? null : context.pick(o.body!));
    }
    final refs = {...?d?.references, for (final o in others) ...o.references};
    if (refs.isNotEmpty) lines.add(context.joinList([...refs]));
    return SwipeCard(
      input: input,
      body: look.body(
        look.mark(MizanKind.habit),
        d == null ? l.freshStart : context.pick(d.title),
        lines,
        extra: [if (extra.isNotEmpty) look.gap(2), ...extra],
      ),
    );
  }
}

/// The Ramadan khatma plan for the rest of the month, from the pages read
/// on the user's `quran_wird` habit since 1 Ramadan, and that habit's floor
/// (null when not on the path).
(KhatmaPlan, double?) _khatma(
  DayContext ctx,
  Map<String, PathEnrollment> enrolled,
) {
  final clock = ctx.clock, today = ctx.mizanDay;
  final h = clock.hijriDaytime(today);
  final offset = clock.settings.hijriOffsetDays;
  final start = civilOf(HijriDate(h.year, 9, 1), offsetDays: offset);
  final eid = civilOf(HijriDate(h.year, 10, 1), offsetDays: offset);
  final e = enrolled.values
      .where((e) => e.pathId == 'quran_wird' && ctx.items.containsKey(e.itemId))
      .firstOrNull;
  final floor = e == null ? null : currentFloor(e, ctx.events);
  var read = 0.0;
  if (e != null) {
    for (final ev in ctx.events.forRef(ItemRef.item(e.itemId))) {
      if (ev.mizanDay.compareTo(start) < 0 ||
          ev.mizanDay.compareTo(today) >= 0) {
        continue;
      }
      read += switch (ev.kind) {
        // A bare done on a cumulative path counts the floor in force.
        EventKind.done => ev.amount ?? floor!,
        EventKind.partial || EventKind.amountAdded => ev.amount ?? 0,
        _ => 0,
      };
    }
  }
  return (
    khatmaPlan(
      pagesRead: read.round(),
      daysLeft: math.max(1, today.daysUntil(eid)),
      floor: floor ?? 1,
    ),
    floor,
  );
}
