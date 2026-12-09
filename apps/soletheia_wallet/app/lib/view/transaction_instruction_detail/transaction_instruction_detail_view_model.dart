import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../transaction_detail/transaction_detail_view_model.dart';
import 'transaction_instruction_detail_view_state.dart';

part 'transaction_instruction_detail_view_model.g.dart';

@riverpod
AsyncValue<TransactionInstructionDetailViewState?>
transactionInstructionDetailViewModel(
  Ref ref,
  String signature,
  String position,
) {
  final detail = ref.watch(transactionDetailViewModelProvider(signature));
  final state = detail.asData?.value;
  if (state == null) return detail.whenData((_) => null);
  return state.transaction.whenData((transaction) {
    final item = state.instructions.where((item) {
      return item.position == position;
    }).firstOrNull;
    if (item == null || transaction == null) return null;
    final instruction = item.instruction;
    final idl = item.idl;
    return TransactionInstructionDetailViewState(
      item: item,
      accounts: [
        for (final index in instruction.accounts)
          (index: index, account: transaction.accountAt(index)),
      ],
      invocations: state.invocationsOf(item),
      decoded: idl == null ? null : instruction.decode(idl),
    );
  });
}
