import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';

import '../json_rpc_client.dart';
import '../json_rpc_web_socket_client.dart';
import 'json_rpc_token_balance_reader_config.dart';
import 'token_balance_watch.dart';

class JsonRpcTokenBalanceReader implements TokenBalanceReader {
  const JsonRpcTokenBalanceReader({
    required this.client,
    required this.webSocketClient,
    this.config = const JsonRpcTokenBalanceReaderConfig(),
  });

  final JsonRpcClient client;
  final JsonRpcWebSocketClient webSocketClient;
  final JsonRpcTokenBalanceReaderConfig config;

  @override
  Stream<TokenBalances> watch(AccountAddress owner) {
    final watch = TokenBalanceWatch(
      client,
      webSocketClient,
      base58.encode(owner.bytes),
      config,
    );
    return watch.stream;
  }
}
