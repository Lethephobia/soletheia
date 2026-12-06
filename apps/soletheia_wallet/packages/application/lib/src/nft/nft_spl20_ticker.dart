import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_spl20_ticker.freezed.dart';

@Freezed(copyWith: false)
sealed class NftSpl20Ticker with _$NftSpl20Ticker {
  const factory NftSpl20Ticker(String value) = _NftSpl20Ticker;
}
