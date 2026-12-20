import 'package:freezed_annotation/freezed_annotation.dart';

import '../network/slot.dart';
import '../token/lamports.dart';
import 'compute_units.dart';
import 'transaction_byte_size.dart';
import 'transaction_balances.dart';
import 'transaction_execution_error.dart';
import 'transaction_return_data.dart';
import 'transaction_token_balance.dart';

part 'transaction_simulation.freezed.dart';

/// A simulation at [contextSlot]. Unreported measurements remain null.
@Freezed(copyWith: false)
sealed class TransactionSimulation
    with _$TransactionSimulation, TransactionBalances {
  const TransactionSimulation._();

  const factory TransactionSimulation({
    required Slot contextSlot,
    required TransactionExecutionError? err,
    List<String>? logs,
    ComputeUnits? unitsConsumed,
    TransactionByteSize? loadedAccountsDataSize,
    Lamports? fee,
    TransactionReturnData? returnData,
    List<Lamports>? preBalances,
    List<Lamports>? postBalances,
    List<TransactionTokenBalance>? preTokenBalances,
    List<TransactionTokenBalance>? postTokenBalances,
  }) = _TransactionSimulation;
}
