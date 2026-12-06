import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_spl20_amount.freezed.dart';

/// The original decimal string from an SPL-20 inscription.
@Freezed(copyWith: false)
sealed class NftSpl20Amount with _$NftSpl20Amount {
  const factory NftSpl20Amount(String value) = _NftSpl20Amount;
}
