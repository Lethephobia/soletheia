import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';

class GetGenesisHash extends JsonRpcMethod<String> {
  const GetGenesisHash() : super('getGenesisHash');

  @override
  String decodeResult(Object? json) {
    if (json is String) return json;
    throw const JsonRpcInvalidResponse();
  }
}
