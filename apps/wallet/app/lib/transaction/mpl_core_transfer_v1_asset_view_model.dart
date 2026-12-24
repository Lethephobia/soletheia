import 'package:application/nft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../nft/nft_symbol_view_model.dart';
import '../view/transaction_creation/draft_core_nfts_view_model.dart';

part 'mpl_core_transfer_v1_asset_view_model.g.dart';

@riverpod
({Nft nft, String? symbol})? mplCoreTransferV1AssetViewModel(
  Ref ref,
  NftAssetId asset,
) {
  final nft = ref.watch(
    draftCoreNftsViewModelProvider.select((assets) => assets[asset]),
  );
  if (nft == null) return null;
  return (
    nft: nft,
    symbol: ref.watch(
      nftSymbolViewModelProvider(symbol: nft.symbol, uri: nft.uri),
    ),
  );
}
