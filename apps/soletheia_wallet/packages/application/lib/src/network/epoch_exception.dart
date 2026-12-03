sealed class EpochException implements Exception {
  const EpochException();
}

final class EpochOutOfRange extends EpochException {
  const EpochOutOfRange(this.value);

  final BigInt value;
}
