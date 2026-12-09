sealed class ComputeUnitsException implements Exception {
  const ComputeUnitsException();
}

final class ComputeUnitsOutOfRange extends ComputeUnitsException {
  const ComputeUnitsOutOfRange(this.value);

  final BigInt value;
}
