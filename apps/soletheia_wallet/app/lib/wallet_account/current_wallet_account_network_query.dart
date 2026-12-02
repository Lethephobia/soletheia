import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';
import 'current_wallet_account_address.dart';
import 'wallet_account_network_query.dart';

part 'current_wallet_account_network_query.g.dart';

@riverpod
FutureOr<WalletAccountNetworkQuery?> currentWalletAccountNetworkQuery(Ref ref) {
  final address = ref.watch(currentWalletAccountAddressProvider).requireValue;
  if (address == null) return null;
  final cluster = ref.watch(currentClusterProvider).requireValue;
  final endpoint =
      ref.watch(rpcEndpointsProvider).requireValue[cluster] ??
      cluster.defaultEndpoint;
  return (address: address, cluster: cluster, endpoint: endpoint);
}
