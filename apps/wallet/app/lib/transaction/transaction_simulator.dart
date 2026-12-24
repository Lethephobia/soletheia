import 'package:application/transaction.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';

part 'transaction_simulator.g.dart';

@riverpod
TransactionSimulator transactionSimulator(Ref ref) {
  return JsonRpcTransactionSimulator(
    client: ref.watch(jsonRpcClientProvider),
  );
}
