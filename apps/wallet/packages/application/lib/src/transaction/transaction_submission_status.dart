import 'package:freezed_annotation/freezed_annotation.dart';

import 'transaction_confirmation.dart';

part 'transaction_submission_status.freezed.dart';

/// The progress of a submitted transaction, independent of execution success.
@Freezed(copyWith: false)
sealed class TransactionSubmissionStatus with _$TransactionSubmissionStatus {
  const factory TransactionSubmissionStatus.pending() =
      PendingTransactionSubmission;

  const factory TransactionSubmissionStatus.confirmed(
    TransactionConfirmation confirmation,
  ) = ConfirmedTransactionSubmission;

  const factory TransactionSubmissionStatus.finalized(
    TransactionConfirmation confirmation,
  ) = FinalizedTransactionSubmission;

  const factory TransactionSubmissionStatus.expired() =
      ExpiredTransactionSubmission;
}
