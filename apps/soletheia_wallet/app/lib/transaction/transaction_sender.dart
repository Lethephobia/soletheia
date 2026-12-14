import 'package:application/transaction.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';

part 'transaction_sender.g.dart';

@riverpod
TransactionSender transactionSender(Ref ref) {
  return JsonRpcTransactionSender(
    client: ref.watch(jsonRpcClientProvider),
  );
}
