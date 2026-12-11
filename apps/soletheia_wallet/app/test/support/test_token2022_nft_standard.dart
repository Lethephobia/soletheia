import 'dart:typed_data';

import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';

NftStandard testToken2022NftStandard({
  required AccountAddress mint,
  required AccountAddress owner,
}) {
  final address = MintAccountAddress(mint);
  return NftStandard.token2022(
    mintAccount: MintAccount(
      address: address,
      lamports: Lamports(BigInt.zero),
      data: AccountData(Uint8List(0)),
      program: TokenProgram.token2022,
      decimals: TokenDecimals(0),
      supply: TokenAmount(BigInt.one),
      extensions: const [MintExtension.known(MintExtensionType.tokenMetadata)],
    ),
    tokenAccount: TokenAccount(
      address: TokenAccountAddress(AccountAddress(Uint8List(32)..last = 10)),
      lamports: Lamports(BigInt.zero),
      data: AccountData(Uint8List(0)),
      owner: owner,
      program: TokenProgram.token2022,
      mint: address,
      amount: TokenAmount(BigInt.one),
      delegatedAmount: TokenAmount(BigInt.zero),
      isAssociated: false,
    ),
  );
}
