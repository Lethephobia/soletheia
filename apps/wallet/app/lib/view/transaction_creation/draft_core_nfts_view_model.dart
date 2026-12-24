import 'package:application/nft.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../wallet_account.dart';

part 'draft_core_nfts_view_model.g.dart';

/// Keep display metadata available after the asset picker closes.
@riverpod
class DraftCoreNftsViewModel extends _$DraftCoreNftsViewModel {
  @override
  Map<NftAssetId, Nft> build() {
    ref.watch(currentWalletAccountNetworkQueryProvider);
    return const {};
  }

  void record(Nft nft) {
    state = {...state, nft.id: nft};
  }
}
