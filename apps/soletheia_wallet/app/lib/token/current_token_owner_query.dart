import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../account.dart';
import '../network.dart';
import 'token_owner_query.dart';

part 'current_token_owner_query.g.dart';

@riverpod
FutureOr<TokenOwnerQuery?> currentTokenOwnerQuery(Ref ref) {
  final owner = ref.watch(currentAccountAddressProvider).requireValue;
  if (owner == null) return null;
  final cluster = ref.watch(currentClusterProvider).requireValue;
  final endpoint =
      ref.watch(rpcEndpointsProvider).requireValue[cluster] ??
      cluster.defaultEndpoint;
  return (owner: owner, cluster: cluster, endpoint: endpoint);
}
