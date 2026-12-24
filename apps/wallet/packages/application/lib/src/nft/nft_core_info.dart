import 'package:freezed_annotation/freezed_annotation.dart';

import 'nft_collection_size.dart';
import 'nft_plugins_json_version.dart';

part 'nft_core_info.freezed.dart';

@Freezed(copyWith: false)
sealed class NftCoreInfo with _$NftCoreInfo {
  const factory NftCoreInfo({
    NftCollectionSize? numMinted,
    NftCollectionSize? currentSize,
    NftPluginsJsonVersion? pluginsJsonVersion,
  }) = _NftCoreInfo;
}
