import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_price.freezed.dart';

@Freezed(copyWith: false)
sealed class NftPrice with _$NftPrice {
  const factory NftPrice(num value) = _NftPrice;
}
