import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderSubscription;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../transaction/planned_token_accounts.dart';
import '../../transaction/transfer_checked_destination.dart';
import '../transaction_creation/transaction_creation_view_model.dart';
import 'transfer_checked_instruction_edit_view_state.dart';
import 'transfer_checked_mints_view_model.dart';
import 'transfer_checked_nft_info_view_model.dart';

part 'transfer_checked_instruction_edit_view_model.g.dart';

@riverpod
class TransferCheckedInstructionEditViewModel
    extends _$TransferCheckedInstructionEditViewModel {
  ProviderSubscription<AsyncValue<TransferCheckedDestination?>>? _destination;

  @override
  TransferCheckedInstructionEditViewState? build(
    int? index, {
    MintAccountAddress? initialMint,
    TokenAccountAddress? initialSource,
  }) {
    final draft = ref.watch(transactionCreationViewModelProvider).value;
    if (draft == null) return null;
    TransferCheckedInstructionDraft? original;
    if (index != null) {
      if (index < 0 || index >= draft.instructions.length) return null;
      final instruction = draft.instructions[index];
      if (instruction is! TransferCheckedInstructionDraft) return null;
      original = instruction;
    }
    TransferCheckedInstructionEditViewState preselect(
      TransferCheckedInstructionEditViewState form,
    ) {
      if (initialMint == null || form.mint != null) return form;
      final source = form.preferredSource(initialMint, source: initialSource);
      if (source == null) return form;
      return form.copyWith(
        initialSource: source,
        mint: source.mint,
        source: source.address,
      );
    }

    final planned = ref.listen(plannedTokenAccountsProvider(index), (_, next) {
      state = state?.copyWith(planned: next.value ?? const {});
    });
    final sources = ref.listen(transferCheckedMintsViewModelProvider(index), (
      _,
      next,
    ) {
      final previous = state;
      if (previous == null) return;
      final form = preselect(previous.copyWith(sources: next));
      state =
          previous.selected?.program == form.selected?.program &&
              previous.sourceAccount?.address == form.sourceAccount?.address
          ? form
          : _watchDestination(form);
    });
    final form = TransferCheckedInstructionEditViewState(
      sources: sources.read(),
      planned: planned.read().value ?? const {},
      original: original,
      mint: original?.mint,
      source: original?.source,
      destination: original?.destination.value.toBase58() ?? '',
      amount: original?.amount.toDecimalString(original.decimals) ?? '',
    );
    return _watchDestination(preselect(form));
  }

  TransferCheckedInstructionEditViewState _watchDestination(
    TransferCheckedInstructionEditViewState form,
  ) {
    _destination?.close();
    _destination = null;
    final input = AccountAddress.tryParse(form.destination.trim());
    final mint = form.selected;
    final source = form.sourceAccount?.address;
    if (input == null || mint == null || source == null) {
      return form.copyWith(resolution: null);
    }
    _destination = ref.listen(
      transferCheckedDestinationProvider(
        index: index,
        input: input,
        mint: mint.address,
        tokenProgram: mint.program,
        source: source,
      ),
      (_, next) {
        state = state?.copyWith(resolution: next);
      },
    );
    return form.copyWith(resolution: _destination!.read());
  }

  void selectMint(MintAccountAddress? address) {
    final form = state;
    if (form == null || address == null) return;
    if (address == form.mint && form.sourceAccount != null) return;
    final source = form.preferredSource(address);
    if (source == null) return;
    _selectAccount(form, source);
  }

  void selectSource(TokenAccountAddress? address) {
    final form = state;
    if (form == null ||
        address == null ||
        address == form.source ||
        form.selected?.nft != null) {
      return;
    }
    final source = form.sources.value
        ?.expand((item) => item.accounts)
        .where((account) => account.address == address)
        .firstOrNull;
    if (source == null) return;
    _selectAccount(form, source);
  }

  void _selectAccount(
    TransferCheckedInstructionEditViewState form,
    TokenAccount source,
  ) {
    if (form.mint == source.mint) {
      state = _watchDestination(form.copyWith(source: source.address));
      return;
    }
    state = _watchDestination(
      form.copyWith(
        mint: source.mint,
        source: source.address,
        destination: '',
        amount: '',
        submitted: false,
      ),
    );
  }

  void editDestination(String value) {
    final form = state;
    if (form == null) return;
    state = _watchDestination(
      form.copyWith(destination: value),
    );
  }

  void editAmount(String value) {
    state = state?.copyWith(amount: value);
  }

  bool save() {
    final form = state;
    if (form == null) return false;
    final mint = form.selected;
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
        .saveTransferChecked(
          source: source,
          destination: destination,
          amount: amount,
          decimals: mint.decimals,
          nftInfo: switch (mint.nft) {
            final nft? => ref.read(
              transferCheckedNftInfoViewModelProvider(nft),
            ),
            null => null,
          },
          index: index,
        );
    return true;
  }
}
