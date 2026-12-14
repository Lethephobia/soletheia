import 'blockhash.dart';
import 'transaction_config.dart';
import 'transaction_draft.dart';
import 'unsigned_transaction.dart';

abstract interface class TransactionBuilder {
  /// Builds a v1 transaction with explicit compute and account data limits.
  Future<UnsignedTransaction> build({
    required TransactionDraft draft,
    required Blockhash recentBlockhash,
    required TransactionConfig config,
  });
}
