import 'package:application/account.dart';
import 'package:application/nft.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account/account.dart';
import '../../nft/nft_transfer_resolver.dart';
import '../../token/token_metadata_view_model.dart';
import '../../wallet_account.dart';
import '../token_list/nft_list_view_model.dart';

part 'nft_detail_view_model.g.dart';

@riverpod
({
  Nft? nft,
  AccountPayload? account,
  NftTransferResolution? transfer,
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
  if (nft == null) {
    return (
      nft: null,
      account: null,
      transfer: null,
      isLoading: assets == null,
      isRefreshing: state.hasError && assets != null,
    );
  }

  // Reuse the mint from the owner stream. Compressed leaves have no account.
  final AccountPayload? account;
  switch (nft.standard) {
    case Token2022NftStandard(:final mintAccount) ||
        TokenMetadataNftStandard(mintAccount: final mintAccount?):
      account = mintAccount;
    case TokenMetadataNftStandard():
      final snapshot = ref.watch(accountProvider(assetId)).value;
      account = switch (snapshot) {
        DataAccountVariant(value: MintAccountVariant(:final value)) => value,
        _ => null,
      };
    case CoreNftStandard():
      final snapshot = ref.watch(accountProvider(assetId)).value;
      account = switch (snapshot) {
        DataAccountVariant(value: MplCoreAssetAccountVariant(:final value)) =>
          value,
        _ => null,
      };
    case BubblegumNftStandard():
      account = null;
  }
  final (name, symbol, accountUri) = switch (account) {
    MplCoreAssetAccount(:final name, :final uri) => (name, null, uri),
    MintAccount(metadata: final metadata?) => (
      metadata.name,
      metadata.symbol,
      metadata.uri,
    ),
    _ => (null, null, null),
  };
  final uri = nft.uri ?? accountUri;
  final metadata = uri == null
      ? null
      : ref.watch(tokenMetadataViewModelProvider(uri)).metadata;
  final resolution = owner == null && currentAddress != null
      ? ref
            .watch(nftTransferResolverProvider)
            .resolve(nft, owner: currentAddress)
      : null;
  return (
    account: account,
    nft: nft.copyWith(
      uri: uri,
      name:
          nft.name ??
          (name != null && name.value.trim().isNotEmpty
              ? name
              : metadata?.name),
      symbol:
          nft.symbol ??
          (symbol != null && symbol.value.trim().isNotEmpty
              ? symbol
              : metadata?.symbol),
      description: nft.description ?? metadata?.description,
      image: nft.image ?? metadata?.image,
      externalUrl:
          nft.externalUrl ??
          metadata?.externalUrl ??
          metadata?.extensions?.website,
      attributes: metadata != null && metadata.attributes.isNotEmpty
          ? metadata.attributes
          : nft.attributes,
    ),
    transfer: resolution?.canSend == true ? resolution : null,
    isLoading: false,
    isRefreshing: state.hasError,
  );
}
