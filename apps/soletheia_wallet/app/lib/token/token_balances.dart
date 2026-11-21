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
  Future<({Cluster cluster, Lamports lamports, List<TokenHolding> tokens})?>
  build() async {
    final owner = ref.watch(currentAccountAddressProvider).requireValue;
    if (owner == null) return null;
    final cluster = ref.watch(currentClusterProvider).requireValue;
    final endpoint =
        ref.watch(rpcEndpointsProvider).requireValue[cluster] ??
        cluster.defaultEndpoint;
    final (lamports, tokens) = await (
      ref.watch(solBalanceProvider(endpoint, owner).future),
      ref.watch(tokenHoldingsProvider(endpoint, owner).future),
    ).wait;
    return (cluster: cluster, lamports: lamports, tokens: tokens);
  }

  void retry() {
    ref.invalidate(solBalanceProvider);
    ref.invalidate(tokenHoldingsProvider);
    ref.invalidateSelf();
  }
}
