import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizan/app/event_cache.dart';
import 'package:mizan/data/db/database.dart';
import 'package:mizan/data/repos/event_log.dart';
import 'package:mizan_engine/mizan_engine.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  late tz.Location rz;
  late DayClock clock;
  setUpAll(() {
    initEngineTimeZones();
    rz = tz.getLocation('Asia/Riyadh');
    clock = DayClock(
      const GeoLocation(24.7136, 46.6753, 'Asia/Riyadh'),
      PrayerSettings.defaults(method: CalcMethod.ummAlQura),
    );
  });

  late MizanDatabase db;
  late EventLog log;
  setUp(() {
    db = MizanDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    log = EventLog(db);
  });

  var minute = 0;
  LogEvent ev(String id, {EventKind kind = EventKind.done, String? target}) =>
      clock.stamp(
        id: id,
        at: tz.TZDateTime(rz, 2026, 12, 14, 9, minute++),
        ref: const ItemRef.item('h1'),
        kind: kind,
        payload: {'eventId': ?target},
      );
  List<String> ids(EventCache c) => [for (final e in c.events.events) e.id];

  test('appends are picked up incrementally; undo applies', () async {
    final cache = EventCache(log);
    await log.append(ev('a'));
    expect(await cache.refresh(), isTrue);
    final a = cache.events.events.single;
    await log.appendAll([ev('b'), ev('c')]);
    expect(await cache.refresh(), isTrue);
    expect(ids(cache), ['a', 'b', 'c']);
    expect(cache.events.events.first, same(a), reason: 'old rows not re-read');
    expect(await cache.refresh(), isFalse);
    await log.append(ev('u', kind: EventKind.undo, target: 'b'));
    expect(await cache.refresh(), isTrue);
    expect(ids(cache), ['a', 'c']);
  });

  test('deleteAll then appends: full reload, even when the count matches '
      'and new rows reuse old rowids', () async {
    final cache = EventCache(log);
    await log.appendAll([ev('a'), ev('b')]);
    await cache.refresh();
    await log.deleteAll();
    // Rowids restart at 1: x=1, y=2 (the cached last rowid), z=3, so
    // "rowid > 2" alone finds one row and 2 + 1 == COUNT(*).
    await log.appendAll([ev('x'), ev('y'), ev('z')]);
    expect(await cache.refresh(), isTrue);
    expect(ids(cache), ['x', 'y', 'z']);

    await log.deleteAll();
    expect(await cache.refresh(), isTrue);
    expect(ids(cache), isEmpty);
  });

  test('deleteAll of one cached row, then one append', () async {
    final cache = EventCache(log);
    await log.append(ev('a'));
    await cache.refresh();
    await log.deleteAll();
    await log.append(ev('b'));
    await cache.refresh();
    expect(ids(cache), ['b']);
  });

  test('watch emits the history, then each change', () async {
    await log.append(ev('a'));
    final seen = <List<String>>[];
    final sub = EventCache(
      log,
    ).watch().listen((e) => seen.add([for (final x in e.events) x.id]));
    addTearDown(sub.cancel);
    Future<void> settle() =>
        Future<void>.delayed(const Duration(milliseconds: 50));
    await settle();
    await log.append(ev('b'));
    await settle();
    await log.deleteAll();
    await settle();
    expect(seen, [
      ['a'],
      ['a', 'b'],
      <String>[],
    ]);
  });

  test('50,000 events: load into the cache + EffectiveEvents < 1 s', () async {
    final base = DateTime.utc(2026, 1, 1);
    await db.batch((b) {
      b.insertAll(db.events, [
        for (var i = 0; i < 50000; i++)
          EventsCompanion.insert(
            id: 'e$i',
            occurredAtUtc: base
                .add(Duration(minutes: i))
                .microsecondsSinceEpoch,
            mizanDay: base
                .add(Duration(minutes: i))
                .toIso8601String()
                .substring(0, 10),
            hijri: '1447-07-01',
            tzName: 'UTC',
            refKey: 'item:h1',
            kind: 'done',
            payload: '{}',
          ),
      ]);
    });
    final sw = Stopwatch()..start();
    final cache = EventCache(log);
    await cache.refresh();
    sw.stop();
    // ignore: avoid_print
    print('50k events into cache: ${sw.elapsedMilliseconds} ms');
    expect(cache.events.events.length, 50000);
    expect(sw.elapsedMilliseconds, lessThan(1000));
  });
}
