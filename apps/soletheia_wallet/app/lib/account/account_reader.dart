import 'package:application/account.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';
import '../token/associated_token_account_address_deriver.dart';

part 'account_reader.g.dart';

@riverpod
AccountReader accountReader(Ref ref) {
  return JsonRpcAccountReader(
    associatedTokenAccountAddressDeriver: ref.watch(
      associatedTokenAccountAddressDeriverProvider,
    ),
    client: ref.watch(jsonRpcClientProvider),
    webSocketClient: ref.watch(jsonRpcWebSocketClientProvider),
  );
}
