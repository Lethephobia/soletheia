import 'package:application/account.dart';
import 'package:solana_kit_rpc_spec_types/solana_kit_rpc_spec_types.dart';

import '../json_rpc_account_data.dart';
import '../json_rpc_account_watch.dart';
import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';

class GetAccountInfo
    extends JsonRpcMethod<({int slot, JsonRpcAccountData? account})> {
  const GetAccountInfo(this.address, this.minContextSlot)
    : super('getAccountInfo');

  final AccountAddress address;
  final int minContextSlot;

  @override
  List<Object?> get params {
    return [
      address.toBase58(),
      {
        'commitment': JsonRpcAccountWatch.commitment,
        'encoding': 'base64',
        'minContextSlot': minContextSlot,
      },
    ];
  }

  // A lamport balance is a JSON u64 and can exceed Dart's int range.
  @override
  Object? decodeEnvelope(String source) => parseJsonWithBigInts(source);

  @override
  ({int slot, JsonRpcAccountData? account}) decodeResult(Object? json) {
    if (json case {'context': {'slot': final BigInt slot}, 'value': final value}
        when slot.isValidInt && !slot.isNegative) {
      return (
        slot: slot.toInt(),
        account: value == null
            ? null
            : JsonRpcAccountData.fromJson(address, value),
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
