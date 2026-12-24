import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../nft/nft_transfer_resolver.dart';
import '../../token/token_metadata_view_model.dart';
import '../../wallet_account.dart';
import '../token_list/nft_list_view_model.dart';

part 'nft_detail_view_model.g.dart';

@riverpod
({
  Nft? nft,
  NftTransferCheckedResolution? transfer,
  bool isLoading,
  bool isRefreshing,
})
nftDetailViewModel(
  Ref ref,
  String assetId, {
  AccountAddress? owner,
}) {
  final currentAddress = ref
      .watch(currentWalletAccountAddressProvider)
      .asData
      ?.value;
  final state = ref.watch(nftListViewModelProvider(owner: owner));
  final assets = state.value;
  final nft = assets
      ?.where((asset) => asset.id.value.toBase58() == assetId)
      .firstOrNull;
  final uri = nft?.uri;
  final metadata = uri == null
      ? null
      : ref.watch(tokenMetadataViewModelProvider(uri)).metadata;
  final resolution = owner == null && currentAddress != null && nft != null
      ? ref
            .watch(nftTransferResolverProvider)
            .resolve(nft, owner: currentAddress)
      : null;
  return (
    nft: metadata == null || nft == null
        ? nft
        : nft.copyWith(
            name: nft.name ?? metadata.name,
            symbol: nft.symbol ?? metadata.symbol,
            description: nft.description ?? metadata.description,
            image: nft.image ?? metadata.image,
            externalUrl:
                nft.externalUrl ??
                metadata.externalUrl ??
                metadata.extensions?.website,
            attributes: metadata.attributes.isNotEmpty
                ? metadata.attributes
                : nft.attributes,
          ),
    transfer: resolution is NftTransferCheckedResolution ? resolution : null,
    isLoading: assets == null,
    isRefreshing: state.hasError && assets != null,
  );
}
