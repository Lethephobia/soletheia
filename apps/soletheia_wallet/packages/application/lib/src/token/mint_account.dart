import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'mint_account_address.dart';
import 'token_amount.dart';
import 'token_decimals.dart';
import 'token_metadata.dart';
import 'token_program.dart';

part 'mint_account.freezed.dart';

@freezed
sealed class MintAccount with _$MintAccount {
  const factory MintAccount({
    required MintAccountAddress address,
    required TokenProgram program,
    required TokenDecimals decimals,
    required TokenAmount supply,
    AccountAddress? mintAuthority,
    AccountAddress? freezeAuthority,
    TokenMetadata? metadata,
  }) = _MintAccount;
}
