import 'package:application/network.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_integer.dart';
import '../json_rpc_method.dart';

class GetEpochSchedule extends JsonRpcMethod<EpochSchedule> {
  const GetEpochSchedule() : super('getEpochSchedule');

  @override
  EpochSchedule decodeResult(Object? json) {
    if (json case {
      'slotsPerEpoch': final int length,
      'leaderScheduleSlotOffset': final int offset,
      'warmup': final bool warmup,
      'firstNormalEpoch': final epoch,
      'firstNormalSlot': final int slot,
    }) {
      return EpochSchedule(
        slotsPerEpoch: SlotCount(length),
        leaderScheduleSlotOffset: SlotCount(offset),
        warmup: warmup,
        firstNormalEpoch: Epoch(JsonRpcInteger.read(epoch)),
        firstNormalSlot: Slot(slot),
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
