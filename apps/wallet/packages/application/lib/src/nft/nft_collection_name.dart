import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_collection_name.freezed.dart';

@Freezed(copyWith: false)
sealed class NftCollectionName with _$NftCollectionName {
  const factory NftCollectionName(String value) = _NftCollectionName;
}
