import 'package:application/token.dart';
import 'package:bs58/bs58.dart';

import '../json_rpc_client.dart';
import 'get_token_accounts_by_owner.dart';

class TokenBalanceRpc {
  TokenBalanceRpc(this.client, this.owner);

  final JsonRpcClient client;
  final String owner;

  static const commitment = 'confirmed';

  Future<List<MintBalance>> readTokens(int slot) async {
    final responses = await Future.wait([
      for (final program in TokenProgram.values)
        client.call(
          GetTokenAccountsByOwner(
            owner,
            program: program,
            commitment: commitment,
            minContextSlot: slot,
          ),
        ),
    ]);
    final balances = <String, MintBalance>{};
    for (final response in responses) {
      for (final account in response.result) {
        final mint = base58.encode(account.mint.value.bytes);
        final previous = balances[mint];
        if (previous != null &&
            (previous.decimals != account.decimals ||
                previous.program != account.program)) {
          throw const TokenBalanceReadFailed();
        }
        balances[mint] = previous == null
            ? account
            : account.copyWith(
                amount: TokenAmount(
                  previous.amount.value + account.amount.value,
                ),
              );
      }
    }
    final mints = balances.keys.toList()..sort();
    return [for (final mint in mints) balances[mint]!];
  }
}
