import 'package:timezone/timezone.dart' as tz;

/// Half-open interval [start, end).
final class TimeWindow {
  final tz.TZDateTime start, end;
  TimeWindow(this.start, this.end) : assert(!end.isBefore(start));

  bool contains(tz.TZDateTime t) => !t.isBefore(start) && t.isBefore(end);
  Duration get length => end.difference(start);

  @override
  bool operator ==(Object other) =>
      other is TimeWindow && other.start == start && other.end == end;
  @override
  int get hashCode => Object.hash(start, end);
  @override
  String toString() => '[$start, $end)';
}
