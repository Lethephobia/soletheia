import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../wallet_account.dart';

part 'draft_nfts_view_model.g.dart';

/// Keep NFT source and display data available for editing and review.
@riverpod
class DraftNftsViewModel extends _$DraftNftsViewModel {
  @override
  Map<MintAccountAddress, ({TokenAccount source, TokenDisplayInfo info})>
  build() {
    ref.watch(currentWalletAccountNetworkQueryProvider);
    return const {};
  }

  void record(TokenAccount source, TokenDisplayInfo info) {
    state = {...state, source.mint: (source: source, info: info)};
  }
}
