import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderSubscription;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../transaction/transaction_submitter.dart';
import '../../wallet_account/current_wallet_account_network_query.dart';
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

  Future<void> submit({
    Future<bool> Function(List<BurnCheckedInstructionDraft>)? confirmBurn,
  }) async {
    final current = state.asData?.value;
    if (current == null || current.submissionLocked) return;
    final burns = current.review.draft.instructions
        .whereType<BurnCheckedInstructionDraft>()
        .toList(growable: false);
    if (burns.isNotEmpty) {
      if (confirmBurn == null || !await confirmBurn(burns)) return;
      // Approval only covers the review that was visible when the dialog opened.
      if (!ref.mounted || !identical(state.asData?.value, current)) return;
    }
    state = AsyncData(current.copyWith(submission: const AsyncLoading()));
    final request = ref;
    try {
      final query = ref
          .read(currentWalletAccountNetworkQueryProvider)
          .asData
          ?.value;
      if (query != current.query || query?.address != current.draft.feePayer) {
        throw const TransactionSubmitSignerMismatch();
      }

      // Keep the RPC client alive through signing without repeating the write
      // when a provider refreshes.
      final service = ref.listen(transactionSubmitterProvider, (_, _) {});
      final TransactionSubmissionResult result;
      try {
        result = await service.read().submit(
          draft: current.draft,
          review: current.review,
          signers: [current.query.address],
        );
      } finally {
        service.close();
      }
      if (!request.mounted) return;
      state = AsyncData(
        current.copyWith(
          review: switch (result) {
            TransactionReviewRequired(:final review) => review,
            SubmittedTransaction() => current.review,
          },
          submission: AsyncData(result),
        ),
      );
    } on Exception catch (error, stack) {
      if (!request.mounted) return;
      state = AsyncData(
        current.copyWith(
          submission: switch (error) {
            TransactionSubmitSigningFailed(
              cause: TransactionSigningCanceled(),
            ) =>
              const AsyncData(null),
            _ => AsyncError(error, stack),
          },
        ),
      );
    }
  }

  void reset() {
    ref.invalidateSelf();
  }
}
