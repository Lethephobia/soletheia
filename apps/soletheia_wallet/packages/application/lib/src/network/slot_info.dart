import 'package:freezed_annotation/freezed_annotation.dart';

import 'slot.dart';

part 'slot_info.freezed.dart';

/// A processed slot, its parent, and the root reported in the same notification.
@freezed
sealed class SlotInfo with _$SlotInfo {
  const factory SlotInfo({
    required Slot slot,
    required Slot parent,
    required Slot root,
  }) = _SlotInfo;
}
