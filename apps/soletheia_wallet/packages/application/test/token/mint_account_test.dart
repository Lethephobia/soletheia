import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final address = AccountAddress(Uint8List(32));
  final mint = MintAccount(
    lamports: Lamports(BigInt.zero),
    data: AccountData(Uint8List(0)),
    address: MintAccountAddress(address),
    program: TokenProgram.token2022,
    decimals: TokenDecimals(0),
    supply: TokenAmount(BigInt.one),
    extensions: const [MintExtension.known(MintExtensionType.tokenMetadata)],
  );

  test(
    'identifies native NFTs only when all Token-2022 mint conditions hold',
    () {
      expect(mint.isToken2022Nft, isTrue);
      expect(mint.isNonFungible, isTrue);
      for (final candidate in [
        mint.copyWith(program: TokenProgram.original),
        mint.copyWith(decimals: TokenDecimals(1)),
        mint.copyWith(supply: TokenAmount(BigInt.zero)),
        mint.copyWith(supply: TokenAmount(BigInt.two)),
        mint.copyWith(mintAuthority: address),
        mint.copyWith(extensions: const []),
      ]) {
        expect(candidate.isNonFungible, isFalse);
      }
    },
  );

  test(
    'recognizes Metaplex NFTs independently of the Token-2022 heuristic',
    () {
      final metaplex = mint.copyWith(
        program: TokenProgram.original,
        isMetaplexNft: true,
      );
      expect(metaplex.isToken2022Nft, isFalse);
      expect(metaplex.isNonFungible, isTrue);
    },
  );
}
