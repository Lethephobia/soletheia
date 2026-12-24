sealed class AeCiphertextException implements Exception {
  const AeCiphertextException();
}

final class InvalidAeCiphertextLength extends AeCiphertextException {
  const InvalidAeCiphertextLength(this.actualBytes);

  final int actualBytes;
}
