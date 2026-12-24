import 'package:application/token.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/json_rpc_client.dart';
import '../network/json_rpc_web_socket_client.dart';

part 'sol_balance_reader.g.dart';

@riverpod
SolBalanceReader solBalanceReader(Ref ref) {
  return JsonRpcSolBalanceReader(
    client: ref.watch(jsonRpcClientProvider),
    webSocketClient: ref.watch(jsonRpcWebSocketClientProvider),
  );
}
