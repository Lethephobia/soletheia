import 'package:freezed_annotation/freezed_annotation.dart';

import 'token_group_exception.dart';
import 'token_group_size.dart';

part 'token_group.freezed.dart';

@freezed
sealed class TokenGroup with _$TokenGroup {
  factory TokenGroup({
    required TokenGroupSize size,
    required TokenGroupSize maxSize,
  }) = _TokenGroup;

  TokenGroup._({required this.size, required this.maxSize}) {
    if (size.value > maxSize.value) {
      throw TokenGroupSizeExceedsMaximum(size, maxSize);
    }
  }

  final TokenGroupSize size;
  final TokenGroupSize maxSize;
}
