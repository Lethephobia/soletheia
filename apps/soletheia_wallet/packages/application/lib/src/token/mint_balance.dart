import 'package:freezed_annotation/freezed_annotation.dart';

import 'mint_account_address.dart';
import 'token_amount.dart';
import 'token_decimals.dart';
import 'token_program.dart';

part 'mint_balance.freezed.dart';

@freezed
sealed class MintBalance with _$MintBalance {
  const factory MintBalance({
    required MintAccountAddress mint,
    required TokenProgram program,
    required TokenAmount amount,
    required TokenDecimals decimals,
  }) = _MintBalance;
}
