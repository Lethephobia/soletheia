sealed class TransferDestinationHistoryRepositoryException
    implements Exception {
  const TransferDestinationHistoryRepositoryException(this.cause);

  final Exception cause;
}

final class TransferDestinationHistoryReadFailed
    extends TransferDestinationHistoryRepositoryException {
  const TransferDestinationHistoryReadFailed(super.cause);
}

final class TransferDestinationHistoryRecordFailed
    extends TransferDestinationHistoryRepositoryException {
  const TransferDestinationHistoryRecordFailed(super.cause);
}

final class TransferDestinationHistoryRemoveFailed
    extends TransferDestinationHistoryRepositoryException {
  const TransferDestinationHistoryRemoveFailed(super.cause);
}
