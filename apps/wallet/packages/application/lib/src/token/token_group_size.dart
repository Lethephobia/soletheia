import 'package:freezed_annotation/freezed_annotation.dart';

import 'token_group_size_exception.dart';

part 'token_group_size.freezed.dart';

/// A token group's current or maximum member count.
@Freezed(copyWith: false)
sealed class TokenGroupSize with _$TokenGroupSize {
  factory TokenGroupSize(BigInt value) = _TokenGroupSize;

  TokenGroupSize._(this.value) {
    if (value.isNegative || value.bitLength > 64) {
      throw TokenGroupSizeOutOfRange(value);
    }
  }

  final BigInt value;
}
