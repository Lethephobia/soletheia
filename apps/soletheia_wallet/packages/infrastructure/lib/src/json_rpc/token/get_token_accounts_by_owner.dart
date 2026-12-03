import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:solana_kit_rpc_spec_types/solana_kit_rpc_spec_types.dart';

import '../json_rpc_account_data.dart';
import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';

class GetTokenAccountsByOwner extends JsonRpcMethod<List<JsonRpcAccountData>> {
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
  Object? decodeEnvelope(String source) => parseJsonWithBigInts(source);

  @override
  List<JsonRpcAccountData> decodeResult(Object? json) {
    if (json case {'value': final List accounts}) {
      return [for (final entry in accounts) _decodeAccount(entry)];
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
