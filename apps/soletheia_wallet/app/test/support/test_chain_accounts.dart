import 'dart:typed_data';

import 'package:application/application.dart';

import 'test_mint_account_reader.dart';
import 'watch_test_accounts.dart';

class TestChainAccounts implements AccountReader {
  TestChainAccounts(Iterable<FungibleTokenHolding> holdings) {
    for (final holding in holdings) {
      final mint = holding.mintAccount;
      accounts[mint.address.value] = Account.data(DataAccount.mint(mint));
      for (final token in holding.accounts) {
        accounts[token.address.value] = Account.data(DataAccount.token(token));
      }
      _addProgram(mint.program.address);
      final metadata = mint.metadata;
      if (metadata == null || metadata.source.address == mint.address.value) {
        continue;
      }
      final source = metadata.source;
      _addProgram(source.owner);
      if (source.owner.toBase58() == TokenMetadataSource.metaplexProgramId) {
        accounts[source.address] = Account.data(
          DataAccount.metadata(
            TokenMetadataAccount(
              mint: mint.address,
              metadata: metadata,
              lamports: mint.lamports,
              data: mint.data,
            ),
          ),
        );
      } else {
        emittedMetadata[source.address] = TokenMetadataAccount(
          mint: mint.address,
          metadata: metadata.copyWith(
            source: TokenMetadataSource.emit(
              address: source.address,
              owner: source.owner,
            ),
          ),
          lamports: mint.lamports,
          data: mint.data,
        );
        accounts[source.address] = Account.data(
          DataAccount.other(
            OtherDataAccount(
              address: source.address,
              owner: source.owner,
              lamports: mint.lamports,
              data: mint.data,
            ),
          ),
        );
      }
    }
  }

  final accounts = <AccountAddress, Account>{};

  final emittedMetadata = <AccountAddress, TokenMetadataAccount>{};
  final metadataReads = <AccountAddress>[];

  @override
  Future<TokenMetadataAccount?> readExternalMetadata(
    OtherDataAccount account,
  ) async {
    metadataReads.add(account.address);
    return emittedMetadata[account.address];
  }

  void _addProgram(AccountAddress address) {
    accounts[address] = Account.program(
      ProgramAccount.deployed(
        address: address,
        owner: AccountAddress(Uint8List(32)..last = 250),
        lamports: Lamports(BigInt.one),
        data: AccountData(Uint8List(0)),
      ),
    );
  }

  @override
  Stream<Account?> watchByAddress(AccountAddress address) {
    return Stream.value(accounts[address]);
  }

  @override
  Stream<Map<AccountAddress, Account?>> watchMany(
    Set<AccountAddress> addresses,
  ) => watchTestAccounts(addresses, watchByAddress);

  late final mintReader = TestMintAccountReader(_watchMints);

  Stream<Map<MintAccountAddress, MintAccount>> _watchMints(
    Set<MintAccountAddress> mints,
  ) {
    return Stream.value({
      for (final mint in mints)
        if (accounts[mint.value] case DataAccountVariant(
          value: MintAccountVariant(:final value),
        ))
          mint: value,
    });
  }
}
