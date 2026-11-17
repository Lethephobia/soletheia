sealed class TokenMetadataReaderException implements Exception {
  const TokenMetadataReaderException();
}

final class TokenMetadataReadFailed extends TokenMetadataReaderException {
  const TokenMetadataReadFailed(this.cause);

  final Exception cause;
}
