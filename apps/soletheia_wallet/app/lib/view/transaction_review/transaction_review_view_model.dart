import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderSubscription;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../transaction_creation/transaction_creation_view_model.dart';
import 'transaction_draft_review.dart';
import 'transaction_review_view_state.dart';

part 'transaction_review_view_model.g.dart';

@riverpod
class TransactionReviewViewModel extends _$TransactionReviewViewModel {
  @override
  AsyncValue<TransactionReviewViewState?> build() {
    ref.watch(transactionCreationViewModelProvider);
    return const AsyncData(null);
  }

  void review() {
    if (state.isLoading) return;
    state = const AsyncLoading();
    // Start a fresh simulation for each press, then keep only its final result.
    ref.invalidate(transactionDraftReviewProvider);
    late final ProviderSubscription<AsyncValue<TransactionReviewViewState?>>
    request;
    request = ref.listen(transactionDraftReviewProvider, (_, next) {
      if (next.isLoading || next.retrying) return;
      request.close();
      state = next;
    });
  }

  void reset() {
    ref.invalidateSelf();
  }
}
