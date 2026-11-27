import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../account.dart';
import '../network.dart';
import 'sol_balance.dart';
import 'token_display_info_query.dart';
import 'token_display_infos.dart';
import 'token_holdings.dart';

part 'token_balances.g.dart';

@riverpod
class TokenBalances extends _$TokenBalances {
  @override
  FutureOr<
    ({
      Cluster cluster,
      Lamports lamports,
      List<TokenHolding> tokens,
      Map<MintAccountAddress, TokenDisplayInfo> displayInfos,
      bool hasRefreshError,
    })?
  >
  build() {
    final owner = ref.watch(currentAccountAddressProvider).requireValue;
    if (owner == null) return null;
    final cluster = ref.watch(currentClusterProvider).requireValue;
    final endpoint =
        ref.watch(rpcEndpointsProvider).requireValue[cluster] ??
        cluster.defaultEndpoint;
    final query = (owner: owner, cluster: cluster, endpoint: endpoint);
    final sol = ref.watch(solBalanceProvider(query));
    final holdings = ref.watch(tokenHoldingsProvider(query));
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
    return (
      cluster: cluster,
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
    ref.invalidate(tokenHoldingsProvider);
    ref.invalidateSelf();
  }
}
