import 'package:application/network.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'network_repository.dart';

part 'rpc_endpoints.g.dart';

@riverpod
Stream<Map<Cluster, RpcEndpoint>> rpcEndpoints(Ref ref) {
  return ref.watch(networkRepositoryProvider).watchEndpoints();
}
