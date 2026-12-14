import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/current_cluster.dart';
import '../network/current_rpc_endpoint.dart';
import 'token_display_info_query.dart';
import 'token_display_info_resolver.dart';

part 'token_display_infos.g.dart';

@riverpod
FutureOr<Map<MintAccountAddress, TokenDisplayInfo>> tokenDisplayInfos(
  Ref ref,
  TokenDisplayInfoQuery query,
) {
  if (ref.watch(currentClusterProvider).requireValue != query.cluster) {
    return const {};
  }
  ref.watch(currentRpcEndpointProvider).requireValue;
  return ref
      .watch(tokenDisplayInfoResolverProvider)
      .resolveMany(query.cluster, query.mints);
}
