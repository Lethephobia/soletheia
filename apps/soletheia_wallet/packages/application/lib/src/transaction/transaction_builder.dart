import 'blockhash.dart';
import 'signable_transaction.dart';
import 'transaction_config.dart';
import 'transaction_draft.dart';

abstract interface class TransactionBuilder {
  /// Builds a v1 transaction with explicit compute and account data limits.
  Future<SignableTransaction> build({
    required TransactionDraft draft,
    required Blockhash recentBlockhash,
    required TransactionConfig config,
  });
}
