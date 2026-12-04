sealed class ElGamalPubkeyException implements Exception {
  const ElGamalPubkeyException();
}

final class InvalidElGamalPubkeyLength extends ElGamalPubkeyException {
  const InvalidElGamalPubkeyLength(this.actualBytes);

  final int actualBytes;
}
