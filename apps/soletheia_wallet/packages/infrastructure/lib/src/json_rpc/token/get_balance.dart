import 'package:application/token.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';

class GetBalance extends JsonRpcMethod<Lamports> {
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
  Lamports decodeResult(Object? json) {
    if (json case {'value': final int lamports} when lamports >= 0) {
      return Lamports(BigInt.from(lamports));
    }
    throw const JsonRpcInvalidResponse();
  }
}
