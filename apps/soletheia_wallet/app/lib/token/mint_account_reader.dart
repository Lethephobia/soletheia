import 'package:application/token.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../account/metadata_address_deriver.dart';
import '../network/json_rpc_client.dart';
import '../network/json_rpc_web_socket_client.dart';

part 'mint_account_reader.g.dart';

@riverpod
MintAccountReader mintAccountReader(Ref ref) {
  return JsonRpcMintAccountReader(
    metadataAddressDeriver: ref.watch(metadataAddressDeriverProvider),
    client: ref.watch(jsonRpcClientProvider),
    webSocketClient: ref.watch(jsonRpcWebSocketClientProvider),
  );
}
