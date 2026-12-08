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
  }) = _TransactionDetailViewState;

  List<TransactionInstructionItem> invocationsOf(
    TransactionInstructionItem caller,
  ) {
    final inner = instructions.where((item) {
      return item.index == caller.index && item.innerIndex != null;
    }).toList();
    // Older transactions omit stack heights. The outer group is then the
    // only reliable association, so do not infer nested callers.
    if (inner.any((item) => item.instruction.stackHeight == null)) {
      return caller.innerIndex == null ? inner : const [];
    }
    final depth = caller.instruction.stackHeight?.value ?? 1;
    return inner
        .skip((caller.innerIndex ?? -1) + 1)
        .takeWhile((item) => item.instruction.stackHeight!.value > depth)
        .where((item) => item.instruction.stackHeight!.value == depth + 1)
        .toList();
  }
}
