sealed class ElGamalCiphertextException implements Exception {
  const ElGamalCiphertextException();
}

final class InvalidElGamalCiphertextLength extends ElGamalCiphertextException {
  const InvalidElGamalCiphertextLength(this.actualBytes);

  final int actualBytes;
}
