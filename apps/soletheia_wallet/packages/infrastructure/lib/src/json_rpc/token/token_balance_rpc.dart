import 'package:application/token.dart';
import 'package:bs58/bs58.dart';

import '../json_rpc_client.dart';
import 'get_balance.dart';
import 'get_token_accounts_by_owner.dart';

class TokenBalanceRpc {
  TokenBalanceRpc(this.client, this.owner);

  final JsonRpcClient client;
  final String owner;

  static const tokenProgramId = 'TokenkegQfeZyiNwAJbNbGKPFXCWuBvf9Ss623VQ5DA';
  static const token2022ProgramId =
      'TokenzQdBNbLqP5VEhdkAS6EPFLC1PHnBqCXEpPxuEb';
  static const commitment = 'confirmed';

  Future<Lamports> readLamports(int slot) async {
    final response = await client.call(
      GetBalance(owner, commitment: commitment, minContextSlot: slot),
    );
    return response.result;
  }

  Future<List<MintBalance>> readTokens(int slot) async {
    final responses = await Future.wait([
      for (final program in const [tokenProgramId, token2022ProgramId])
        client.call(
          GetTokenAccountsByOwner(
            owner,
            programId: program,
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
        if (previous != null && previous.decimals != account.decimals) {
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
