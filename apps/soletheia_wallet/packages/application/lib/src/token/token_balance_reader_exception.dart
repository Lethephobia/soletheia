sealed class TokenBalanceReaderException implements Exception {
  const TokenBalanceReaderException();
}

final class TokenBalanceReadFailed extends TokenBalanceReaderException {
  const TokenBalanceReadFailed();
}
