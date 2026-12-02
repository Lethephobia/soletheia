import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../token/fungible_token_holdings.dart';
import '../../token/sol_balance.dart';
import '../../token/token_display_info_query.dart';
import '../../token/token_display_infos.dart';
import '../../wallet_account/current_wallet_account_network_query.dart';
import 'token_list_view_state.dart';

part 'token_list_view_model.g.dart';

@riverpod
class TokenListViewModel extends _$TokenListViewModel {
  @override
  FutureOr<TokenListViewState?> build() {
    final query = ref
        .watch(currentWalletAccountNetworkQueryProvider)
        .requireValue;
    if (query == null) return null;
    final sol = ref.watch(solBalanceProvider(query));
    final holdings = ref.watch(fungibleTokenHoldingsProvider(query));
    final lamports = sol.requireValue;
    final tokens = holdings.requireValue;
    final mints = {for (final token in tokens) token.mintAccount};
    final infos = mints.isEmpty
        ? const <MintAccountAddress, TokenDisplayInfo>{}
        : ref
              .watch(
                tokenDisplayInfosProvider(
                  TokenDisplayInfoQuery(query.cluster, mints),
                ),
              )
              .value;
    return TokenListViewState(
      lamports: lamports,
      tokens: tokens,
      displayInfos:
          infos ??
          {
            for (final mint in mints)
              mint.address: TokenDisplayInfo(
                name: mint.metadata?.name,
                symbol: mint.metadata?.symbol,
              ),
          },
      hasRefreshError: sol.hasError || holdings.hasError,
    );
  }

  void retry() {
    ref.invalidate(solBalanceProvider);
    ref.invalidate(fungibleTokenHoldingsProvider);
    ref.invalidateSelf();
  }
}
