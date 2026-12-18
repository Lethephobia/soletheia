sealed class TransactionBuilderException implements Exception {
  const TransactionBuilderException();
}

final class NoTransactionInstructions extends TransactionBuilderException {
  const NoTransactionInstructions();
}

final class InvalidComputeUnitLimit extends TransactionBuilderException {
  const InvalidComputeUnitLimit();
}

final class InvalidLoadedAccountsDataSizeLimit
    extends TransactionBuilderException {
  const InvalidLoadedAccountsDataSizeLimit();
}

final class TransactionLamportsOutOfRange extends TransactionBuilderException {
  const TransactionLamportsOutOfRange();
}

final class TransactionTokenAmountOutOfRange
    extends TransactionBuilderException {
  const TransactionTokenAmountOutOfRange();
}

final class TransactionTooLarge extends TransactionBuilderException {
  const TransactionTooLarge({required this.size, required this.maximum});

  final int size;
  final int maximum;
}

final class TransactionBuildFailed extends TransactionBuilderException {
  const TransactionBuildFailed(this.cause);

  final Exception cause;
}

final class UnresolvedTransferSolAmount extends TransactionBuilderException {
  const UnresolvedTransferSolAmount();
}
