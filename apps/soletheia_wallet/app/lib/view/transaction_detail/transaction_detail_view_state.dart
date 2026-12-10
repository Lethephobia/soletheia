import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../transaction/transaction_instruction_item.dart';

part 'transaction_detail_view_state.freezed.dart';

@freezed
abstract class TransactionDetailViewState with _$TransactionDetailViewState {
  const TransactionDetailViewState._();

  const factory TransactionDetailViewState({
    required TransactionHistoryEntry entry,
    required AsyncValue<Transaction?> transaction,
    required List<TransactionInstructionItem> instructions,
    required Map<TransactionAccountIndex, List<TransactionTokenBalanceChange>>
    tokenBalanceChanges,
    required Map<MintAccountAddress, TokenSymbol> tokenSymbols,
  }) = _TransactionDetailViewState;

  List<TransactionInstructionItem> invocationsOf(
    TransactionInstructionItem caller,
  ) {
    final parent = caller.callPath;
    return instructions.where((item) {
      return item.callPath.length == parent.length + 1 &&
          parent.indexed.every((part) => item.callPath[part.$1] == part.$2);
    }).toList();
  }
}
