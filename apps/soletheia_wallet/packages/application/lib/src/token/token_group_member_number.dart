import 'package:freezed_annotation/freezed_annotation.dart';

import 'token_group_member_number_exception.dart';

part 'token_group_member_number.freezed.dart';

/// A member number encoded by the SPL token group interface.
@Freezed(copyWith: false)
sealed class TokenGroupMemberNumber with _$TokenGroupMemberNumber {
  factory TokenGroupMemberNumber(BigInt value) = _TokenGroupMemberNumber;

  TokenGroupMemberNumber._(this.value) {
    if (value.isNegative || value.bitLength > 64) {
      throw TokenGroupMemberNumberOutOfRange(value);
    }
  }

  final BigInt value;
}
