import 'package:freezed_annotation/freezed_annotation.dart';

import 'slot_count_exception.dart';

part 'slot_count.freezed.dart';

/// A number of Solana slots.
@Freezed(copyWith: false)
sealed class SlotCount with _$SlotCount {
  factory SlotCount(int value) = _SlotCount;

  SlotCount._(this.value) {
    if (value < 0) {
      throw SlotCountOutOfRange(value);
    }
  }

  final int value;
}
