import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';

import '../json_rpc_exception.dart';
import '../json_rpc_method.dart';
import 'token_account_data.dart';

class GetTokenAccountsByOwner extends JsonRpcMethod<List<TokenAccountData>> {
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
  List<TokenAccountData> decodeResult(Object? json) {
    if (json case {'value': final List accounts}) {
      return [for (final entry in accounts) _decodeAccount(entry)];
    }
    throw const JsonRpcInvalidResponse();
  }

  TokenAccountData _decodeAccount(Object? json) {
    if (json case {
      'pubkey': final String address,
      'account': {
        'data': {
          'parsed': {
            'type': 'account',
            'info': {
              'owner': final String accountOwner,
              'mint': final String mint,
              'tokenAmount': {'amount': final String raw},
            },
          },
        },
      },
    }) {
      return (
        address: TokenAccountAddress(AccountAddress(base58.decode(address))),
        owner: AccountAddress(base58.decode(accountOwner)),
        mint: MintAccountAddress(AccountAddress(base58.decode(mint))),
        amount: TokenAmount(BigInt.parse(raw, radix: 10)),
      );
    }
    throw const JsonRpcInvalidResponse();
  }
}
