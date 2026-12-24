import 'package:freezed_annotation/freezed_annotation.dart';

import 'token_decimals_exception.dart';

part 'token_decimals.freezed.dart';

@Freezed(copyWith: false)
sealed class TokenDecimals with _$TokenDecimals {
  factory TokenDecimals(int value) = _TokenDecimals;

  TokenDecimals._(this.value) {
    if (value < 0 || value > 255) throw TokenDecimalsOutOfRange(value);
  }

  final int value;
}
