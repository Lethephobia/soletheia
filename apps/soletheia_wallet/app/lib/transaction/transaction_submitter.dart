import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'transaction_reviewer.dart';
import 'transaction_sender.dart';
import 'transaction_signer.dart';

part 'transaction_submitter.g.dart';

@riverpod
TransactionSubmitter transactionSubmitter(Ref ref) {
  return DefaultTransactionSubmitter(
    reviewer: ref.watch(transactionReviewerProvider),
    signer: ref.watch(transactionSignerProvider),
    sender: ref.watch(transactionSenderProvider),
  );
}
