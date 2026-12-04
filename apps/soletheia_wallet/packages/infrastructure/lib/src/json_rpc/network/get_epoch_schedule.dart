import 'package:application/network.dart';
import 'package:solana_kit_rpc_spec_types/solana_kit_rpc_spec_types.dart'
    show parseJsonWithBigInts;

import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';

class GetEpochSchedule extends JsonRpcMethod<EpochSchedule> {
  const GetEpochSchedule() : super('getEpochSchedule');

  @override
  Object? decodeEnvelope(String source) => parseJsonWithBigInts(source);

  @override
  EpochSchedule decodeResult(Object? json) {
    if (json
        case {
          'slotsPerEpoch': final BigInt length,
          'leaderScheduleSlotOffset': final BigInt offset,
          'warmup': final bool warmup,
          'firstNormalEpoch': final BigInt epoch,
          'firstNormalSlot': final BigInt slot,
        }
        when length.isValidInt && offset.isValidInt && slot.isValidInt) {
      return EpochSchedule(
        slotsPerEpoch: SlotCount(length.toInt()),
        leaderScheduleSlotOffset: SlotCount(offset.toInt()),
        warmup: warmup,
        firstNormalEpoch: Epoch(epoch),
        firstNormalSlot: Slot(slot.toInt()),
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
