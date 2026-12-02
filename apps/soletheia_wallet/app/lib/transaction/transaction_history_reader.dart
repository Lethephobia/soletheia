import 'package:application/network.dart';
import 'package:application/transaction.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';

part 'transaction_history_reader.g.dart';

@riverpod
TransactionHistoryReader transactionHistoryReader(
  Ref ref,
  RpcEndpoint endpoint,
) {
  return JsonRpcTransactionHistoryReader(
    client: ref.watch(jsonRpcClientProvider(endpoint)),
    webSocketClient: ref.watch(jsonRpcWebSocketClientProvider(endpoint)),
  );
}
