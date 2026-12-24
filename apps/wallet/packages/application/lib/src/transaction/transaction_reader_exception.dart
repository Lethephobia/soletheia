sealed class TransactionReaderException implements Exception {
  const TransactionReaderException();
}

final class TransactionReadFailed extends TransactionReaderException {
  const TransactionReadFailed(this.cause);

  final Exception cause;
}

final class UnsupportedTransactionVersion extends TransactionReaderException {
  const UnsupportedTransactionVersion();
}
