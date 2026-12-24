import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../retry/retry_transaction_review.dart';
import '../../transaction/transaction_reviewer.dart';
import '../../wallet_account/current_wallet_account_network_query.dart';
import '../transaction_creation/draft_token_owners_view_model.dart';
import '../transaction_creation/transaction_creation_view_model.dart';
import 'transaction_review_view_state.dart';

part 'transaction_draft_review.g.dart';

@Riverpod(retry: retryTransactionReview)
Future<TransactionReviewViewState?> transactionDraftReview(Ref ref) async {
  final draft = ref.watch(transactionCreationViewModelProvider).requireValue;
  if (draft == null || draft.instructions.isEmpty) return null;
  final query = ref
      .watch(currentWalletAccountNetworkQueryProvider)
      .requireValue;
  if (query == null) return null;
  final reviewer = ref.watch(transactionReviewerProvider);
  return TransactionReviewViewState(
    query: query,
    draft: draft,
    draftTokenOwners: ref.read(draftTokenOwnersViewModelProvider),
    review: await reviewer.review(draft),
  );
}
