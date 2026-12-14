import 'package:application/token.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/json_rpc_client.dart';
import '../network/json_rpc_web_socket_client.dart';

part 'mint_account_reader.g.dart';

@riverpod
MintAccountReader mintAccountReader(Ref ref) {
  return JsonRpcMintAccountReader(
    client: ref.watch(jsonRpcClientProvider),
    webSocketClient: ref.watch(jsonRpcWebSocketClientProvider),
  );
}
