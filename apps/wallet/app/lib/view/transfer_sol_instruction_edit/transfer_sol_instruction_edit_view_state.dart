import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'transfer_sol_destination_error.dart';

part 'transfer_sol_instruction_edit_view_state.freezed.dart';

@freezed
abstract class TransferSolInstructionEditViewState
    with _$TransferSolInstructionEditViewState {
  const TransferSolInstructionEditViewState._();

  const factory TransferSolInstructionEditViewState({
    required AccountAddress source,
    required AsyncValue<Lamports>? balance,
    required String initialDestination,
    required String initialAmount,
    required bool isInitiallyMax,
    required bool canUseMax,
    required bool isMax,
    required String destination,
    required String amount,
    TransferSolDestinationError? destinationError,
    @Default(false) bool invalidAmount,
  }) = _TransferSolInstructionEditViewState;

  ({AccountAddress? address, TransferSolDestinationError? error})
  get validatedDestination {
    final address = AccountAddress.tryParse(destination.trim());
    if (address == null) {
      return (address: null, error: TransferSolDestinationError.invalidAddress);
    }
    if (isMax && address == source) {
      return (address: null, error: TransferSolDestinationError.sameAsSource);
    }
    return (address: address, error: null);
  }

  bool get hasChanges {
    return destination != initialDestination ||
        isMax != isInitiallyMax ||
        (!isMax && amount != initialAmount);
  }
}
