sealed class TransactionAccountIndexException implements Exception {
  const TransactionAccountIndexException();
}

final class TransactionAccountIndexOutOfRange
    extends TransactionAccountIndexException {
  const TransactionAccountIndexOutOfRange(this.value);

  final int value;
}
