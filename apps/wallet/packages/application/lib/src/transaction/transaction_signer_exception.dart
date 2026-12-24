sealed class TransactionSignerException implements Exception {
  const TransactionSignerException();
}

final class InvalidSignableTransaction extends TransactionSignerException {
  const InvalidSignableTransaction();
}

final class InvalidTransactionSignature extends TransactionSignerException {
  const InvalidTransactionSignature();
}

final class TransactionSignatureAlreadyPresent
    extends TransactionSignerException {
  const TransactionSignatureAlreadyPresent();
}

final class TransactionSignerMismatch extends TransactionSignerException {
  const TransactionSignerMismatch();
}

final class TransactionSigningCanceled extends TransactionSignerException {
  const TransactionSigningCanceled();
}

final class TransactionSigningKeyNotFound extends TransactionSignerException {
  const TransactionSigningKeyNotFound();
}

final class InvalidTransactionSigningKey extends TransactionSignerException {
  const InvalidTransactionSigningKey();
}

final class TransactionSigningKeyStorageFailure
    extends TransactionSignerException {
  const TransactionSigningKeyStorageFailure(this.status);

  final int status;
}

final class TransactionSigningKeyMismatch extends TransactionSignerException {
  const TransactionSigningKeyMismatch();
}

final class TransactionSigningFailed extends TransactionSignerException {
  const TransactionSigningFailed(this.cause);

  final Exception cause;
}

final class TransactionSigningUnsupported extends TransactionSignerException {
  const TransactionSigningUnsupported();
}
