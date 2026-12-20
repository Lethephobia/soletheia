import 'transaction_draft.dart';
import 'transaction_review.dart';

abstract interface class TransactionReviewer {
  /// Validates and simulates [draft] without signing or submitting it.
  Future<TransactionReview> review(TransactionDraft draft);
}
