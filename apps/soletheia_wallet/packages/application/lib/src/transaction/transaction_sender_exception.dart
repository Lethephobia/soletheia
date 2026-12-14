import 'transaction_execution_error.dart';

sealed class TransactionSenderException implements Exception {
  const TransactionSenderException(this.cause);

  final Exception cause;
}

/// The node's preflight checks failed before forwarding the transaction.
final class TransactionPreflightFailed extends TransactionSenderException {
  const TransactionPreflightFailed(super.cause, {this.err});

  final TransactionExecutionError? err;
}

/// The node explicitly rejected the submission.
final class TransactionSendRejected extends TransactionSenderException {
  const TransactionSendRejected(super.cause);
}

/// The node may have accepted the transaction before the response was lost.
final class TransactionSendOutcomeUnknown extends TransactionSenderException {
  const TransactionSendOutcomeUnknown(super.cause);
}
