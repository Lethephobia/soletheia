import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../transaction_creation/transaction_creation_view_model.dart';
import 'transfer_sol_destination_error.dart';
import 'transfer_sol_instruction_edit_view_state.dart';

part 'transfer_sol_instruction_edit_view_model.g.dart';

@riverpod
class TransferSolInstructionEditViewModel
    extends _$TransferSolInstructionEditViewModel {
  static final _addressPattern = RegExp(r'^[1-9A-HJ-NP-Za-km-z]{32,44}$');

  @override
  TransferSolInstructionEditViewState? build(int? index) {
    final draft = ref.watch(transactionCreationViewModelProvider).value;
    if (draft == null) return null;
    TransferSolInstructionDraft? original;
    if (index != null) {
      if (index < 0 || index >= draft.instructions.length) return null;
      final instruction = draft.instructions[index];
      if (instruction is! TransferSolInstructionDraft) return null;
      original = instruction;
    }
    final source = original?.source ?? draft.feePayer;
    final isMax = original?.amount is MaxTransferSolAmount;
    final canUseMax = !draft.instructions.indexed.any((entry) {
      final (position, instruction) = entry;
      return position != index &&
          instruction is TransferSolInstructionDraft &&
          instruction.source == source &&
          instruction.amount is MaxTransferSolAmount;
    });
    final destination = original?.destination.toBase58() ?? '';
    final amount = switch (original?.amount) {
      FixedTransferSolAmount(:final lamports) =>
        lamports.toSol().toDecimalString(),
      MaxTransferSolAmount() || null => '',
    };
    return TransferSolInstructionEditViewState(
      source: source,
      isInitiallyMax: isMax,
      isMax: isMax,
      canUseMax: canUseMax,
      initialDestination: destination,
      initialAmount: amount,
      destination: destination,
      amount: amount,
    );
  }

  void editDestination(String value) {
    state = state?.copyWith(destination: value, destinationError: null);
  }

  void editAmount(String value) {
    state = state?.copyWith(amount: value, invalidAmount: false);
  }

  void toggleMax() {
    final form = state;
    if (form == null || !form.canUseMax) return;
    state = form.copyWith(
      isMax: !form.isMax,
      invalidAmount: false,
      destinationError:
          form.destinationError == TransferSolDestinationError.sameAsSource
          ? null
          : form.destinationError,
    );
  }

  bool save() {
    final form = state;
    if (form == null) return false;
    final address = form.destination.trim();
    AccountAddress? destination;
    if (_addressPattern.hasMatch(address)) {
      try {
        destination = AccountAddress.fromBase58(address);
      } on AccountAddressException {
        // A Base58 string can still decode to the wrong number of bytes.
        destination = null;
      }
    }
    final destinationError = switch (destination) {
      null => TransferSolDestinationError.invalidAddress,
      _ when form.isMax && destination == form.source =>
        TransferSolDestinationError.sameAsSource,
      _ => null,
    };
    TransferSolAmount? amount;
    if (form.isMax) {
      amount = const TransferSolAmount.max();
    } else {
      final lamports = Sol.tryParse(form.amount.trim())?.lamports;
      if (lamports != null && lamports.value > BigInt.zero) {
        amount = TransferSolAmount.fixed(lamports);
      }
    }
    if (destination == null || destinationError != null || amount == null) {
      state = form.copyWith(
        destinationError: destinationError,
        invalidAmount: amount == null,
      );
      return false;
    }
    ref
        .read(transactionCreationViewModelProvider.notifier)
        .save(
          InstructionDraft.transferSol(
            source: form.source,
            destination: destination,
            amount: amount,
          ),
          index: index,
        );
    return true;
  }
}
