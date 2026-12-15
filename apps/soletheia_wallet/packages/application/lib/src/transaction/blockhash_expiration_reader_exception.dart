sealed class BlockhashExpirationReaderException implements Exception {
  const BlockhashExpirationReaderException();
}

final class BlockhashExpirationReadFailed
    extends BlockhashExpirationReaderException {
  const BlockhashExpirationReadFailed(this.cause);

  final Exception cause;
}
