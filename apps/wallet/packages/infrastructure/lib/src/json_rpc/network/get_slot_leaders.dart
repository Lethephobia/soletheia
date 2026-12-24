import 'package:application/account.dart';
import 'package:application/network.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';

class GetSlotLeaders extends JsonRpcMethod<Map<Slot, AccountAddress>> {
  const GetSlotLeaders(this.startSlot, this.limit) : super('getSlotLeaders');

  final Slot startSlot;
  final int limit;

  @override
  List<Object?> get params => [startSlot.value, limit];

  @override
  Map<Slot, AccountAddress> decodeResult(Object? json) {
    if (json is! List<Object?> || json.length > limit) {
      throw const JsonRpcInvalidResponse();
    }
    final leaders = <Slot, AccountAddress>{};
    for (final (index, address) in json.indexed) {
      if (address is! String) throw const JsonRpcInvalidResponse();
      try {
        leaders[Slot(startSlot.value + index)] = AccountAddress.fromBase58(
          address,
        );
      } on ArgumentError {
        throw const JsonRpcInvalidResponse();
      }
    }
    return leaders;
  }
}
