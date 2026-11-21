import 'dart:convert';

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
  Map<String, JsonRpcAccountData?> decodeResult(Object? json) {
    if (json case {'value': final List<dynamic> values}
        when values.length == addresses.length) {
      return {
        for (var i = 0; i < values.length; i++)
          addresses[i]: _decodeAccount(values[i]),
      };
    }
    throw const JsonRpcInvalidResponse();
  }

  static JsonRpcAccountData? _decodeAccount(Object? value) {
    if (value == null) return null;
    if (value case {
      'owner': final String owner,
      'data': [final String encoded, 'base64'],
    }) {
      return (owner: owner, bytes: base64Decode(encoded));
    }
    throw const JsonRpcInvalidResponse();
  }
}
