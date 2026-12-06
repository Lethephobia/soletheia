import 'package:freezed_annotation/freezed_annotation.dart';

import 'nft_compression_flags.dart';
import 'nft_compression_sequence.dart';
import 'nft_hash.dart';

part 'nft_compression.freezed.dart';

@Freezed(copyWith: false)
sealed class NftCompression with _$NftCompression {
  const factory NftCompression({
    bool? eligible,
    bool? compressed,
    NftHash? dataHash,
    NftHash? creatorHash,
    NftHash? collectionHash,
    NftHash? assetDataHash,
    NftCompressionFlags? flags,
    NftHash? assetHash,
    NftCompressionSequence? seq,
  }) = _NftCompression;
}
