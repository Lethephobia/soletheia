import 'package:application/token.dart';
import 'package:bs58/bs58.dart';

import '../json_rpc_client.dart';
import 'get_token_accounts_by_owner.dart';

class TokenAccountRpc {
  TokenAccountRpc(this.client, this.owner);

  final JsonRpcClient client;
  final String owner;

  static const commitment = 'confirmed';

  Future<List<TokenAccount>> readTokens(int slot) async {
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
    return [for (final response in responses) ...response.result]..sort(
      (a, b) => base58
          .encode(a.address.value.bytes)
          .compareTo(base58.encode(b.address.value.bytes)),
    );
  }
}
