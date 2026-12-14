sealed class TransactionSimulatorException implements Exception {
  const TransactionSimulatorException();
}

final class TransactionSimulationFailed extends TransactionSimulatorException {
  const TransactionSimulationFailed(this.cause);

  final Exception cause;
}
