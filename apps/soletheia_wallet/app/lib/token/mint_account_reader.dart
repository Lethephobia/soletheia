import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/json_rpc_client.dart';
import '../network/json_rpc_web_socket_client.dart';

part 'mint_account_reader.g.dart';

@riverpod
MintAccountReader mintAccountReader(Ref ref, RpcEndpoint endpoint) {
  return JsonRpcMintAccountReader(
    client: ref.watch(jsonRpcClientProvider(endpoint)),
    webSocketClient: ref.watch(jsonRpcWebSocketClientProvider(endpoint)),
  );
}
