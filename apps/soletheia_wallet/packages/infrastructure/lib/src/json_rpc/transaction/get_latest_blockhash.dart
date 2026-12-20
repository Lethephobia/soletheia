import 'package:application/network.dart';
import 'package:application/transaction.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_integer.dart';
import '../json_rpc_method.dart';

class GetLatestBlockhash extends JsonRpcMethod<LatestBlockhash> {
  const GetLatestBlockhash() : super('getLatestBlockhash');

  @override
  List<Object?> get params => const [
    {'commitment': 'confirmed'},
  ];

  @override
  LatestBlockhash decodeResult(Object? json) {
    if (json case {
      'context': {'slot': final int slot},
      'value': {
        'blockhash': final String blockhash,
        'lastValidBlockHeight': final height,
      },
    }) {
      return LatestBlockhash(
        blockhash: Blockhash.fromBase58(blockhash),
        lastValidBlockHeight: BlockHeight(JsonRpcInteger.read(height)),
        contextSlot: Slot(slot),
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
