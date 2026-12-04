import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'epoch.dart';
import 'epoch_info.dart';
import 'epoch_schedule.dart';
import 'slot.dart';
import 'slot_count.dart';
import 'slot_index.dart';
import 'slot_info.dart';

part 'cluster_progress.freezed.dart';

@Freezed(copyWith: false)
final class ClusterProgress with _$ClusterProgress {
  ClusterProgress({
    required this.epochInfo,
    required this.epochSchedule,
    required this.slotInfo,
    required Map<Slot, AccountAddress> slotLeaders,
  }) : slotLeaders = Map.unmodifiable(slotLeaders);

  final EpochInfo epochInfo;
  final EpochSchedule epochSchedule;
  final SlotInfo? slotInfo;
  final Map<Slot, AccountAddress> slotLeaders;

  Slot get currentSlot {
    final notified = slotInfo?.slot;
    return notified != null && epochInfo.absoluteSlot.isBefore(notified)
        ? notified
        : epochInfo.absoluteSlot;
  }

  Epoch get currentEpoch => epochSchedule.positionAt(currentSlot).epoch;

  SlotIndex get currentSlotIndex {
    return epochSchedule.positionAt(currentSlot).slotIndex;
  }

  SlotCount get currentSlotsInEpoch {
    return epochSchedule.positionAt(currentSlot).slotsInEpoch;
  }

  /// Fraction of the epoch elapsed at the start of [currentSlot].
  double get epochProgress {
    final position = epochSchedule.positionAt(currentSlot);
    return position.slotIndex.value / position.slotsInEpoch.value;
  }

  /// Slot distance from [currentSlot] to the first slot of the next epoch.
  SlotCount get remainingSlots {
    final position = epochSchedule.positionAt(currentSlot);
    return SlotCount(position.slotsInEpoch.value - position.slotIndex.value);
  }

  AccountAddress? get currentLeader => slotLeaders[currentSlot];
}
