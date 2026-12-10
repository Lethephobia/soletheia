import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../token/mint_account_address.dart';
import '../token/token_amount.dart';
import '../token/token_decimals.dart';
import 'transaction_account_index.dart';

part 'transaction_token_balance.freezed.dart';

@Freezed(copyWith: false)
sealed class TransactionTokenBalance with _$TransactionTokenBalance {
  const factory TransactionTokenBalance({
    required TransactionAccountIndex accountIndex,
    required MintAccountAddress mint,
    required AccountAddress? owner,
    required TokenAmount amount,
    required TokenDecimals decimals,
  }) = _TransactionTokenBalance;
}
