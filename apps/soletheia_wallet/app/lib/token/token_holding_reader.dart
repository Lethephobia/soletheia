import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:http/http.dart' as http;
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'token_holding_reader.g.dart';

@riverpod
TokenHoldingReader tokenHoldingReader(Ref ref, RpcEndpoint endpoint) {
  final client = http.Client();
  ref.onDispose(client.close);
  final socketEndpoint = endpoint.value.replace(
    scheme: endpoint.value.isScheme('https') ? 'wss' : 'ws',
  );
  final rpc = JsonRpcClient(endpoint.value, client: client);
  final socket = JsonRpcWebSocketClient(socketEndpoint);
  return DefaultTokenHoldingReader(
    JsonRpcTokenAccountReader(client: rpc, webSocketClient: socket),
    JsonRpcMintAccountReader(client: rpc, webSocketClient: socket),
  );
}
