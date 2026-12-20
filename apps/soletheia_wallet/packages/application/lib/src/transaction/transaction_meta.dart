import 'package:freezed_annotation/freezed_annotation.dart';

import '../token/lamports.dart';
import 'compute_units.dart';
import 'cost_units.dart';
import 'instruction_log_range.dart';
import 'transaction_balances.dart';
import 'transaction_execution_error.dart';
import 'transaction_inner_instructions.dart';
import 'transaction_token_balance.dart';

part 'transaction_meta.freezed.dart';

@Freezed(copyWith: false)
sealed class TransactionMeta with _$TransactionMeta, TransactionBalances {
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
}
