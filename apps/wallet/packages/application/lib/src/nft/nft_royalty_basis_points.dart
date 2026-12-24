import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_royalty_basis_points.freezed.dart';

@Freezed(copyWith: false)
sealed class NftRoyaltyBasisPoints with _$NftRoyaltyBasisPoints {
  const factory NftRoyaltyBasisPoints(int value) = _NftRoyaltyBasisPoints;
}
