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

  Future<({int slot, List<TokenAccount> accounts})> _readProgram(
    TokenProgram program,
    int slot,
    bool Function() isCancelled,
  ) async {
    final response = await client.call(
      GetTokenAccountsByOwner(
        owner,
        program: program,
        commitment: commitment,
        minContextSlot: slot,
      ),
      isCancelled: isCancelled,
    );
    final decoder = TokenAccountDecoder(program, addressDeriver);
    final accounts = <TokenAccount>[];
    for (final raw in response.result.accounts) {
      final account = await decoder.read(raw);
      if (account == null || account.owner.toBase58() != owner) {
        throw const JsonRpcInvalidResponse();
      }
      accounts.add(account);
    }
    return (slot: response.result.slot, accounts: accounts);
  }

  Future<({int slot, List<TokenAccount> accounts})> readTokens(
    int slot, {
    required bool Function() isCancelled,
  }) async {
    final responses = await Future.wait([
      for (final program in TokenProgram.values)
        _readProgram(program, slot, isCancelled),
    ]);
    final seen = <TokenAccountAddress>{};
    final accounts = <TokenAccount>[];
    for (final response in responses) {
      if (response.slot > slot) slot = response.slot;
      for (final account in response.accounts) {
        if (!seen.add(account.address)) throw const JsonRpcInvalidResponse();
        accounts.add(account);
      }
    }
    accounts.sort(
      (a, b) =>
          a.address.value.toBase58().compareTo(b.address.value.toBase58()),
    );
    return (slot: slot, accounts: accounts);
  }
}
