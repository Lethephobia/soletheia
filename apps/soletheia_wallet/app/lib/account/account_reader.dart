import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';

part 'account_reader.g.dart';

@riverpod
AccountReader accountReader(Ref ref, RpcEndpoint endpoint) {
  return JsonRpcAccountReader(
    client: ref.watch(jsonRpcClientProvider(endpoint)),
    webSocketClient: ref.watch(jsonRpcWebSocketClientProvider(endpoint)),
  );
}
