import 'package:application/account.dart';
import 'package:solana_kit_rpc_spec_types/solana_kit_rpc_spec_types.dart';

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
  Object? decodeEnvelope(String source) => parseJsonWithBigInts(source);

  @override
  ({int slot, Map<String, JsonRpcAccountData?> accounts}) decodeResult(
    Object? json,
  ) {
    if (json
        case {
          'context': {'slot': final BigInt slot},
          'value': final List<dynamic> values,
        }
        when slot.isValidInt &&
            !slot.isNegative &&
            values.length == addresses.length) {
      return (
        slot: slot.toInt(),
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
