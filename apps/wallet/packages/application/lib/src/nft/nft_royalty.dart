import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';
import 'nft_royalty_basis_points.dart';
import 'nft_royalty_model.dart';
import 'nft_royalty_percent.dart';

part 'nft_royalty.freezed.dart';

@Freezed(copyWith: false)
sealed class NftRoyalty with _$NftRoyalty {
  const factory NftRoyalty({
    NftRoyaltyModel? royaltyModel,
    AccountAddress? target,
    NftRoyaltyPercent? percent,
    NftRoyaltyBasisPoints? basisPoints,
    NftRoyaltyBasisPoints? basisPointsRaw,
    bool? inherited,
    bool? primarySaleHappened,
    bool? locked,
  }) = _NftRoyalty;
}
