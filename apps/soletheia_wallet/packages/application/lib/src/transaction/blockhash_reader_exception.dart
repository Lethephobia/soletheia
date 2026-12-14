sealed class BlockhashReaderException implements Exception {
  const BlockhashReaderException();
}

final class BlockhashReadFailed extends BlockhashReaderException {
  const BlockhashReadFailed(this.cause);

  final Exception cause;
}
