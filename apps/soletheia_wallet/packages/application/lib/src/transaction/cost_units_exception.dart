sealed class CostUnitsException implements Exception {
  const CostUnitsException();
}

final class CostUnitsOutOfRange extends CostUnitsException {
  const CostUnitsOutOfRange(this.value);

  final BigInt value;
}
