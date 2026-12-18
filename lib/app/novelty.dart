import 'package:mizan_engine/mizan_engine.dart';

/// The latest Mizan day something new was introduced: an accepted step-up
/// or a declined offer (an offer shown). Null when none yet.
CivilDate? lastIntroducedOn(
  EffectiveEvents events,
  Map<String, CivilDate> stepUpDeclines,
) {
  CivilDate? last;
  for (final d in [
    for (final e in events.events)
      if (e.kind == EventKind.stepUpAccepted) e.mizanDay,
    ...stepUpDeclines.values,
  ]) {
    if (last == null || d.compareTo(last) > 0) last = d;
  }
  return last;
}
