import 'package:application/network.dart';
import 'package:application/transaction.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';

part 'transaction_reader.g.dart';

@riverpod
TransactionReader transactionReader(Ref ref, RpcEndpoint endpoint) {
  return JsonRpcTransactionReader(
    client: ref.watch(jsonRpcClientProvider(endpoint)),
  );
}
