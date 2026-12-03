sealed class TransferFeeBasisPointsException implements Exception {
  const TransferFeeBasisPointsException();
}

final class TransferFeeBasisPointsOutOfRange
    extends TransferFeeBasisPointsException {
  const TransferFeeBasisPointsOutOfRange(this.value);

  final int value;
}
