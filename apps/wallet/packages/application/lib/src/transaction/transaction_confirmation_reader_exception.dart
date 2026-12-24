sealed class TransactionConfirmationReaderException implements Exception {
  const TransactionConfirmationReaderException();
}

final class TransactionConfirmationReadFailed
    extends TransactionConfirmationReaderException {
  const TransactionConfirmationReadFailed(this.cause);

  final Exception cause;
}
