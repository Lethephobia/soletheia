import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'blockhash_expiration_reader.dart';
import 'transaction_confirmation_reader.dart';

part 'transaction_submission_tracker.g.dart';

@riverpod
TransactionSubmissionTracker transactionSubmissionTracker(Ref ref) {
  return DefaultTransactionSubmissionTracker(
    confirmationReader: ref.watch(transactionConfirmationReaderProvider),
    expirationReader: ref.watch(blockhashExpirationReaderProvider),
  );
}
