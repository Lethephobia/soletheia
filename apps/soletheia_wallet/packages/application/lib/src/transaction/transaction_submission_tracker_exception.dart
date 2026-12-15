import 'blockhash_expiration_reader_exception.dart';
import 'transaction_confirmation_reader_exception.dart';

sealed class TransactionSubmissionTrackerException implements Exception {
  const TransactionSubmissionTrackerException();
}

final class TransactionSubmissionConfirmationFailed
    extends TransactionSubmissionTrackerException {
  const TransactionSubmissionConfirmationFailed(this.cause);

  final TransactionConfirmationReaderException cause;
}

final class TransactionSubmissionExpirationFailed
    extends TransactionSubmissionTrackerException {
  const TransactionSubmissionExpirationFailed(this.cause);

  final BlockhashExpirationReaderException cause;
}
