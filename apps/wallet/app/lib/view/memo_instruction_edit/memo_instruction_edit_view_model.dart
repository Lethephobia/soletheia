import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../transaction_creation/transaction_creation_view_model.dart';
import 'memo_instruction_edit_view_state.dart';

part 'memo_instruction_edit_view_model.g.dart';

@riverpod
class MemoInstructionEditViewModel extends _$MemoInstructionEditViewModel {
  @override
  MemoInstructionEditViewState? build(int? index) {
    final draft = ref.watch(transactionCreationViewModelProvider).value;
    if (draft == null) return null;
    var message = '';
    if (index != null) {
      if (index < 0 || index >= draft.instructions.length) return null;
      final instruction = draft.instructions[index];
      if (instruction is! MemoInstructionDraft) return null;
      message = instruction.memo.value;
    }
    return MemoInstructionEditViewState(original: message, message: message);
  }

  void editMessage(String message) {
    state = state?.copyWith(message: message);
  }

  bool save() {
    final form = state;
    if (form == null) return false;
    if (form.message.trim().isEmpty) {
      state = form.copyWith(submitted: true);
      return false;
    }
    ref
        .read(transactionCreationViewModelProvider.notifier)
        .save(
          InstructionDraft.memo(memo: TransactionMemo(form.message)),
          index: index,
        );
    return true;
  }
}
