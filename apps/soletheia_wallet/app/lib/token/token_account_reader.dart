import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/json_rpc_client.dart';
import '../network/json_rpc_web_socket_client.dart';

part 'token_account_reader.g.dart';

@riverpod
TokenAccountReader tokenAccountReader(Ref ref, RpcEndpoint endpoint) {
  return JsonRpcTokenAccountReader(
    client: ref.watch(jsonRpcClientProvider(endpoint)),
    webSocketClient: ref.watch(jsonRpcWebSocketClientProvider(endpoint)),
  );
}
