import 'package:freezed_annotation/freezed_annotation.dart';

import 'mint_account_address.dart';
import 'token_account_address.dart';
import 'token_amount.dart';

part 'token_account.freezed.dart';

@freezed
sealed class TokenAccount with _$TokenAccount {
  const factory TokenAccount({
    required TokenAccountAddress address,
    required MintAccountAddress mint,
    required TokenAmount amount,
  }) = _TokenAccount;
}
