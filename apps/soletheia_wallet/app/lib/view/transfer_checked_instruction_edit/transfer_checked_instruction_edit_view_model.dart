import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderSubscription;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account/account.dart';
import '../../transaction/instruction_mints.dart';
import '../transaction_creation/transaction_creation_view_model.dart';
import 'transfer_checked_instruction_edit_view_state.dart';

part 'transfer_checked_instruction_edit_view_model.g.dart';

@riverpod
class TransferCheckedInstructionEditViewModel
    extends _$TransferCheckedInstructionEditViewModel {
  ProviderSubscription<AsyncValue<Account?>>? _destination;

  @override
  TransferCheckedInstructionEditViewState? build(int? index) {
    final draft = ref.watch(transactionCreationViewModelProvider).value;
    if (draft == null) return null;
    TransferCheckedInstructionDraft? original;
    if (index != null) {
      if (index < 0 || index >= draft.instructions.length) return null;
      final instruction = draft.instructions[index];
      if (instruction is! TransferCheckedInstructionDraft) return null;
      original = instruction;
    }
    final sources = ref.listen(instructionMintsProvider(includeFrozen: false), (
      _,
      next,
    ) {
      state = state?.copyWith(sources: next);
    });
    final destination = original?.destination.value.toBase58() ?? '';
    return TransferCheckedInstructionEditViewState(
      sources: sources.read(),
      original: original,
      mint: original?.mint,
      source: original?.source,
      destination: destination,
      destinationAccount: _watchDestination(destination),
      amount: original?.amount.toDecimalString(original.decimals) ?? '',
    );
  }

  AsyncValue<Account?>? _watchDestination(String input) {
    _destination?.close();
    _destination = null;
    final address = input.trim();
    if (AccountAddress.tryParse(address) == null) return null;
    _destination = ref.listen(accountProvider(address), (_, next) {
      state = state?.copyWith(destinationAccount: next);
    });
    return _destination!.read();
  }

  void selectMint(MintAccountAddress? address) {
    final form = state;
    if (form == null || address == null || address == form.mint) return;
    final accounts = form.sources.value
        ?.where((item) => item.mint.address == address)
        .firstOrNull
        ?.accounts;
    if (accounts == null) return;
    final source =
        accounts.where((item) => item.isAssociated).firstOrNull ??
        accounts.first;
    _destination?.close();
    _destination = null;
    state = form.copyWith(
      mint: address,
      source: source.address,
      destination: '',
      destinationAccount: null,
      amount: '',
      submitted: false,
    );
  }

  void selectSource(TokenAccountAddress? address) {
    if (address != null) state = state?.copyWith(source: address);
  }

  void editDestination(String value) {
    state = state?.copyWith(
      destination: value,
      destinationAccount: _watchDestination(value),
    );
  }

  void editAmount(String value) {
    state = state?.copyWith(amount: value);
  }

  bool save() {
    final form = state;
    if (form == null) return false;
    final mint = form.selected?.mint;
    final source = form.sourceAccount;
    final destination = form.validDestination;
    final amount = form.parsedAmount;
    if (mint == null ||
        source == null ||
        destination == null ||
        amount == null) {
      state = form.copyWith(submitted: true);
      return false;
    }
    ref
        .read(transactionCreationViewModelProvider.notifier)
        .save(
          InstructionDraft.transferChecked(
            tokenProgram: mint.program,
            source: source.address,
            mint: mint.address,
            destination: destination.address,
            authority: source.owner,
            amount: amount,
            decimals: mint.decimals,
          ),
          index: index,
        );
    return true;
  }
}
