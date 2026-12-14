import 'anchor.dart';

/// A time of day: either a wall-clock time or an offset from an anchor.
sealed class TimeRef {
  const TimeRef();

  Map<String, Object?> toJson();

  static TimeRef fromJson(Map<String, Object?> j) => switch (j['type']) {
    'clock' => ClockRef(j['hour'] as int, j['minute'] as int),
    'anchorOffset' => AnchorOffsetRef(
      AnchorRef.fromJson((j['anchor'] as Map).cast()),
      Duration(minutes: j['offsetMinutes'] as int),
    ),
    final t => throw FormatException('Unknown time ref type', t),
  };
}

final class ClockRef extends TimeRef {
  final int hour, minute;
  const ClockRef(this.hour, this.minute);
  @override
  Map<String, Object?> toJson() => {
    'type': 'clock',
    'hour': hour,
    'minute': minute,
  };
  @override
  bool operator ==(Object other) =>
      other is ClockRef && other.hour == hour && other.minute == minute;
  @override
  int get hashCode => Object.hash('clock', hour, minute);
}

final class AnchorOffsetRef extends TimeRef {
  final AnchorRef anchor;
  final Duration offset;
  const AnchorOffsetRef(this.anchor, this.offset);
  @override
  Map<String, Object?> toJson() => {
    'type': 'anchorOffset',
    'anchor': anchor.toJson(),
    'offsetMinutes': offset.inMinutes,
  };
  @override
  bool operator ==(Object other) =>
      other is AnchorOffsetRef &&
      other.anchor == anchor &&
      other.offset == offset;
  @override
  int get hashCode => Object.hash('anchorOffset', anchor, offset);
}

enum AnytimePeriod { day, week, month }

/// "Does this have a time?" for one item.
sealed class Timing {
  const Timing();

  Map<String, Object?> toJson();

  static Timing fromJson(Map<String, Object?> j) {
    TimeRef? time(String k) =>
        j[k] == null ? null : TimeRef.fromJson((j[k] as Map).cast());
    return switch (j['type']) {
      'anytime' => AnytimeTiming(
        AnytimePeriod.values.byName(j['period'] as String),
      ),
      'fixed' => FixedTiming(
        time('at')!,
        duration: j['durationMinutes'] == null
            ? null
            : Duration(minutes: j['durationMinutes'] as int),
      ),
      'window' => WindowTiming(time('start')!, time('end')!),
      'afterEvent' => AfterEventTiming(
        AnchorRef.fromJson((j['anchor'] as Map).cast()),
        offset: Duration(minutes: j['offsetMinutes'] as int),
        deadline: time('deadline'),
      ),
      final t => throw FormatException('Unknown timing type', t),
    };
  }
}

final class AnytimeTiming extends Timing {
  final AnytimePeriod period;
  const AnytimeTiming(this.period);
  @override
  Map<String, Object?> toJson() => {'type': 'anytime', 'period': period.name};
  @override
  bool operator ==(Object other) =>
      other is AnytimeTiming && other.period == period;
  @override
  int get hashCode => Object.hash('anytime', period);
}

final class FixedTiming extends Timing {
  final TimeRef at;
  final Duration? duration;
  const FixedTiming(this.at, {this.duration});
  @override
  Map<String, Object?> toJson() => {
    'type': 'fixed',
    'at': at.toJson(),
    'durationMinutes': duration?.inMinutes,
  };
  @override
  bool operator ==(Object other) =>
      other is FixedTiming && other.at == at && other.duration == duration;
  @override
  int get hashCode => Object.hash('fixed', at, duration);
}

final class WindowTiming extends Timing {
  final TimeRef start, end;
  const WindowTiming(this.start, this.end);
  @override
  Map<String, Object?> toJson() => {
    'type': 'window',
    'start': start.toJson(),
    'end': end.toJson(),
  };
  @override
  bool operator ==(Object other) =>
      other is WindowTiming && other.start == start && other.end == end;
  @override
  int get hashCode => Object.hash('window', start, end);
}

final class AfterEventTiming extends Timing {
  final AnchorRef anchor;
  final Duration offset;
  final TimeRef? deadline;
  const AfterEventTiming(
    this.anchor, {
    this.offset = Duration.zero,
    this.deadline,
  });
  @override
  Map<String, Object?> toJson() => {
    'type': 'afterEvent',
    'anchor': anchor.toJson(),
    'offsetMinutes': offset.inMinutes,
    'deadline': deadline?.toJson(),
  };
  @override
  bool operator ==(Object other) =>
      other is AfterEventTiming &&
      other.anchor == anchor &&
      other.offset == offset &&
      other.deadline == deadline;
  @override
  int get hashCode => Object.hash('afterEvent', anchor, offset, deadline);
}
