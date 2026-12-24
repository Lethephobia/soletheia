import 'package:freezed_annotation/freezed_annotation.dart';

import 'slot_exception.dart';

part 'slot.freezed.dart';

/// A Solana slot number.
@Freezed(copyWith: false)
sealed class Slot with _$Slot {
  factory Slot(int value) = _Slot;

  Slot._(this.value) {
    if (value < 0) {
      throw SlotOutOfRange(value);
    }
  }

  final int value;

  bool isBefore(Slot other) => value < other.value;
}
