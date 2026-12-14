/// A stored row that cannot be decoded. Never skipped: dropping an `undo`
/// would resurrect an undone event.
class CorruptDataException implements Exception {
  final String table;
  final String rowId;
  final Object cause;
  CorruptDataException(this.table, this.rowId, this.cause);

  @override
  String toString() => 'CorruptDataException($table/$rowId): $cause';
}

/// Runs [decode], rethrowing any failure as [CorruptDataException].
T decodeRow<T>(String table, String rowId, T Function() decode) {
  try {
    return decode();
  } catch (e) {
    throw CorruptDataException(table, rowId, e);
  }
}
