import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final schedule = EpochSchedule(
    slotsPerEpoch: SlotCount(100),
    leaderScheduleSlotOffset: SlotCount(80),
    warmup: true,
    firstNormalEpoch: Epoch(BigInt.two),
    firstNormalSlot: Slot(96),
  );

  test('locates the first and last slot of warmup and normal epochs', () {
    for (final (slot, epoch, index, count) in [
      (0, 0, 0, 32),
      (31, 0, 31, 32),
      (32, 1, 0, 64),
      (95, 1, 63, 64),
      (96, 2, 0, 100),
      (195, 2, 99, 100),
      (196, 3, 0, 100),
    ]) {
      expect(schedule.positionAt(Slot(slot)), (
        epoch: Epoch(BigInt.from(epoch)),
        slotIndex: SlotIndex(index),
        slotsInEpoch: SlotCount(count),
      ));
    }
  });

  test(
    'separates counters from live progress and owns an immutable leader window',
    () {
      final leader = AccountAddress(Uint8List(32));
      final leaders = {Slot(96): leader};
      final info = EpochInfo(
        epoch: Epoch(BigInt.one),
        absoluteSlot: Slot(95),
        slotIndex: SlotIndex(63),
        slotsInEpoch: SlotCount(64),
        blockHeight: BlockHeight(BigInt.from(89)),
        transactionCount: null,
      );
      ClusterProgress snapshot(SlotInfo? notification) {
        return ClusterProgress(
          epochInfo: info,
          slotInfo: notification,
          epochSchedule: schedule,
          slotLeaders: leaders,
        );
      }

      final initial = snapshot(null);
      expect(initial.currentSlot, Slot(95));
      expect(initial.currentLeader, isNull);
      expect(initial.epochProgress, 63 / 64);
      expect(initial.remainingSlots, SlotCount(1));
      final next = snapshot(
        SlotInfo(slot: Slot(96), parent: Slot(95), root: Slot(61)),
      );
      leaders.clear();
      expect(next.currentLeader, leader);
      expect(next.slotLeaders.clear, throwsUnsupportedError);
      expect(next.currentEpoch, Epoch(BigInt.two));
      expect(next.currentSlotIndex, SlotIndex(0));
      expect(next.currentSlotsInEpoch, SlotCount(100));
      expect(next.epochProgress, 0);
      expect(next.remainingSlots, SlotCount(100));
      expect(next.epochInfo, info);
    },
  );

  test(
    'validates slot units and unsigned 64-bit counters at their boundaries',
    () {
      final max = (BigInt.one << 64) - BigInt.one;
      expect(BlockHeight(max).value, max);
      expect(TransactionCount(max).value, max);
      expect(
        () => TransactionCount(max + BigInt.one),
        throwsA(isA<TransactionCountOutOfRange>()),
      );
      expect(
        () => BlockHeight(-BigInt.one),
        throwsA(isA<BlockHeightOutOfRange>()),
      );
      expect(() => SlotCount(-1), throwsA(isA<SlotCountOutOfRange>()));
      expect(() => SlotIndex(-1), throwsA(isA<SlotIndexOutOfRange>()));
      expect(
        () => EpochSchedule(
          slotsPerEpoch: SlotCount(0),
          leaderScheduleSlotOffset: SlotCount(0),
          warmup: false,
          firstNormalEpoch: Epoch(BigInt.zero),
          firstNormalSlot: Slot(0),
        ),
        throwsA(isA<SlotCountOutOfRange>()),
      );
    },
  );
}
