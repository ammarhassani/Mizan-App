import 'dart:math';

final _rng = Random.secure();

/// 128-bit random id, 32 lowercase hex chars.
String newEventId() => List.generate(
  4,
  (_) => _rng.nextInt(1 << 32).toRadixString(16).padLeft(8, '0'),
).join();
