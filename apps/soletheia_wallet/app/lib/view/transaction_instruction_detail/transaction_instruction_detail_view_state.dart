import 'package:application/transaction.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../transaction/transaction_instruction_item.dart';

part 'transaction_instruction_detail_view_state.freezed.dart';

@freezed
abstract class TransactionInstructionDetailViewState
    with _$TransactionInstructionDetailViewState {
  const factory TransactionInstructionDetailViewState({
    required TransactionInstructionItem item,
    required List<({TransactionAccountIndex index, TransactionAccount account})>
    accounts,
    required List<TransactionInstructionItem> invocations,
    required DecodedInstruction? decoded,
  }) = _TransactionInstructionDetailViewState;
}
