import 'package:application/network.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'json_rpc_web_socket_client.g.dart';

@riverpod
JsonRpcWebSocketClient jsonRpcWebSocketClient(Ref ref, RpcEndpoint endpoint) {
  final uri = endpoint.value;
  return JsonRpcWebSocketClient(
    uri.replace(scheme: uri.isScheme('https') ? 'wss' : 'ws'),
  );
}
