import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import '../token/token_account_address.dart';
import '../token/token_amount.dart';
import '../token/token_decimals.dart';
import '../token/token_symbol.dart';
import 'nft_price_info.dart';

part 'nft_token_info.freezed.dart';

@Freezed(copyWith: false)
sealed class NftTokenInfo with _$NftTokenInfo {
  const factory NftTokenInfo({
    TokenSymbol? symbol,
    TokenAmount? balance,
    TokenAmount? supply,
    TokenDecimals? decimals,
    AccountAddress? tokenProgram,
    TokenAccountAddress? associatedTokenAddress,
    AccountAddress? mintAuthority,
    AccountAddress? freezeAuthority,
    NftPriceInfo? priceInfo,
  }) = _NftTokenInfo;
}
