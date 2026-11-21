import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:bs58/bs58.dart';

import '../account_slot_subscription.dart';
import '../json_rpc_client.dart';
import '../json_rpc_watch.dart';
import '../json_rpc_web_socket_client.dart';
import 'get_balance.dart';
import 'json_rpc_sol_balance_reader_config.dart';

class JsonRpcSolBalanceReader implements SolBalanceReader {
  const JsonRpcSolBalanceReader({
    required this.client,
    required this.webSocketClient,
    this.config = const JsonRpcSolBalanceReaderConfig(),
  });

  final JsonRpcClient client;
  final JsonRpcWebSocketClient webSocketClient;
  final JsonRpcSolBalanceReaderConfig config;

  @override
  Stream<Lamports> watch(AccountAddress owner) {
    final address = base58.encode(owner.bytes);
    const commitment = 'confirmed';
    final events = webSocketClient.subscribe({
      address: AccountSlotSubscription.account(address, commitment: commitment),
    });
    var slot = 0;
    return JsonRpcWatch<Lamports>(
      refreshInterval: config.refreshInterval,
    ).watch(
      events: events,
      onNotification: (_, next) {
        if (next > slot) slot = next;
      },
      read: ({required refreshAll}) async {
        try {
          final response = await client.call(
            GetBalance(address, commitment: commitment, minContextSlot: slot),
          );
          return response.result;
        } on Exception {
          throw const SolBalanceReadFailed();
        }
      },
    );
  }
}
