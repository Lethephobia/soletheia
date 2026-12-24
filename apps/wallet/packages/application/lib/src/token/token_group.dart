import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'token_group_exception.dart';
import 'token_group_size.dart';

part 'token_group.freezed.dart';

@freezed
sealed class TokenGroup with _$TokenGroup {
  factory TokenGroup({
    AccountAddress? updateAuthority,
    required TokenGroupSize size,
    required TokenGroupSize maxSize,
  }) = _TokenGroup;

  TokenGroup._({
    this.updateAuthority,
    required this.size,
    required this.maxSize,
  }) {
    if (size.value > maxSize.value) {
      throw TokenGroupSizeExceedsMaximum(size, maxSize);
    }
  }

  final AccountAddress? updateAuthority;
  final TokenGroupSize size;
  final TokenGroupSize maxSize;
}
