import 'package:freezed_annotation/freezed_annotation.dart';

import 'decimal_string.dart';
import 'token_amount_exception.dart';
import 'token_decimals.dart';

part 'token_amount.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenAmount with _$TokenAmount {
  factory TokenAmount(BigInt value) = _TokenAmount;

  TokenAmount._(this.value) {
    if (value.isNegative) throw NegativeTokenAmount(value);
  }

  final BigInt value;

  String toDecimalString(TokenDecimals decimals) {
    return decimalString(value, decimals.value);
  }
}
