import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../wallet_account.dart';
import 'draft_core_nfts_view_model.dart';
import 'draft_nfts_view_model.dart';
import 'draft_token_owners_view_model.dart';

part 'transaction_creation_view_model.g.dart';

@riverpod
class TransactionCreationViewModel extends _$TransactionCreationViewModel {
  @override
  AsyncValue<TransactionDraft?> build() {
    // Keep the avatar data alive while rows scroll offscreen or are undone.
    ref.watch(draftTokenOwnersViewModelProvider.notifier);
    ref.watch(draftNftsViewModelProvider.notifier);
    ref.watch(draftCoreNftsViewModelProvider.notifier);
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

  void save(InstructionDraft instruction, {int? index}) {
    _save([instruction], index);
  }

  void saveBurnChecked({
    required TokenAccount account,
    required TokenAmount amount,
    required TokenDecimals decimals,
    int? index,
  }) {
    ref
        .read(draftTokenOwnersViewModelProvider.notifier)
        .record(source: account);
    save(
      InstructionDraft.burnChecked(
        tokenProgram: account.program,
        account: account.address,
        mint: account.mint,
        authority: account.owner,
        amount: amount,
        decimals: decimals,
      ),
      index: index,
    );
  }

  void saveCloseAccount({
    required TokenAccount account,
    required CloseAccountInstructionDraft close,
    BurnCheckedInstructionDraft? burn,
    int? index,
  }) {
    ref
        .read(draftTokenOwnersViewModelProvider.notifier)
        .record(source: account);
    _save([?burn, close], index);
  }

  void saveTransferChecked({
    required TokenAccount source,
    required ResolvedTransferCheckedDestination destination,
    required TokenAmount amount,
    required TokenDecimals decimals,
    TokenDisplayInfo? nftInfo,
    CloseAccountInstructionDraft? close,
    int? index,
  }) {
    ref
        .read(draftTokenOwnersViewModelProvider.notifier)
        .record(
          source: source,
          destination: destination,
        );
    if (nftInfo != null) {
      ref.read(draftNftsViewModelProvider.notifier).record(source, nftInfo);
    }
    _save([
      if (destination.requiresCreation)
        InstructionDraft.createIdempotent(
          funder: state.requireValue!.feePayer,
          wallet: destination.owner,
          mint: source.mint,
          tokenProgram: source.program,
        ),
      InstructionDraft.transferChecked(
        tokenProgram: source.program,
        source: source.address,
        mint: source.mint,
        destination: destination.address,
        authority: source.owner,
        amount: amount,
        decimals: decimals,
      ),
      ?close,
    ], index);
  }

  void _save(List<InstructionDraft> replacement, int? index) {
    final draft = state.requireValue!;
    final instructions = draft.instructions.toList();
    final position = index ?? instructions.length;
    instructions.replaceRange(
      position,
      index == null ? position : position + 1,
      replacement,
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
