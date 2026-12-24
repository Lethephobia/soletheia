import 'dart:convert';
import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';

import 'json_rpc_exception.dart';
import 'json_rpc_integer.dart';

/// The unclassified account returned by the binary JSON-RPC methods.
class JsonRpcAccountData {
  const JsonRpcAccountData({
    required this.address,
    required this.owner,
    required this.executable,
    required this.lamports,
    required this.data,
  });

  factory JsonRpcAccountData.fromJson(AccountAddress address, Object? json) {
    if (json case {
      'owner': final String owner,
      'lamports': final lamports,
      'executable': final bool executable,
      'data': [final String encoded, 'base64'],
    }) {
      return JsonRpcAccountData(
        address: address,
        owner: AccountAddress.fromBase58(owner),
        lamports: Lamports(JsonRpcInteger.unsigned(lamports, 64)),
        executable: executable,
        data: AccountData(base64Decode(encoded)),
      );
    }
    throw const JsonRpcInvalidResponse();
  }

  final AccountAddress address;
  final AccountAddress owner;
  final bool executable;
  final Lamports lamports;
  final AccountData data;

  Uint8List get bytes => data.bytes;
}
