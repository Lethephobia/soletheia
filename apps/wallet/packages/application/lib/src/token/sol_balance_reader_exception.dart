sealed class SolBalanceReaderException implements Exception {
  const SolBalanceReaderException();
}

final class SolBalanceReadFailed extends SolBalanceReaderException {
  const SolBalanceReadFailed();
}
