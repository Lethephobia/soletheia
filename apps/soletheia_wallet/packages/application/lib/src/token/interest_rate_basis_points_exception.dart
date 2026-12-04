sealed class InterestRateBasisPointsException implements Exception {
  const InterestRateBasisPointsException();
}

final class InterestRateBasisPointsOutOfRange
    extends InterestRateBasisPointsException {
  const InterestRateBasisPointsOutOfRange(this.value);

  final int value;
}
