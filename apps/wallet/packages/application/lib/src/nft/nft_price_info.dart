import 'package:freezed_annotation/freezed_annotation.dart';

import 'nft_price.dart';
import 'nft_price_currency.dart';

part 'nft_price_info.freezed.dart';

@Freezed(copyWith: false)
sealed class NftPriceInfo with _$NftPriceInfo {
  const factory NftPriceInfo({
    NftPrice? pricePerToken,
    NftPrice? totalPrice,
    NftPriceCurrency? currency,
  }) = _NftPriceInfo;
}
