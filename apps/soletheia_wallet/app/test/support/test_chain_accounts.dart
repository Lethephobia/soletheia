import 'dart:typed_data';

import 'package:application/application.dart';

class TestChainAccounts implements AccountReader, MintAccountReader {
  TestChainAccounts(Iterable<FungibleTokenHolding> holdings) {
    for (final holding in holdings) {
      final mint = holding.mintAccount;
      accounts[mint.address.value] = Account.mint(mint);
      for (final token in holding.accounts) {
        accounts[token.address.value] = Account.token(token);
      }
      _addProgram(mint.program.address);
      final metadata = mint.metadata;
      if (metadata == null || metadata.source.address == mint.address.value) {
        continue;
      }
      final source = metadata.source;
      _addProgram(source.owner);
      if (source.owner.toBase58() == TokenMetadataSource.metaplexProgramId) {
        accounts[source.address] = Account.metadata(
          TokenMetadataAccount(
            mint: mint.address,
            metadata: metadata,
            lamports: mint.lamports,
            data: mint.data,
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
        accounts[source.address] = Account.otherData(
          OtherDataAccount(
            address: source.address,
            owner: source.owner,
            lamports: mint.lamports,
            data: mint.data,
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
      ProgramAccount(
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
  Stream<Map<MintAccountAddress, MintAccount>> watchMany(
    Set<MintAccountAddress> mints,
  ) {
    return Stream.value({
      for (final mint in mints)
        if (accounts[mint.value] case MintAccountVariant(:final value))
          mint: value,
    });
  }
}
