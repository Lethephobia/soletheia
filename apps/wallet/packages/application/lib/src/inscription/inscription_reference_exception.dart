sealed class InscriptionReferenceException implements Exception {
  const InscriptionReferenceException();
}

final class InvalidInscriptionUri extends InscriptionReferenceException {
  const InvalidInscriptionUri();
}

final class InscriptionClusterMismatch extends InscriptionReferenceException {
  const InscriptionClusterMismatch();
}
