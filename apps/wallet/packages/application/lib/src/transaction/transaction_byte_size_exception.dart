sealed class TransactionByteSizeException implements Exception {
  const TransactionByteSizeException();
}

final class TransactionByteSizeOutOfRange extends TransactionByteSizeException {
  const TransactionByteSizeOutOfRange(this.value);

  final int value;
}
