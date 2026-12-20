import 'package:application/account.dart';
import 'package:application/token.dart';

import '../json_rpc_account_data.dart';
import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';

class GetTokenAccountsByOwner
    extends JsonRpcMethod<({int slot, List<JsonRpcAccountData> accounts})> {
  const GetTokenAccountsByOwner(
    this.owner, {
    required this.program,
    required this.commitment,
    required this.minContextSlot,
  }) : super('getTokenAccountsByOwner');

  final String owner;
  final TokenProgram program;
  final String commitment;
  final int minContextSlot;

  @override
  List<Object?> get params {
    return [
      owner,
      {'programId': program.programId},
      {
        'encoding': 'base64',
        'commitment': commitment,
        'minContextSlot': minContextSlot,
      },
    ];
  }

  @override
  ({int slot, List<JsonRpcAccountData> accounts}) decodeResult(Object? json) {
    if (json
        case {'context': {'slot': final int slot}, 'value': final List accounts}
        when slot >= minContextSlot) {
      return (
        slot: slot,
        accounts: [for (final entry in accounts) _decodeAccount(entry)],
      );
    }
    throw const JsonRpcInvalidResponse();
  }

  JsonRpcAccountData _decodeAccount(Object? json) {
    if (json case {'pubkey': final String address, 'account': final value}) {
      return JsonRpcAccountData.fromJson(
        AccountAddress.fromBase58(address),
        value,
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
