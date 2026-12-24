import 'package:application/network.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import 'network_repository.dart';

part 'rpc_endpoints.g.dart';

@Riverpod(retry: noRetry)
Stream<Map<Cluster, RpcEndpoint>> rpcEndpoints(Ref ref) {
  final repository = ref.watch(networkRepositoryProvider);
  return watchWithRetry(repository.watchEndpoints);
}
