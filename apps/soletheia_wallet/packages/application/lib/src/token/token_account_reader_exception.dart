sealed class TokenAccountReaderException implements Exception {
  const TokenAccountReaderException();
}

final class TokenAccountReadFailed extends TokenAccountReaderException {
  const TokenAccountReadFailed();
}
