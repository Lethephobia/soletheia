import 'package:application/network.dart';
import 'package:solana_kit_rpc_spec_types/solana_kit_rpc_spec_types.dart'
    show parseJsonWithBigInts;

import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';

class GetBlockHeight extends JsonRpcMethod<BlockHeight> {
  const GetBlockHeight() : super('getBlockHeight');

  @override
  List<Object?> get params => const [
    {'commitment': 'finalized'},
  ];

  @override
  Object? decodeEnvelope(String source) => parseJsonWithBigInts(source);

  @override
  BlockHeight decodeResult(Object? json) {
    if (json is BigInt) return BlockHeight(json);
    throw const JsonRpcInvalidResponse();
  }
}
