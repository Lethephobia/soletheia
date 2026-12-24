import 'package:application/network.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'current_cluster.dart';
import 'rpc_endpoints.dart';

part 'current_rpc_endpoint.g.dart';

@riverpod
FutureOr<RpcEndpoint> currentRpcEndpoint(Ref ref) {
  final cluster = ref.watch(currentClusterProvider).requireValue;
  final endpoints = ref.watch(rpcEndpointsProvider).requireValue;
  return endpoints[cluster] ?? cluster.defaultEndpoint;
}
