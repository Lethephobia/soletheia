import 'package:application/network.dart';
import 'package:application/program.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';

part 'program_account_reader.g.dart';

@riverpod
ProgramAccountReader programAccountReader(Ref ref, RpcEndpoint endpoint) {
  return JsonRpcProgramAccountReader(
    client: ref.watch(jsonRpcClientProvider(endpoint)),
    webSocketClient: ref.watch(jsonRpcWebSocketClientProvider(endpoint)),
  );
}
