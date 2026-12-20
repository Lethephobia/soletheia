import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../network/current_cluster.dart';
import '../../network/current_rpc_endpoint.dart';
import '../../retry/retry_transaction_review.dart';
import '../../transaction/transaction_reviewer.dart';
import '../transaction_creation/draft_token_owners_view_model.dart';
import '../transaction_creation/transaction_creation_view_model.dart';
import 'transaction_review_view_state.dart';

part 'transaction_draft_review.g.dart';

@Riverpod(retry: retryTransactionReview)
Future<TransactionReviewViewState?> transactionDraftReview(Ref ref) async {
  final draft = ref.watch(transactionCreationViewModelProvider).requireValue;
  if (draft == null || draft.instructions.isEmpty) return null;
  final cluster = ref.watch(currentClusterProvider).requireValue;
  ref.watch(currentRpcEndpointProvider).requireValue;
  final reviewer = ref.watch(transactionReviewerProvider);
  return TransactionReviewViewState(
    cluster: cluster,
    draftTokenOwners: ref.read(draftTokenOwnersViewModelProvider),
    review: await reviewer.review(draft),
  );
}
