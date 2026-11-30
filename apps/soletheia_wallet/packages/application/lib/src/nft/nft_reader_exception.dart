sealed class NftReaderException implements Exception {
  const NftReaderException();
}

final class NftReaderUnsupported extends NftReaderException {
  const NftReaderUnsupported();
}

final class NftReadFailed extends NftReaderException {
  const NftReadFailed(this.cause);

  final Exception cause;
}

final class InvalidNftReaderResponse extends NftReaderException {
  const InvalidNftReaderResponse();
}
