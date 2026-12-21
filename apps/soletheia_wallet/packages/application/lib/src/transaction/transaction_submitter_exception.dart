import 'transaction_reviewer_exception.dart';
import 'transaction_sender_exception.dart';
import 'transaction_signer_exception.dart';

sealed class TransactionSubmitterException implements Exception {
  const TransactionSubmitterException();
}

final class TransactionSubmitReviewFailed
    extends TransactionSubmitterException {
  const TransactionSubmitReviewFailed(this.cause);

  final TransactionReviewerException cause;
}

final class TransactionSubmitSignerMismatch
    extends TransactionSubmitterException {
  const TransactionSubmitSignerMismatch();
}

final class TransactionSubmitSigningFailed
    extends TransactionSubmitterException {
  const TransactionSubmitSigningFailed(this.cause);

  final TransactionSignerException cause;
}

final class IncompleteTransactionSignatures
    extends TransactionSubmitterException {
  const IncompleteTransactionSignatures();
}

/// A lost response can mean the transaction was already accepted. Do not
/// repeat submission with a new blockhash on an unknown outcome.
final class TransactionSubmitSendFailed extends TransactionSubmitterException {
  const TransactionSubmitSendFailed(this.cause);

  final TransactionSenderException cause;
}
