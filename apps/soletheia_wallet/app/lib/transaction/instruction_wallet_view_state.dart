import 'package:application/account.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'instruction_wallet_view_state.freezed.dart';

@freezed
abstract class InstructionWalletViewState with _$InstructionWalletViewState {
  const factory InstructionWalletViewState({
    required List<AccountAddress> recent,
    required List<AccountAddress> accounts,
    required bool retrying,
  }) = _InstructionWalletViewState;
}
