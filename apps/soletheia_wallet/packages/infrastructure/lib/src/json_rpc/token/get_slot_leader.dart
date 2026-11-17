import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';
import 'token_balance_rpc.dart';

class GetSlotLeader extends JsonRpcMethod<String> {
  const GetSlotLeader() : super('getSlotLeader');

  @override
  List<Object?> get params => [
    {'commitment': TokenBalanceRpc.commitment},
  ];

  @override
  String decodeResult(Object? json) {
    if (json is String) return json;
    throw const JsonRpcInvalidResponse();
  }
}
