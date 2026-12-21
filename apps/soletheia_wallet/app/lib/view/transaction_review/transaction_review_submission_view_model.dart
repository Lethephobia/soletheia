import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../retry/no_retry.dart';
import '../../retry/watch_with_retry.dart';
import '../../transaction/transaction_submission_tracker.dart';
import '../../wallet_account/current_wallet_account_network_query.dart';
import '../../wallet_account/wallet_account_network_query.dart';

part 'transaction_review_submission_view_model.g.dart';

@Riverpod(retry: noRetry)
Stream<TransactionSubmissionStatus> transactionReviewSubmissionViewModel(
  Ref ref,
  WalletAccountNetworkQuery query,
  SubmittedTransaction transaction,
) {
  final current = ref
      .watch(currentWalletAccountNetworkQueryProvider)
      .requireValue;
  if (current != query) return const Stream.empty();
  final tracker = ref.watch(transactionSubmissionTrackerProvider);
  return watchWithRetry(
    () => tracker.watch(
      transaction.signature,
      lastValidBlockHeight: transaction.lastValidBlockHeight,
    ),
  );
}
