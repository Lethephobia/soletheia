import 'dart:convert';

import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';
import 'metadata_account.dart';
import 'token_balance_rpc.dart';

class GetMultipleAccounts extends JsonRpcMethod<Map<String, MetadataAccount?>> {
  const GetMultipleAccounts(this.addresses, this.minContextSlot)
    : super('getMultipleAccounts');

  static const maxAddresses = 100;
  final List<String> addresses;
  final int minContextSlot;

  @override
  List<Object?> get params {
    return [
      addresses,
      {
        'encoding': 'base64',
        'commitment': TokenBalanceRpc.commitment,
        'minContextSlot': minContextSlot,
      },
    ];
  }

  @override
  Map<String, MetadataAccount?> decodeResult(Object? json) {
    if (json case {'value': final List<dynamic> values}
        when values.length == addresses.length) {
      return {
        for (var i = 0; i < values.length; i++)
          addresses[i]: _decodeAccount(values[i]),
      };
    }
    throw const JsonRpcInvalidResponse();
  }

  static MetadataAccount? _decodeAccount(Object? value) {
    if (value == null) return null;
    if (value case {
      'owner': final String owner,
      'data': [final String encoded, 'base64'],
    }) {
      return MetadataAccount(owner, base64Decode(encoded));
    }
    throw const JsonRpcInvalidResponse();
  }
}
