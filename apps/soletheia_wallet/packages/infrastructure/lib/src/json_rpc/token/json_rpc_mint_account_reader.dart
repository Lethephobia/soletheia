import 'package:application/token.dart';

import '../json_rpc_client.dart';
import '../json_rpc_web_socket_client.dart';
import 'json_rpc_mint_account_reader_config.dart';
import 'mint_account_watch.dart';

class JsonRpcMintAccountReader implements MintAccountReader {
  const JsonRpcMintAccountReader({
    required this.client,
    required this.webSocketClient,
    this.config = const JsonRpcMintAccountReaderConfig(),
  });

  final JsonRpcClient client;
  final JsonRpcWebSocketClient webSocketClient;
  final JsonRpcMintAccountReaderConfig config;

  @override
  Stream<Map<MintAccountAddress, MintAccount>> watchMany(
    Set<MintAccountAddress> mints,
  ) {
    if (mints.isEmpty) return Stream.value(const {});
    return MintAccountWatch(
      client,
      webSocketClient,
      config,
      Set.unmodifiable(mints),
    ).stream;
  }
}
