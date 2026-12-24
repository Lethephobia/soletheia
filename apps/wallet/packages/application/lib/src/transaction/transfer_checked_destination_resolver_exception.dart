sealed class TransferCheckedDestinationResolverException implements Exception {
  const TransferCheckedDestinationResolverException(this.cause);

  final Exception cause;
}

final class TransferCheckedDestinationReadFailed
    extends TransferCheckedDestinationResolverException {
  const TransferCheckedDestinationReadFailed(super.cause);
}

final class TransferCheckedDestinationDerivationFailed
    extends TransferCheckedDestinationResolverException {
  const TransferCheckedDestinationDerivationFailed(super.cause);
}
