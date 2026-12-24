sealed class TransactionIndexException implements Exception {
  const TransactionIndexException();
}

final class TransactionIndexOutOfRange extends TransactionIndexException {
  const TransactionIndexOutOfRange(this.value);

  final int value;
}
