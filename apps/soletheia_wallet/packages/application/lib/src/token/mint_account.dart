import 'package:freezed_annotation/freezed_annotation.dart';

import 'mint_account_address.dart';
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
    TokenMetadata? metadata,
  }) = _MintAccount;
}
