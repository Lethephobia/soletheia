import 'package:application/account.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'transfer_sol_destination_error.dart';

part 'transfer_sol_instruction_edit_view_state.freezed.dart';

@freezed
abstract class TransferSolInstructionEditViewState
    with _$TransferSolInstructionEditViewState {
  const TransferSolInstructionEditViewState._();

  const factory TransferSolInstructionEditViewState({
    required AccountAddress source,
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

  bool get hasChanges {
    return destination != initialDestination ||
        isMax != isInitiallyMax ||
        (!isMax && amount != initialAmount);
  }
}
