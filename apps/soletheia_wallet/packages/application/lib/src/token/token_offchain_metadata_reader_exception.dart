sealed class TokenOffchainMetadataReaderException implements Exception {
  const TokenOffchainMetadataReaderException();
}

final class TokenOffchainMetadataReadFailed
    extends TokenOffchainMetadataReaderException {
  const TokenOffchainMetadataReadFailed();
}

final class InvalidTokenOffchainMetadata
    extends TokenOffchainMetadataReaderException {
  const InvalidTokenOffchainMetadata();
}
