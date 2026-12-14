import 'dart:async';

import 'package:mizan_engine/mizan_engine.dart';

import '../data/repos/event_log.dart';

/// The complete effective history in memory (R80): the engine needs all of
/// it, so a day never queries the events table. The log is append-only, so
/// a change is the rows past the last one seen; anything else (deleteAll,
/// a restore) reloads everything.
class EventCache {
  final EventLog _log;
  EventCache(this._log);

  final _all = <LogEvent>[]; // rowid order
  int _lastRowId = 0;
  EffectiveEvents events = EffectiveEvents(const []);

  bool _failed = false; // the last refresh threw: the next success emits

  /// Pulls new rows; returns whether anything changed, or the last refresh
  /// failed (so a recovery, say deleteAll after a corrupt row, is emitted).
  Future<bool> refresh() async {
    final failed = _failed;
    _failed = true;
    final changed = await _pull();
    _failed = false;
    return changed || failed;
  }

  Future<bool> _pull() async {
    // Inclusive, so the first row proves the last one seen is still there:
    // after deleteAll sqlite reuses rowids, and a count alone can match.
    final rows = await _log.rowsFrom(_lastRowId);
    final kept =
        _all.isEmpty ||
        (rows.isNotEmpty &&
            rows.first.$1 == _lastRowId &&
            rows.first.$2.id == _all.last.id);
    final fresh = _all.isEmpty ? rows : rows.skip(1).toList();
    if (!kept || await _log.count() != _all.length + fresh.length) {
      _all.clear();
      _lastRowId = 0;
      events = EffectiveEvents(const []);
      _append(await _log.rowsFrom(0));
    } else if (fresh.isEmpty) {
      return false;
    } else {
      _append(fresh);
    }
    events = EffectiveEvents(_all);
    return true;
  }

  void _append(List<(int, LogEvent)> rows) {
    if (rows.isEmpty) return;
    _all.addAll([for (final r in rows) r.$2]);
    _lastRowId = rows.last.$1;
  }

  /// The history now, then after each change to the log.
  Stream<EffectiveEvents> watch() {
    late final StreamSubscription<int> sub;
    late final StreamController<bool> pulls; // true: the first load
    pulls = StreamController(
      // Listen to the log before the first load, so no append slips by.
      onListen: () {
        sub = _log.watchVersion().listen((_) => pulls.add(false));
        pulls.add(true);
      },
      onCancel: () => sub.cancel(),
    );
    // asyncExpand runs one refresh at a time.
    return pulls.stream.asyncExpand((first) async* {
      if (await refresh() || first) yield events;
    });
  }
}
