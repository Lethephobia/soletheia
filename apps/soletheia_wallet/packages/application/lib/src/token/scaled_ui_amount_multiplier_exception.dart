sealed class ScaledUiAmountMultiplierException implements Exception {
  const ScaledUiAmountMultiplierException();
}

final class ScaledUiAmountMultiplierOutOfRange
    extends ScaledUiAmountMultiplierException {
  const ScaledUiAmountMultiplierOutOfRange(this.value);

  final double value;
}
