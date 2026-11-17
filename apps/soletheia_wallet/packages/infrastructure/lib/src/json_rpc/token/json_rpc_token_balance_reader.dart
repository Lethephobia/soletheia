import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';

import '../json_rpc_client.dart';
import '../json_rpc_watch.dart';
import '../json_rpc_web_socket_client.dart';
import 'balance_slot_subscription.dart';
import 'json_rpc_token_balance_reader_config.dart';
import 'token_balance_rpc.dart';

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
  Stream<List<MintBalance>> watch(AccountAddress owner) {
    final address = base58.encode(owner.bytes);
    final rpc = TokenBalanceRpc(client, address);
    final events = webSocketClient.subscribe({
      for (final program in const [
        TokenBalanceRpc.tokenProgramId,
        TokenBalanceRpc.token2022ProgramId,
      ])
        program: BalanceSlotSubscription.program(
          address,
          programId: program,
          commitment: TokenBalanceRpc.commitment,
        ),
    });
    var slot = 0;
    return JsonRpcWatch<List<MintBalance>>(
      refreshInterval: config.refreshInterval,
    ).watch(
      events: events,
      onNotification: (_, next) {
        if (next > slot) slot = next;
      },
      read: ({required refreshAll}) async {
        try {
          return await rpc.readTokens(slot);
        } on Exception {
          throw const TokenBalanceReadFailed();
        }
      },
    );
  }
}
