import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'mint_account_address.dart';
import 'token_account_address.dart';
import 'token_amount.dart';
import 'token_program.dart';

part 'token_account.freezed.dart';

@freezed
sealed class TokenAccount with _$TokenAccount {
  const factory TokenAccount({
    required TokenAccountAddress address,
    required AccountAddress owner,
    required TokenProgram program,
    required MintAccountAddress mint,
    required TokenAmount amount,
    required bool isAssociated,
  }) = _TokenAccount;
}
