import 'blockhash.dart';
import 'built_transaction.dart';
import 'transaction_config.dart';
import 'transaction_draft.dart';

abstract interface class TransactionBuilder {
  /// Builds a v1 transaction with explicit compute and account data limits.
  /// All SOL transfer amounts must be fixed before building.
  Future<BuiltTransaction> build({
    required TransactionDraft draft,
    required Blockhash recentBlockhash,
    required TransactionConfig config,
  });
}
