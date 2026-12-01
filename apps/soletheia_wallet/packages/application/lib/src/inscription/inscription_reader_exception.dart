sealed class InscriptionReaderException implements Exception {
  const InscriptionReaderException();
}

final class InscriptionAccountUnavailable extends InscriptionReaderException {
  const InscriptionAccountUnavailable();
}

final class InscriptionReadFailed extends InscriptionReaderException {
  const InscriptionReadFailed(this.cause);

  final Exception cause;
}
