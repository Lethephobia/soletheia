import 'package:freezed_annotation/freezed_annotation.dart';

import '../token/lamports.dart';
import '../token/token_amount.dart';
import 'compute_units.dart';
import 'cost_units.dart';
import 'instruction_log_range.dart';
import 'transaction_account_index.dart';
import 'transaction_execution_error.dart';
import 'transaction_inner_instructions.dart';
import 'transaction_token_balance.dart';
import 'transaction_token_balance_change.dart';

part 'transaction_meta.freezed.dart';

@Freezed(copyWith: false)
sealed class TransactionMeta with _$TransactionMeta {
  const TransactionMeta._();

  const factory TransactionMeta({
    required Lamports fee,
    List<Lamports>? preBalances,
    List<Lamports>? postBalances,
    List<TransactionTokenBalance>? preTokenBalances,
    List<TransactionTokenBalance>? postTokenBalances,
    ComputeUnits? computeUnitsConsumed,
    CostUnits? costUnits,
    List<String>? logMessages,
    @Default({}) Map<(int, int?), InstructionLogRange> instructionLogRanges,

    /// Reported runtime usage by (top-level instruction index, CPI index).
    /// A parent invocation includes the compute used by its child invocations.
    @Default({}) Map<(int, int?), ComputeUnits> instructionComputeUnits,
    required TransactionExecutionError? err,

    /// Null when CPI recording was unavailable, empty when no CPI occurred.
    required List<TransactionInnerInstructions>? innerInstructions,
  }) = _TransactionMeta;

  /// Recorded SOL balance change, including fees charged on failed transactions.
  ({Lamports before, Lamports after})? solBalanceChangeAt(
    TransactionAccountIndex index,
  ) {
    final before = preBalances?.elementAtOrNull(index.value);
    final after = postBalances?.elementAtOrNull(index.value);
    if (before == null || after == null || before == after) return null;
    return (before: before, after: after);
  }

  /// Whether the account went from funded to empty in this transaction.
  bool isAccountClosedAt(TransactionAccountIndex index) {
    final change = solBalanceChangeAt(index);
    return change != null &&
        change.before.value > BigInt.zero &&
        change.after.value == BigInt.zero;
  }

  /// Changes keyed by the account index in the transaction message.
  Map<TransactionAccountIndex, List<TransactionTokenBalanceChange>>
  get tokenBalanceChanges {
    final before = preTokenBalances;
    final after = postTokenBalances;
    if (err != null || before == null || after == null) return const {};

    // A closed account can be reinitialized with a different mint in the same transaction.
    final pre = {
      for (final balance in before)
        (balance.accountIndex, balance.mint): balance,
    };
    final post = {
      for (final balance in after)
        (balance.accountIndex, balance.mint): balance,
    };
    final changes =
        <TransactionAccountIndex, List<TransactionTokenBalanceChange>>{};
    final zero = TokenAmount(BigInt.zero);
    for (final key in {...pre.keys, ...post.keys}) {
      final previous = pre[key];
      final next = post[key];
      if (previous != null &&
          next != null &&
          previous.decimals != next.decimals) {
        continue;
      }
      final start = previous?.amount ?? zero;
      final end = next?.amount ?? zero;
      if (start == end) continue;
      (changes[key.$1] ??= []).add(
        TransactionTokenBalanceChange(
          mint: key.$2,
          before: start,
          after: end,
          decimals: (previous ?? next!).decimals,
        ),
      );
    }
    return changes;
  }
}
