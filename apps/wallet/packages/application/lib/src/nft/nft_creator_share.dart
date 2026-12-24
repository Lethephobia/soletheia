import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_creator_share.freezed.dart';

@Freezed(copyWith: false)
sealed class NftCreatorShare with _$NftCreatorShare {
  const factory NftCreatorShare(int value) = _NftCreatorShare;
}
