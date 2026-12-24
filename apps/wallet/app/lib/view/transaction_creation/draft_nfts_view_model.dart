import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../wallet_account.dart';

part 'draft_nfts_view_model.g.dart';

/// NFT transfers are not part of the fungible mint selector.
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
