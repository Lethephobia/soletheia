sealed class TransactionHistoryWindowLimitException implements Exception {
  const TransactionHistoryWindowLimitException();
}

final class InvalidTransactionHistoryWindowLimit
    extends TransactionHistoryWindowLimitException {
  const InvalidTransactionHistoryWindowLimit(this.limit);

  final int limit;
}
