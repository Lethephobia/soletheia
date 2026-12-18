sealed class TransactionLimitMarginException implements Exception {
  const TransactionLimitMarginException();
}

final class NegativeTransactionLimitMargin
    extends TransactionLimitMarginException {
  const NegativeTransactionLimitMargin(this.percent);

  final int percent;
}
