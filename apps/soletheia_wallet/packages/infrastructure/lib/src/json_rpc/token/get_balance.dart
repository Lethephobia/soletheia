import 'package:application/token.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_integer.dart';
import '../json_rpc_method.dart';

class GetBalance extends JsonRpcMethod<({int slot, Lamports balance})> {
  const GetBalance(
    this.owner, {
    required this.commitment,
    required this.minContextSlot,
  }) : super('getBalance');

  final String owner;
  final String commitment;
  final int minContextSlot;

  @override
  List<Object?> get params {
    return [
      owner,
      {'commitment': commitment, 'minContextSlot': minContextSlot},
    ];
  }

  @override
  ({int slot, Lamports balance}) decodeResult(Object? json) {
    if (json case {'context': {'slot': final int slot}, 'value': final lamports}
        when slot >= minContextSlot) {
      return (
        slot: slot,
        balance: Lamports(JsonRpcInteger.unsigned(lamports, 64)),
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
