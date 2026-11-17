import 'package:application/network.dart';
import 'package:application/token.dart';
import 'package:http/http.dart' as http;
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'token_balance_reader.g.dart';

@riverpod
TokenBalanceReader tokenBalanceReader(Ref ref, RpcEndpoint endpoint) {
  final client = http.Client();
  ref.onDispose(client.close);
  final socketEndpoint = endpoint.value.replace(
    scheme: endpoint.value.isScheme('https') ? 'wss' : 'ws',
  );
  return JsonRpcTokenBalanceReader(
    client: JsonRpcClient(endpoint.value, client: client),
    webSocketClient: JsonRpcWebSocketClient(socketEndpoint),
  );
}
