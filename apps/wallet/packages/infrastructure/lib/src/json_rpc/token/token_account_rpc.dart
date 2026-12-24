import 'dart:collection';

import 'package:application/account.dart';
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

  final _accounts = SplayTreeMap<String, TokenAccount>();
  late final _decoders = {
    for (final program in TokenProgram.values)
      program.address: TokenAccountDecoder(program, addressDeriver),
  };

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
    final decoder = _decoders[program.address]!;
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
    required Set<AccountAddress>? changed,
    required bool Function() isCancelled,
  }) async {
    if (changed == null) {
      final responses = await Future.wait([
        for (final program in TokenProgram.values)
          _readProgram(program, slot, isCancelled),
      ]);
      _accounts.clear();
      for (final response in responses) {
        if (response.slot > slot) slot = response.slot;
        for (final account in response.accounts) {
          final key = account.address.value.toBase58();
          if (_accounts.containsKey(key)) throw const JsonRpcInvalidResponse();
          _accounts[key] = account;
        }
      }
    } else {
      final changes = await client.accounts.read(
        changed.map((address) => address.toBase58()),
        minContextSlot: slot,
        commitment: commitment,
        isCancelled: isCancelled,
      );
      slot = changes.slot;
      for (final address in changed) {
        final key = address.toBase58();
        final raw = changes.accounts[key];
        final account = raw == null
            ? null
            : await _decoders[raw.owner]?.read(raw);
        if (account == null || account.owner.toBase58() != owner) {
          _accounts.remove(key);
        } else {
          _accounts[key] = account;
        }
      }
    }
    return (slot: slot, accounts: _accounts.values.toList());
  }
}
