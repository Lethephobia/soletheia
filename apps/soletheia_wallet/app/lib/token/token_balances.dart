import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../account.dart';
import '../network.dart';
import 'sol_balance.dart';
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
    return (
      cluster: cluster,
      lamports: sol.requireValue,
      tokens: holdings.requireValue,
      hasRefreshError: sol.hasError || holdings.hasError,
    );
  }

  void retry() {
    ref.invalidate(solBalanceProvider);
    ref.invalidate(tokenHoldingsProvider);
    ref.invalidateSelf();
  }
}
