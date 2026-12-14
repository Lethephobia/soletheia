import 'package:application/account.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';

part 'account_reader.g.dart';

@riverpod
AccountReader accountReader(Ref ref) {
  return JsonRpcAccountReader(
    client: ref.watch(jsonRpcClientProvider),
    webSocketClient: ref.watch(jsonRpcWebSocketClientProvider),
  );
}
