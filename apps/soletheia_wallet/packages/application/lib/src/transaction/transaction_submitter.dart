import '../account/account_address.dart';
import 'transaction_draft.dart';
import 'transaction_review.dart';
import 'transaction_submission_result.dart';

abstract interface class TransactionSubmitter {
  /// Re-simulates the original [draft], including Max and automatic limits.
  /// Signs only if the refreshed effects match the approved [review] and
  /// [signers] contains exactly the required wallet addresses.
  ///
  /// A changed review requires a new user decision. An accepted submission
  /// must be tracked separately until confirmation or expiration.
  Future<TransactionSubmissionResult> submit({
    required TransactionDraft draft,
    required TransactionReview review,
    required List<AccountAddress> signers,
  });
}
