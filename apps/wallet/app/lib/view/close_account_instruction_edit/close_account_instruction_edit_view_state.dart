import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:application/transaction.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'close_account_balance_action.dart';

part 'close_account_instruction_edit_view_state.freezed.dart';

@freezed
abstract class CloseAccountInstructionEditViewState
    with _$CloseAccountInstructionEditViewState {
  const CloseAccountInstructionEditViewState._();

  const factory CloseAccountInstructionEditViewState({
    required AccountAddress owner,
    required AsyncValue<List<TokenAccount>> accounts,
    required List<InstructionDraft> preceding,
    required TokenAccountAddress? initialAccount,
    required TokenAccountAddress? account,
    required String initialDestination,
    required String destination,
    AsyncValue<MintAccount?>? mint,
    @Default(CloseAccountBalanceAction.transferChecked)
    CloseAccountBalanceAction preferredAction,
    @Default('') String tokenDestination,
    AsyncValue<TransferCheckedDestination?>? resolution,
    @Default({})
    Map<TokenAccountAddress, CreateIdempotentInstructionDraft> planned,
    @Default(false) bool submitted,
  }) = _CloseAccountInstructionEditViewState;

  TokenAccount? get selected {
    return accounts.value?.where((item) => item.address == account).firstOrNull;
  }

  AccountAddress? get destinationAddress {
    return AccountAddress.tryParse(destination.trim());
  }

  bool get hasChanges {
    return account != initialAccount ||
        destination != initialDestination ||
        preferredAction == CloseAccountBalanceAction.burnChecked ||
        tokenDestination.isNotEmpty;
  }

  /// Wrapped SOL is returned by Close account itself, including the reserve.
  TokenAmount? get remainingAmount {
    final token = selected;
    if (token == null) return null;
    if (token.isNative != null) return TokenAmount(BigInt.zero);
    var remaining = token.amount.value;
    for (final instruction in preceding) {
      if (instruction is BurnCheckedInstructionDraft &&
          instruction.account == token.address &&
          instruction.mint == token.mint &&
          instruction.tokenProgram == token.program) {
        remaining -= instruction.amount.value;
      }
      if (instruction is TransferCheckedInstructionDraft &&
          instruction.mint == token.mint &&
          instruction.tokenProgram == token.program) {
        if (instruction.source == token.address) {
          remaining -= instruction.amount.value;
        }
        if (instruction.destination == token.address) {
          remaining += instruction.amount.value;
        }
      }
    }
    return remaining.isNegative ? null : TokenAmount(remaining);
  }

  bool get hasRemainingTokens {
    return (remainingAmount?.value ?? BigInt.zero) > BigInt.zero;
  }

  List<CloseAccountBalanceAction> get availableActions {
    final token = selected;
    final mintAccount = mint?.asData?.value;
    if (token == null || !hasRemainingTokens) return const [];
    return [
      if (token.canTransferBeforeClose(mintAccount))
        CloseAccountBalanceAction.transferChecked,
      if (token.canBurnBeforeClose(mintAccount))
        CloseAccountBalanceAction.burnChecked,
    ];
  }

  CloseAccountBalanceAction? get action {
    final options = availableActions;
    return options.contains(preferredAction)
        ? preferredAction
        : options.firstOrNull;
  }

  bool get canSubmit {
    final amount = remainingAmount;
    if (amount == null) return false;
    if (amount.value == BigInt.zero) return true;
    return switch (action) {
      null => false,
      CloseAccountBalanceAction.burnChecked => true,
      CloseAccountBalanceAction.transferChecked =>
        tokenDestination.trim().isNotEmpty &&
            resolution is! AsyncLoading &&
            resolution?.error is! TransferCheckedDestinationReadFailed,
    };
  }
}
