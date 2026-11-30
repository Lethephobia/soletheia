import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account.dart';
import '../../network.dart';
import '../../token/sol_balance.dart';
import '../../token/token_display_info_query.dart';
import '../../token/token_display_infos.dart';
import '../../token/fungible_token_holdings.dart';
import 'token_list_view_state.dart';

part 'token_list_view_model.g.dart';

@riverpod
class TokenListViewModel extends _$TokenListViewModel {
  @override
  FutureOr<TokenListViewState?> build() {
    final owner = ref.watch(currentAccountAddressProvider).requireValue;
    if (owner == null) return null;
    final cluster = ref.watch(currentClusterProvider).requireValue;
    final endpoint =
        ref.watch(rpcEndpointsProvider).requireValue[cluster] ??
        cluster.defaultEndpoint;
    final query = (owner: owner, cluster: cluster, endpoint: endpoint);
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
                  TokenDisplayInfoQuery(cluster, mints),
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
