import 'package:freezed_annotation/freezed_annotation.dart';

import 'slot_index_exception.dart';

part 'slot_index.freezed.dart';

/// A zero-based slot index within an epoch.
@Freezed(copyWith: false)
sealed class SlotIndex with _$SlotIndex {
  factory SlotIndex(int value) = _SlotIndex;

  SlotIndex._(this.value) {
    if (value < 0) {
      throw SlotIndexOutOfRange(value);
    }
  }

  final int value;
}
