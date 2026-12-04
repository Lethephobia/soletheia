import 'package:freezed_annotation/freezed_annotation.dart';

import 'block_height.dart';
import 'epoch.dart';
import 'slot.dart';
import 'slot_count.dart';
import 'slot_index.dart';
import 'transaction_count.dart';

part 'epoch_info.freezed.dart';

/// The epoch position and counters observed together at [absoluteSlot].
@freezed
sealed class EpochInfo with _$EpochInfo {
  const factory EpochInfo({
    required Epoch epoch,
    required Slot absoluteSlot,
    required SlotIndex slotIndex,
    required SlotCount slotsInEpoch,
    required BlockHeight blockHeight,
    required TransactionCount? transactionCount,
  }) = _EpochInfo;
}
