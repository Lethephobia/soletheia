import 'package:application/network.dart';

import '../json_rpc_integer.dart';
import '../json_rpc_method.dart';

class GetBlockHeight extends JsonRpcMethod<BlockHeight> {
  const GetBlockHeight() : super('getBlockHeight');

  @override
  List<Object?> get params => const [
    {'commitment': 'finalized'},
  ];

  @override
  BlockHeight decodeResult(Object? json) {
    return BlockHeight(JsonRpcInteger.read(json));
  }
}
