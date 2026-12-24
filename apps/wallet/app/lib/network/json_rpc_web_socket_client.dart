import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../json.dart';
import 'current_rpc_endpoint.dart';

part 'json_rpc_web_socket_client.g.dart';

@riverpod
JsonRpcWebSocketClient jsonRpcWebSocketClient(Ref ref) {
  final uri = ref.watch(currentRpcEndpointProvider).requireValue.value;
  return JsonRpcWebSocketClient(
    uri.replace(scheme: uri.isScheme('https') ? 'wss' : 'ws'),
    deserializer: ref.watch(jsonDeserializerProvider),
  );
}
