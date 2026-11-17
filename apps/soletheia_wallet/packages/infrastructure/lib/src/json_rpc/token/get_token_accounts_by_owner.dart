import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';

class GetTokenAccountsByOwner extends JsonRpcMethod<List<MintBalance>> {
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
        'encoding': 'jsonParsed',
        'commitment': commitment,
        'minContextSlot': minContextSlot,
      },
    ];
  }

  @override
  List<MintBalance> decodeResult(Object? json) {
    if (json case {'value': final List accounts}) {
      return [for (final account in accounts) _decodeAccount(account)];
    }
    throw const JsonRpcInvalidResponse();
  }

  MintBalance _decodeAccount(Object? json) {
    if (json case {
      'account': {
        'data': {
          'parsed': {
            'type': 'account',
            'info': {
              'mint': final String mint,
              'tokenAmount': {
                'amount': final String raw,
                'decimals': final int decimals,
              },
            },
          },
        },
      },
    }) {
      return MintBalance(
        mint: MintAccountAddress(AccountAddress(base58.decode(mint))),
        program: program,
        amount: TokenAmount(BigInt.parse(raw, radix: 10)),
        decimals: TokenDecimals(decimals),
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
