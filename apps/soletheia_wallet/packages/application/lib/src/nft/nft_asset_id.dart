import 'package:freezed_annotation/freezed_annotation.dart';

import '../account/account_address.dart';

part 'nft_asset_id.freezed.dart';

@Freezed(copyWith: false)
sealed class NftAssetId with _$NftAssetId {
  const factory NftAssetId(AccountAddress value) = _NftAssetId;
}
