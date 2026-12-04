import 'package:freezed_annotation/freezed_annotation.dart';

import 'epoch.dart';
import 'slot.dart';
import 'slot_count.dart';
import 'slot_count_exception.dart';
import 'slot_index.dart';

part 'epoch_schedule.freezed.dart';

@Freezed(copyWith: false)
final class EpochSchedule with _$EpochSchedule {
  EpochSchedule({
    required this.slotsPerEpoch,
    required this.leaderScheduleSlotOffset,
    required this.warmup,
    required this.firstNormalEpoch,
    required this.firstNormalSlot,
  }) {
    if (slotsPerEpoch.value == 0) {
      throw SlotCountOutOfRange(slotsPerEpoch.value);
    }
  }

  static const _minimumSlotsPerEpoch = 32;

  final SlotCount slotsPerEpoch;
  final SlotCount leaderScheduleSlotOffset;
  final bool warmup;
  final Epoch firstNormalEpoch;
  final Slot firstNormalSlot;

  /// Locates [slot] in the schedule, including Solana's doubling warmup epochs.
  ({Epoch epoch, SlotIndex slotIndex, SlotCount slotsInEpoch}) positionAt(
    Slot slot,
  ) {
    if (slot.isBefore(firstNormalSlot)) {
      final epoch = (slot.value ~/ _minimumSlotsPerEpoch + 1).bitLength - 1;
      final length = _minimumSlotsPerEpoch << epoch;
      final firstSlot = length - _minimumSlotsPerEpoch;
      return (
        epoch: Epoch(BigInt.from(epoch)),
        slotIndex: SlotIndex(slot.value - firstSlot),
        slotsInEpoch: SlotCount(length),
      );
    }
    final offset = slot.value - firstNormalSlot.value;
    return (
      epoch: Epoch(
        firstNormalEpoch.value + BigInt.from(offset ~/ slotsPerEpoch.value),
      ),
      slotIndex: SlotIndex(offset % slotsPerEpoch.value),
      slotsInEpoch: slotsPerEpoch,
    );
  }
}
