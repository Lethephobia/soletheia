sealed class MintAccountReaderException implements Exception {
  const MintAccountReaderException();
}

final class MintAccountReadFailed extends MintAccountReaderException {
  const MintAccountReadFailed(this.cause);

  final Exception cause;
}
