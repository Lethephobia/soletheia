import 'package:freezed_annotation/freezed_annotation.dart';

import '../token/decimal_string.dart';
import '../token/mint_account_address.dart';
import '../token/token_amount.dart';
import '../token/token_decimals.dart';

part 'transaction_token_balance_change.freezed.dart';

@Freezed(copyWith: false)
sealed class TransactionTokenBalanceChange
    with _$TransactionTokenBalanceChange {
  const TransactionTokenBalanceChange._();

  const factory TransactionTokenBalanceChange({
    required MintAccountAddress mint,
    required TokenAmount before,
    required TokenAmount after,
    required TokenDecimals decimals,
  }) = _TransactionTokenBalanceChange;

  BigInt get amount => after.value - before.value;

  String toDecimalString() => decimalString(amount, decimals.value);
}
