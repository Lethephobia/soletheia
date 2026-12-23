import 'package:application/account.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../transaction_detail/transaction_detail_view_model.dart';
import 'transaction_instruction_detail_view_state.dart';

part 'transaction_instruction_detail_view_model.g.dart';

@riverpod
AsyncValue<TransactionInstructionDetailViewState?>
transactionInstructionDetailViewModel(
  Ref ref,
  String signature,
  String position, {
  AccountAddress? historyAddress,
}) {
  final detail = ref.watch(
    transactionDetailViewModelProvider(
      signature,
      historyAddress: historyAddress,
    ),
  );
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
      transaction: transaction,
      invocations: state.invocationsOf(item),
      decoded: idl == null ? null : instruction.decode(idl),
    );
  });
}
