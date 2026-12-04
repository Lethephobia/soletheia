import 'package:application/network.dart';
import 'package:solana_kit_rpc_spec_types/solana_kit_rpc_spec_types.dart'
    show parseJsonWithBigInts;

import '../json_rpc_exception.dart';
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
  Object? decodeEnvelope(String source) => parseJsonWithBigInts(source);

  @override
  EpochInfo decodeResult(Object? json) {
    if (json
        case {
          'epoch': final BigInt epoch,
          'absoluteSlot': final BigInt slot,
          'slotIndex': final BigInt index,
          'slotsInEpoch': final BigInt count,
          'blockHeight': final BigInt height,
        }
        when slot.isValidInt &&
            count.isValidInt &&
            !index.isNegative &&
            index < count) {
      final transactions = switch (json['transactionCount']) {
        null => null,
        final BigInt value => TransactionCount(value),
        _ => throw const JsonRpcInvalidResponse(),
      };
      return EpochInfo(
        epoch: Epoch(epoch),
        absoluteSlot: Slot(slot.toInt()),
        slotIndex: SlotIndex(index.toInt()),
        slotsInEpoch: SlotCount(count.toInt()),
        blockHeight: BlockHeight(height),
        transactionCount: transactions,
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
