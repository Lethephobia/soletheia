import 'package:freezed_annotation/freezed_annotation.dart';

import 'block_height_exception.dart';

part 'block_height.freezed.dart';

/// The block height reported by the RPC node at an observed slot.
@Freezed(copyWith: false)
sealed class BlockHeight with _$BlockHeight {
  factory BlockHeight(BigInt value) = _BlockHeight;

  BlockHeight._(this.value) {
    if (value.isNegative || value.bitLength > 64) {
      throw BlockHeightOutOfRange(value);
    }
  }

  final BigInt value;
}
