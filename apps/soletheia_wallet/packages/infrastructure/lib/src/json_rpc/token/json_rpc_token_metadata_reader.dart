import 'package:application/token.dart';

import '../json_rpc_client.dart';
import '../json_rpc_web_socket_client.dart';
import 'json_rpc_token_metadata_reader_config.dart';
import 'token_metadata_watch.dart';

class JsonRpcTokenMetadataReader implements TokenMetadataReader {
  const JsonRpcTokenMetadataReader({
    required this.client,
    required this.webSocketClient,
    this.config = const JsonRpcTokenMetadataReaderConfig(),
  });

  final JsonRpcClient client;
  final JsonRpcWebSocketClient webSocketClient;
  final JsonRpcTokenMetadataReaderConfig config;

  @override
  Stream<Map<MintAccountAddress, TokenMetadata>> watch(
    Set<MintAccountAddress> mints,
  ) {
    if (mints.isEmpty) return Stream.value(const {});
    return TokenMetadataWatch(
      client,
      webSocketClient,
      config,
      Set.unmodifiable(mints),
    ).stream;
  }
}
