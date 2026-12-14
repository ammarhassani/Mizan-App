import 'dart:convert';

import 'package:mizan_engine/mizan_engine.dart';
import 'package:test/test.dart';

final day = CivilDate(2026, 12, 14);
final ref = ItemRef.item('a');

LogEvent ev(
  String id,
  int minute,
  EventKind kind, {
  ItemRef? r,
  String? occ,
  Map<String, Object?> payload = const {},
}) => LogEvent(
  id: id,
  occurredAtUtc: DateTime.utc(2026, 12, 14, 10, minute),
  mizanDay: day,
  hijri: HijriDate(1448, 6, 3),
  tzName: 'UTC',
  ref: r ?? ref,
  occurrenceKey: occ,
  kind: kind,
  payload: payload,
);

LogEvent undo(String id, int minute, String target) =>
    ev(id, minute, EventKind.undo, payload: {'eventId': target});

List<String> ids(Iterable<LogEvent> e) => e.map((x) => x.id).toList();

void main() {
  test('ItemRef key round trip', () {
    final refs = [
      ItemRef.item('x1'),
      ItemRef.prayer(PrayerId.asr),
      ItemRef.season('ramadan'),
      ItemRef.none(),
    ];
    for (final r in refs) {
      expect(ItemRef.parse(r.key), r);
    }
    expect(ItemRef.none().key, 'none:');
    expect(ItemRef.prayer(PrayerId.fajr).key, 'prayer:fajr');
    expect(() => ItemRef.parse('bogus:x'), throwsFormatException);
    expect(() => ItemRef.parse('prayer:zuhr'), throwsFormatException);
  });

  test('occurrenceKey format', () {
    expect(occurrenceKey(ref, day, 2), 'item:a|2026-12-14|2');
  });

  test('LogEvent JSON round trip through jsonEncode', () {
    final e = LogEvent(
      id: 'e1',
      occurredAtUtc: DateTime.utc(2026, 12, 14, 10, 5),
      mizanDay: day,
      hijri: HijriDate(1448, 6, 3),
      tzName: 'Asia/Riyadh',
      ref: ItemRef.prayer(PrayerId.fajr),
      occurrenceKey: 'k',
      kind: EventKind.amountAdded,
      amount: 3,
      payload: {
        'n': 1,
        'l': [1, 'a'],
      },
    );
    final back = LogEvent.fromJson(
      jsonDecode(jsonEncode(e.toJson())) as Map<String, Object?>,
    );
    expect(back, e);
    expect(back.occurredAtUtc.isUtc, isTrue);
    expect(back.amount, 3.0);
    final bare = ev('e2', 1, EventKind.done);
    expect(
      LogEvent.fromJson(
        jsonDecode(jsonEncode(bare.toJson())) as Map<String, Object?>,
      ),
      bare,
    );
  });

  group('EffectiveEvents', () {
    test('(a) undo removes target', () {
      final e = EffectiveEvents([
        ev('1', 1, EventKind.done),
        undo('2', 2, '1'),
      ]);
      expect(e.events, isEmpty);
    });

    test('(b) undo of undo restores target', () {
      final e = EffectiveEvents([
        ev('1', 1, EventKind.done),
        undo('2', 2, '1'),
        undo('3', 3, '2'),
      ]);
      expect(ids(e.events), ['1']);
    });

    test('(c) undo of stateStarted removes it', () {
      final e = EffectiveEvents([
        ev('1', 1, EventKind.stateStarted),
        undo('2', 2, '1'),
      ]);
      expect(e.events, isEmpty);
    });

    test('(d) undo of missing id ignored', () {
      final e = EffectiveEvents([
        ev('1', 1, EventKind.done),
        undo('2', 2, 'nope'),
      ]);
      expect(ids(e.events), ['1']);
    });

    test('(e) forOccurrence filters, time order; forRef/onDay', () {
      final other = ItemRef.item('b');
      final e = EffectiveEvents([
        ev('3', 3, EventKind.done, occ: 'k'),
        ev('1', 1, EventKind.partial, occ: 'k'),
        ev('2', 2, EventKind.done, occ: 'z'),
        ev('4', 4, EventKind.done, r: other),
      ]);
      expect(ids(e.forOccurrence('k')), ['1', '3']);
      expect(ids(e.forRef(other)), ['4']);
      expect(ids(e.onDay(day)), ['1', '2', '3', '4']);
      expect(e.onDay(CivilDate(2026, 12, 15)), isEmpty);
    });

    test('same timestamp resolves by id', () {
      final e = EffectiveEvents([
        undo('b', 5, 'a'),
        ev('a', 5, EventKind.done),
      ]);
      // order a, b: undo b is newest and cancels a
      expect(e.events, isEmpty);
    });
  });
}
