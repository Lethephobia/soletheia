import 'package:application/nft.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../token/token_metadata_view_model.dart';
import '../token_list/nft_list_view_model.dart';

part 'nft_detail_view_model.g.dart';

@riverpod
({Nft? nft, bool isLoading, bool isRefreshing}) nftDetailViewModel(
  Ref ref,
  String assetId,
) {
  final state = ref.watch(nftListViewModelProvider);
  final assets = state.value;
  final nft = assets
      ?.where((asset) => asset.id.value.toBase58() == assetId)
      .firstOrNull;
  final uri = nft?.uri;
  final metadata = uri == null
      ? null
      : ref.watch(tokenMetadataViewModelProvider(uri)).metadata;
  return (
    nft: metadata == null || nft == null
        ? nft
        : nft.copyWith(
            name: nft.name ?? metadata.name,
            symbol: nft.symbol ?? metadata.symbol,
            description: nft.description ?? metadata.description,
            image: nft.image ?? metadata.image,
          ),
    isLoading: assets == null,
    isRefreshing: state.hasError && assets != null,
  );
}
