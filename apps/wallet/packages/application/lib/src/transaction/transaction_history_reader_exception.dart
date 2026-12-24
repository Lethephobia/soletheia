import 'transaction_signature.dart';

sealed class TransactionHistoryReaderException implements Exception {
  const TransactionHistoryReaderException();
}

final class TransactionHistoryReadFailed
    extends TransactionHistoryReaderException {
  const TransactionHistoryReadFailed(this.cause);

  final Exception cause;
}

final class TransactionHistoryCursorUnavailable
    extends TransactionHistoryReaderException {
  const TransactionHistoryCursorUnavailable(this.cursor);

  final TransactionSignature cursor;
}
