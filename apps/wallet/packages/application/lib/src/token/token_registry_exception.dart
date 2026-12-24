sealed class TokenRegistryException implements Exception {
  const TokenRegistryException();
}

final class TokenRegistryLookupFailed extends TokenRegistryException {
  const TokenRegistryLookupFailed(this.cause);

  final Exception cause;
}

final class InvalidTokenRegistryResponse extends TokenRegistryException {
  const InvalidTokenRegistryResponse();
}
