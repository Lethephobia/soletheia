import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';
import 'account_network_query.dart';
import 'current_account_address.dart';

part 'current_account_network_query.g.dart';

@riverpod
FutureOr<AccountNetworkQuery?> currentAccountNetworkQuery(Ref ref) {
  final address = ref.watch(currentAccountAddressProvider).requireValue;
  if (address == null) return null;
  final cluster = ref.watch(currentClusterProvider).requireValue;
  final endpoint =
      ref.watch(rpcEndpointsProvider).requireValue[cluster] ??
      cluster.defaultEndpoint;
  return (address: address, cluster: cluster, endpoint: endpoint);
}
