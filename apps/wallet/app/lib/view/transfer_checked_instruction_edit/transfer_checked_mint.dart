import 'package:application/nft.dart';
import 'package:application/token.dart';

/// Original SPL NFTs can have a verified source without a full mint account.
typedef TransferCheckedMint = ({
  MintAccountAddress address,
  TokenProgram program,
  TokenDecimals decimals,
  List<TokenAccount> accounts,
  TokenDisplayInfo info,
  Nft? nft,
});
