import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_price_currency.freezed.dart';

@Freezed(copyWith: false)
sealed class NftPriceCurrency with _$NftPriceCurrency {
  const factory NftPriceCurrency(String value) = _NftPriceCurrency;
}
