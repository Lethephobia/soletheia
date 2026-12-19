import 'package:application/token.dart';

import '../json_rpc_client.dart';
import '../json_rpc_exception.dart';
import 'get_token_accounts_by_owner.dart';
import 'token_account_decoder.dart';

class TokenAccountRpc {
  TokenAccountRpc(this.client, this.owner, this.addressDeriver);

  final JsonRpcClient client;
  final String owner;
  final AssociatedTokenAccountAddressDeriver addressDeriver;

  static const commitment = 'confirmed';

  Future<List<TokenAccount>> _readProgram(
    TokenProgram program,
    int slot,
  ) async {
    final response = await client.call(
      GetTokenAccountsByOwner(
        owner,
        program: program,
        commitment: commitment,
        minContextSlot: slot,
      ),
    );
    final decoder = TokenAccountDecoder(program, addressDeriver);
    final accounts = <TokenAccount>[];
    for (final raw in response.result) {
      final account = await decoder.read(raw);
      if (account == null) throw const JsonRpcInvalidResponse();
      accounts.add(account);
    }
    return accounts;
  }

  Future<List<TokenAccount>> readTokens(int slot) async {
    final responses = await Future.wait([
      for (final program in TokenProgram.values) _readProgram(program, slot),
    ]);
    return [for (final response in responses) ...response]..sort(
      (a, b) =>
          a.address.value.toBase58().compareTo(b.address.value.toBase58()),
    );
  }
}
