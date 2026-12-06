import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_leaf_id.freezed.dart';

@Freezed(copyWith: false)
sealed class NftLeafId with _$NftLeafId {
  const factory NftLeafId(int value) = _NftLeafId;
}
