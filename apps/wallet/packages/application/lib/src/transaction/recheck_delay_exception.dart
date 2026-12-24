sealed class RecheckDelayException implements Exception {
  const RecheckDelayException();
}

final class InvalidRecheckDelay extends RecheckDelayException {
  const InvalidRecheckDelay(this.value);

  final Duration value;
}
