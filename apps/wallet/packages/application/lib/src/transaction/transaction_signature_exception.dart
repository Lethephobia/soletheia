sealed class TransactionSignatureException implements Exception {
  const TransactionSignatureException();
}

final class InvalidTransactionSignatureLength
    extends TransactionSignatureException {
  const InvalidTransactionSignatureLength(this.actualBytes);

  final int actualBytes;
}

final class InvalidTransactionSignatureEncoding
    extends TransactionSignatureException {
  const InvalidTransactionSignatureEncoding();
}
