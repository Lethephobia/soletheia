import 'package:application/account.dart';
import 'package:application/transaction.dart';

import '../json_rpc_client.dart';
import '../json_rpc_watch.dart';
import '../json_rpc_web_socket_client.dart';
import 'json_rpc_transaction_history_reader_config.dart';
import 'logs_subscription.dart';
import 'transaction_history_query.dart';

class JsonRpcTransactionHistoryReader implements TransactionHistoryReader {
  const JsonRpcTransactionHistoryReader({
    required this.client,
    required this.webSocketClient,
    this.config = const JsonRpcTransactionHistoryReaderConfig(),
  });

  final JsonRpcClient client;
  final JsonRpcWebSocketClient webSocketClient;
  final JsonRpcTransactionHistoryReaderConfig config;

  @override
  Future<TransactionHistoryWindow> fetchByAddress(
    AccountAddress address, {
    required TransactionHistoryWindowRequest window,
  }) {
    return TransactionHistoryQuery(client, address).read(window);
  }

  @override
  Stream<TransactionHistoryWindow> watchByAddress(
    AccountAddress address, {
    required TransactionHistoryWindowRequest window,
  }) {
    final query = TransactionHistoryQuery(client, address);
    final events = webSocketClient.subscribe({
      address: LogsSubscription(
        address,
        commitment: TransactionHistoryQuery.commitment,
      ),
    });
    TransactionHistoryWindow? previous;
    TransactionHistoryWindow? lastEmitted;
    final snapshots =
        JsonRpcWatch<TransactionHistoryWindow>(
          refreshInterval: config.refreshInterval,
        ).watch(
          events: events,
          onNotification: (_, slot) {
            final current = query.minContextSlot;
            if (current == null || current.isBefore(slot)) {
              query.minContextSlot = slot;
            }
          },
          onCancel: query.cancel,
          read: ({required refreshAll}) async {
            try {
              final snapshot = await query.read(window, previous: previous);
              previous = snapshot;
              return snapshot;
            } on TransactionHistoryReaderException {
              lastEmitted = null;
              rethrow;
            }
          },
        );
    return snapshots.where((snapshot) {
      if (lastEmitted == snapshot) return false;
      lastEmitted = snapshot;
      return true;
    });
  }
}
