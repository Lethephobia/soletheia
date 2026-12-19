import 'package:application/token.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/json_rpc_client.dart';
import '../network/json_rpc_web_socket_client.dart';
import 'associated_token_account_address_deriver.dart';

part 'token_account_reader.g.dart';

@riverpod
TokenAccountReader tokenAccountReader(Ref ref) {
  return JsonRpcTokenAccountReader(
    associatedTokenAccountAddressDeriver: ref.watch(
      associatedTokenAccountAddressDeriverProvider,
    ),
    client: ref.watch(jsonRpcClientProvider),
    webSocketClient: ref.watch(jsonRpcWebSocketClientProvider),
  );
}
