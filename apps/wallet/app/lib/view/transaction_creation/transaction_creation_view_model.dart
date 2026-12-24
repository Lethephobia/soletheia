import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../wallet_account.dart';
import 'draft_token_owners_view_model.dart';

part 'transaction_creation_view_model.g.dart';

@riverpod
class TransactionCreationViewModel extends _$TransactionCreationViewModel {
  @override
  AsyncValue<TransactionDraft?> build() {
    // Keep the avatar data alive while rows scroll offscreen or are undone.
    ref.watch(draftTokenOwnersViewModelProvider.notifier);
    return ref.watch(currentWalletAccountAddressProvider).whenData((address) {
      if (address == null) return null;
      return TransactionDraft(feePayer: address);
    });
  }

  void updateConfig(
    TransactionConfigDraft Function(TransactionConfigDraft) update,
  ) {
    final draft = state.requireValue!;
    state = AsyncData(draft.copyWith(config: update(draft.config)));
  }

  void save(
    InstructionDraft instruction, {
    int? index,
    CreateIdempotentInstructionDraft? creation,
  }) {
    final draft = state.requireValue!;
    final instructions = draft.instructions.toList();
    final position = index ?? instructions.length;
    instructions.replaceRange(
      position,
      index == null ? position : position + 1,
      [
        ?creation,
        instruction,
      ],
    );
    state = AsyncData(draft.copyWith(instructions: instructions));
  }

  void Function() remove(int index) {
    final draft = state.requireValue!;
    final instructions = draft.instructions.toList()..removeAt(index);
    final updated = draft.copyWith(instructions: instructions);
    state = AsyncData(updated);

    return () {
      if (ref.mounted && identical(state.value, updated)) {
        state = AsyncData(draft);
      }
    };
  }

  void reorder(int from, int to) {
    final draft = state.requireValue!;
    final instructions = draft.instructions.toList();
    instructions.insert(to, instructions.removeAt(from));
    state = AsyncData(draft.copyWith(instructions: instructions));
  }
}
