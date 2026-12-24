import 'package:freezed_annotation/freezed_annotation.dart';

part 'nft_collection_size.freezed.dart';

@Freezed(copyWith: false)
sealed class NftCollectionSize with _$NftCollectionSize {
  const factory NftCollectionSize(int value) = _NftCollectionSize;
}
