import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../account.dart';
import '../../network.dart';
import '../../token.dart';

part 'token_view_model.g.dart';

@riverpod
Stream<Lamports> _solBalance(
  Ref ref,
  RpcEndpoint endpoint,
  AccountAddress owner,
) {
  return ref.watch(solBalanceReaderProvider(endpoint)).watch(owner);
}

@riverpod
Stream<List<MintBalance>> _mintBalances(
  Ref ref,
  RpcEndpoint endpoint,
  AccountAddress owner,
) {
  return ref.watch(tokenBalanceReaderProvider(endpoint)).watch(owner);
}

@riverpod
class TokenViewModel extends _$TokenViewModel {
  @override
  Future<({Lamports lamports, List<MintBalance> tokens})?> build() async {
    final owner = ref.watch(currentAccountAddressProvider).requireValue;
    if (owner == null) return null;
    final cluster = ref.watch(currentClusterProvider).requireValue;
    final endpoint =
        ref.watch(rpcEndpointsProvider).requireValue[cluster] ??
        cluster.defaultEndpoint;
    final (lamports, tokens) = await (
      ref.watch(_solBalanceProvider(endpoint, owner).future),
      ref.watch(_mintBalancesProvider(endpoint, owner).future),
    ).wait;
    return (lamports: lamports, tokens: tokens);
  }

  void retry() {
    ref.invalidate(_solBalanceProvider);
    ref.invalidate(_mintBalancesProvider);
    ref.invalidateSelf();
  }
}
