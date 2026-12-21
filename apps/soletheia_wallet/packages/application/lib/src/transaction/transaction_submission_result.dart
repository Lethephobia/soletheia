import 'package:freezed_annotation/freezed_annotation.dart';

import '../network/block_height.dart';
import 'transaction_review.dart';
import 'transaction_signature.dart';

part 'transaction_submission_result.freezed.dart';

@Freezed(copyWith: false)
sealed class TransactionSubmissionResult with _$TransactionSubmissionResult {
  const factory TransactionSubmissionResult.reviewRequired(
    TransactionReview review,
  ) = TransactionReviewRequired;

  /// RPC acceptance and the expiry height of the message actually signed.
  const factory TransactionSubmissionResult.submitted({
    required TransactionSignature signature,
    required BlockHeight lastValidBlockHeight,
  }) = SubmittedTransaction;
}
