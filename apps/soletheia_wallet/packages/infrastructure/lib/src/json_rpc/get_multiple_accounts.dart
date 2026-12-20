import 'package:application/account.dart';

import 'json_rpc_account_data.dart';
import 'json_rpc_exception.dart';
import 'json_rpc_method.dart';

class GetMultipleAccounts
    extends
        JsonRpcMethod<({int slot, Map<String, JsonRpcAccountData?> accounts})> {
  const GetMultipleAccounts(
    this.addresses,
    this.minContextSlot, {
    required this.commitment,
    this.dataLength,
  }) : super('getMultipleAccounts');

  static const maxAddresses = 100;
  final List<String> addresses;
  final int minContextSlot;
  final String commitment;
  final int? dataLength;

  @override
  List<Object?> get params {
    return [
      addresses,
      {
        'encoding': 'base64',
        'commitment': commitment,
        'minContextSlot': minContextSlot,
        if (dataLength != null)
          'dataSlice': {'offset': 0, 'length': dataLength},
      },
    ];
  }

  @override
  ({int slot, Map<String, JsonRpcAccountData?> accounts}) decodeResult(
    Object? json,
  ) {
    if (json
        case {
          'context': {'slot': final int slot},
          'value': final List<dynamic> values,
        }
        when slot >= minContextSlot && values.length == addresses.length) {
      return (
        slot: slot,
        accounts: {
          for (var i = 0; i < values.length; i++)
            addresses[i]: values[i] == null
                ? null
                : JsonRpcAccountData.fromJson(
                    AccountAddress.fromBase58(addresses[i]),
                    values[i],
                  ),
        },
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
