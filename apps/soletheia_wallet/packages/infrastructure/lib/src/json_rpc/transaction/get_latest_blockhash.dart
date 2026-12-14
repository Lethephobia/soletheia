import 'package:application/network.dart';
import 'package:application/transaction.dart';
import 'package:solana_kit_rpc_spec_types/solana_kit_rpc_spec_types.dart'
    show parseJsonWithBigInts;

import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';

class GetLatestBlockhash extends JsonRpcMethod<LatestBlockhash> {
  const GetLatestBlockhash() : super('getLatestBlockhash');

  @override
  List<Object?> get params => const [
    {'commitment': 'confirmed'},
  ];

  @override
  Object? decodeEnvelope(String source) => parseJsonWithBigInts(source);

  @override
  LatestBlockhash decodeResult(Object? json) {
    if (json
        case {
          'context': {'slot': final BigInt slot},
          'value': {
            'blockhash': final String blockhash,
            'lastValidBlockHeight': final BigInt height,
          },
        }
        when slot.isValidInt) {
      return LatestBlockhash(
        blockhash: Blockhash.fromBase58(blockhash),
        lastValidBlockHeight: BlockHeight(height),
        contextSlot: Slot(slot.toInt()),
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
