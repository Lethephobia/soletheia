import 'package:application/transaction.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';

part 'transaction_confirmation_reader.g.dart';

@riverpod
TransactionConfirmationReader transactionConfirmationReader(Ref ref) {
  return JsonRpcTransactionConfirmationReader(
    client: ref.watch(jsonRpcClientProvider),
    webSocketClient: ref.watch(jsonRpcWebSocketClientProvider),
  );
}
