import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../account/account_network_query.dart';
import '../token/no_retry.dart';
import 'transaction_history_reader.dart';

part 'latest_transaction_history.g.dart';

@Riverpod(retry: noRetry)
Stream<TransactionHistoryWindow> latestTransactionHistory(
  Ref ref,
  AccountNetworkQuery query,
) {
  final reader = ref.watch(transactionHistoryReaderProvider(query.endpoint));
  return reader.watchByAddress(
    query.address,
    window: const TransactionHistoryWindowRequest.latest(),
  );
}
