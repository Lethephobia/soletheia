import '../account/account_address.dart';
import '../token/lamports.dart';
import 'instruction_index.dart';
import 'transaction_draft.dart';

abstract interface class TransactionDraftResolver {
  /// Replaces each Max with a fixed amount without changing [draft].
  ///
  /// [balances] are pre-transaction balances for all Max sources. [fee] is
  /// the total network fee including priority, charged once to the fee payer.
  /// Supply the actual funder debit in [accountCreationCosts] for each
  /// createIdempotent funded by a Max source, including zero for a no-op.
  /// Indices refer to the original instruction order.
  TransactionDraft resolve(
    TransactionDraft draft, {
    required Map<AccountAddress, Lamports> balances,
    required Lamports fee,
    Map<InstructionIndex, Lamports> accountCreationCosts = const {},
  });
}
