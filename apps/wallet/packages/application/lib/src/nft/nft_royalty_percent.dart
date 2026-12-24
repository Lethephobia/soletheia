import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_royalty_percent.freezed.dart';

/// The rate exactly as reported in the DAS royalty percent field.
@Freezed(copyWith: false)
sealed class NftRoyaltyPercent with _$NftRoyaltyPercent {
  const factory NftRoyaltyPercent(num value) = _NftRoyaltyPercent;
}
