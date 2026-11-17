import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';
import 'package:solana_kit_addresses/solana_kit_addresses.dart';

import '../json_rpc_client.dart';
import 'get_token_accounts_by_owner.dart';

class TokenAccountRpc {
  TokenAccountRpc(this.client, this.owner);

  final JsonRpcClient client;
  final String owner;

  static const commitment = 'confirmed';

  static const _associatedTokenProgram = Address(
    'ATokenGPvbdGVxr1b2hvZbsiqW5xWH25efTNsLJA8knL',
  );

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
    final programBytes = base58.decode(program.programId);
    final associatedAddresses =
        <(AccountAddress, MintAccountAddress), String>{};
    final accounts = <TokenAccount>[];
    for (final data in response.result) {
      final address = associatedAddresses[(data.owner, data.mint)] ??=
          (await getProgramDerivedAddress(
            programAddress: _associatedTokenProgram,
            seeds: [data.owner.bytes, programBytes, data.mint.value.bytes],
          )).$1.value;
      accounts.add(
        TokenAccount(
          address: data.address,
          owner: data.owner,
          mint: data.mint,
          amount: data.amount,
          isAssociated: base58.encode(data.address.value.bytes) == address,
        ),
      );
    }
    return accounts;
  }

  Future<List<TokenAccount>> readTokens(int slot) async {
    final responses = await Future.wait([
      for (final program in TokenProgram.values) _readProgram(program, slot),
    ]);
    return [for (final response in responses) ...response]..sort(
      (a, b) => base58
          .encode(a.address.value.bytes)
          .compareTo(base58.encode(b.address.value.bytes)),
    );
  }
}
