import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderSubscription;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../transaction/instruction_mints.dart';
import '../transaction_creation/transaction_creation_view_model.dart';
import 'planned_token_accounts.dart';
import 'transfer_checked_destination.dart';
import 'transfer_checked_instruction_edit_view_state.dart';

part 'transfer_checked_instruction_edit_view_model.g.dart';

@riverpod
class TransferCheckedInstructionEditViewModel
    extends _$TransferCheckedInstructionEditViewModel {
  ProviderSubscription<AsyncValue<TransferCheckedDestination?>>? _destination;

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
    final planned = ref.listen(plannedTokenAccountsProvider(index), (_, next) {
      state = state?.copyWith(planned: next.value ?? const {});
    });
    final sources = ref.listen(instructionMintsProvider(includeFrozen: false), (
      _,
      next,
    ) {
      final previous = state;
      if (previous == null) return;
      final form = previous.copyWith(sources: next);
      state = previous.selected?.mint.program == form.selected?.mint.program
          ? form
          : _watchDestination(form);
    });
    return _watchDestination(
      TransferCheckedInstructionEditViewState(
        sources: sources.read(),
        planned: planned.read().value ?? const {},
        original: original,
        mint: original?.mint,
        source: original?.source,
        destination: original?.destination.value.toBase58() ?? '',
        amount: original?.amount.toDecimalString(original.decimals) ?? '',
      ),
    );
  }

  TransferCheckedInstructionEditViewState _watchDestination(
    TransferCheckedInstructionEditViewState form,
  ) {
    _destination?.close();
    _destination = null;
    final input = AccountAddress.tryParse(form.destination.trim());
    final mint = form.selected?.mint;
    final source = form.source;
    if (input == null || mint == null || source == null) {
      return form.copyWith(resolution: null);
    }
    _destination = ref.listen(
      transferCheckedDestinationProvider(
        index: index,
        input: input,
        asOwner: form.asOwner,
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
      resolution: null,
      asOwner: false,
      amount: '',
      submitted: false,
    );
  }

  void selectSource(TokenAccountAddress? address) {
    final form = state;
    if (form == null || address == null || address == form.source) return;
    state = _watchDestination(form.copyWith(source: address));
  }

  void editDestination(String value, {bool asOwner = false}) {
    final form = state;
    if (form == null) return;
    state = _watchDestination(
      form.copyWith(destination: value, asOwner: asOwner),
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
          creation: destination.requiresCreation
              ? CreateIdempotentInstructionDraft(
                  funder: ref
                      .read(transactionCreationViewModelProvider)
                      .requireValue!
                      .feePayer,
                  wallet: destination.owner,
                  mint: mint.address,
                  tokenProgram: mint.program,
                )
              : null,
          index: index,
        );
    return true;
  }
}
