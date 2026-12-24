import 'package:application/network.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_integer.dart';
import '../json_rpc_method.dart';

class GetEpochInfo extends JsonRpcMethod<EpochInfo> {
  const GetEpochInfo({this.minContextSlot}) : super('getEpochInfo');

  final Slot? minContextSlot;

  @override
  List<Object?> get params {
    return [
      {
        'commitment': 'processed',
        if (minContextSlot case final slot?) 'minContextSlot': slot.value,
      },
    ];
  }

  @override
  EpochInfo decodeResult(Object? json) {
    if (json
        case {
          'epoch': final epoch,
          'absoluteSlot': final int slot,
          'slotIndex': final int index,
          'slotsInEpoch': final int count,
          'blockHeight': final height,
        }
        when slot >= (minContextSlot?.value ?? 0) &&
            !index.isNegative &&
            index < count) {
      final transactions = switch (json['transactionCount']) {
        null => null,
        final value => TransactionCount(JsonRpcInteger.read(value)),
      };
      return EpochInfo(
        epoch: Epoch(JsonRpcInteger.read(epoch)),
        absoluteSlot: Slot(slot),
        slotIndex: SlotIndex(index),
        slotsInEpoch: SlotCount(count),
        blockHeight: BlockHeight(JsonRpcInteger.read(height)),
        transactionCount: transactions,
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
