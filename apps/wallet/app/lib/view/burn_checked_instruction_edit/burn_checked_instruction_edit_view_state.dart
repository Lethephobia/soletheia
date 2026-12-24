import 'package:application/token.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'burn_checked_account.dart';

part 'burn_checked_instruction_edit_view_state.freezed.dart';

@freezed
abstract class BurnCheckedInstructionEditViewState
    with _$BurnCheckedInstructionEditViewState {
  const BurnCheckedInstructionEditViewState._();

  const factory BurnCheckedInstructionEditViewState({
    required AsyncValue<List<BurnCheckedAccount>> accounts,
    TokenAccountAddress? initialAccount,
    TokenAccountAddress? account,
    required String initialAmount,
    required String amount,
    @Default(false) bool submitted,
    @Default(false) bool maxSelected,
  }) = _BurnCheckedInstructionEditViewState;

  BurnCheckedAccount? get selected {
    return accounts.value
        ?.where((item) => item.account.address == account)
        .firstOrNull;
  }

  bool get hasChanges => account != initialAccount || amount != initialAmount;

  TokenAmount? get parsedAmount {
    final source = selected;
    if (source == null) return null;
    final value = TokenAmount.tryParse(amount.trim(), source.mint.decimals);
    if (value == null ||
        value.value == BigInt.zero ||
        value.value > source.available.value) {
      return null;
    }
    return value;
  }
}
