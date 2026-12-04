import 'package:application/network.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'json_rpc_client.dart';
import 'json_rpc_web_socket_client.dart';

part 'cluster_progress_reader.g.dart';

@riverpod
ClusterProgressReader clusterProgressReader(Ref ref, RpcEndpoint endpoint) {
  return JsonRpcClusterProgressReader(
    client: ref.watch(jsonRpcClientProvider(endpoint)),
    webSocketClient: ref.watch(jsonRpcWebSocketClientProvider(endpoint)),
  );
}
