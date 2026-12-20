import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderSubscription;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../transaction/create_idempotent_mint_view_model.dart';
import '../../transaction/instruction_mints.dart';
import '../transaction_creation/transaction_creation_view_model.dart';
import 'create_idempotent_instruction_edit_view_state.dart';

part 'create_idempotent_instruction_edit_view_model.g.dart';

@riverpod
class CreateIdempotentInstructionEditViewModel
    extends _$CreateIdempotentInstructionEditViewModel {
  ProviderSubscription<
    AsyncValue<({MintAccount mint, TokenDisplayInfo info})?>
  >?
  _mint;

  @override
  CreateIdempotentInstructionEditViewState? build(int? index) {
    final draft = ref.watch(transactionCreationViewModelProvider).value;
    if (draft == null) return null;
    CreateIdempotentInstructionDraft? original;
    if (index != null) {
      if (index < 0 || index >= draft.instructions.length) return null;
      final instruction = draft.instructions[index];
      if (instruction is! CreateIdempotentInstructionDraft) return null;
      original = instruction;
    }
    final mints = ref.listen(instructionMintsProvider(includeFrozen: true), (
      _,
      next,
    ) {
      state = state?.copyWith(mints: next.value ?? const []);
    });
    final mint = original?.mint.value.toBase58() ?? '';
    return CreateIdempotentInstructionEditViewState(
      funder: original?.funder ?? draft.feePayer,
      original: original,
      wallet: original?.wallet.toBase58() ?? '',
      mint: mint,
      mints: mints.read().value ?? const [],
      mintAccount: _watchMint(mint),
    );
  }

  AsyncValue<({MintAccount mint, TokenDisplayInfo info})?>? _watchMint(
    String input,
  ) {
    _mint?.close();
    _mint = null;
    final address = AccountAddress.tryParse(input.trim());
    if (address == null) return null;
    _mint = ref.listen(
      createIdempotentMintViewModelProvider(MintAccountAddress(address)),
      (_, next) {
        state = state?.copyWith(mintAccount: next);
      },
    );
    return _mint!.read();
  }

  void editWallet(String value) {
    state = state?.copyWith(wallet: value);
  }

  void editMint(String value) {
    state = state?.copyWith(mint: value, mintAccount: _watchMint(value));
  }

  bool save() {
    final form = state;
    if (form == null || form.checkingMint) return false;
    final wallet = form.walletAddress;
    final mint = form.validMint?.mint;
    if (wallet == null || mint == null) {
      state = form.copyWith(submitted: true);
      return false;
    }
    ref
        .read(transactionCreationViewModelProvider.notifier)
        .save(
          InstructionDraft.createIdempotent(
            funder: form.funder,
            wallet: wallet,
            mint: mint.address,
            tokenProgram: mint.program,
          ),
          index: index,
        );
    return true;
  }
}
