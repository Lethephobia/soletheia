import 'package:application/account.dart';
import 'package:solana_kit_rpc_spec_types/solana_kit_rpc_spec_types.dart';

import 'json_rpc_account_data.dart';
import 'json_rpc_exception.dart';
import 'json_rpc_method.dart';

class GetMultipleAccounts
    extends JsonRpcMethod<Map<String, JsonRpcAccountData?>> {
  const GetMultipleAccounts(
    this.addresses,
    this.minContextSlot, {
    required this.commitment,
  }) : super('getMultipleAccounts');

  static const maxAddresses = 100;
  final List<String> addresses;
  final int minContextSlot;
  final String commitment;

  @override
  List<Object?> get params {
    return [
      addresses,
      {
        'encoding': 'base64',
        'commitment': commitment,
        'minContextSlot': minContextSlot,
      },
    ];
  }

  @override
  Object? decodeEnvelope(String source) => parseJsonWithBigInts(source);

  @override
  Map<String, JsonRpcAccountData?> decodeResult(Object? json) {
    if (json case {'value': final List<dynamic> values}
        when values.length == addresses.length) {
      return {
        for (var i = 0; i < values.length; i++)
          addresses[i]: values[i] == null
              ? null
              : JsonRpcAccountData.fromJson(
                  AccountAddress.fromBase58(addresses[i]),
                  values[i],
                ),
      };
    }
    throw const JsonRpcInvalidResponse();
  }
}
