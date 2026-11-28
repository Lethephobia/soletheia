import 'package:application/network.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../network.dart';

part 'rpc_endpoints_view_model.g.dart';

@riverpod
AsyncValue<List<({Cluster cluster, RpcEndpoint endpoint})>>
rpcEndpointsViewModel(Ref ref) {
  return ref.watch(rpcEndpointsProvider).whenData((endpoints) {
    return [
      for (final cluster in Cluster.values)
        (cluster: cluster, endpoint: endpoints[cluster]!),
    ];
  });
}
