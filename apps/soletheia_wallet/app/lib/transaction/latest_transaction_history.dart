import 'package:application/account.dart';
import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import '../wallet_account/current_wallet_account_network_query.dart';
import '../wallet_account/wallet_account_network_query.dart';
import 'transaction_history_reader.dart';

part 'latest_transaction_history.g.dart';

@Riverpod(retry: noRetry)
Stream<TransactionHistoryWindow> latestTransactionHistory(
  Ref ref,
  WalletAccountNetworkQuery query,
  AccountAddress address,
) {
  final current = ref
      .watch(currentWalletAccountNetworkQueryProvider)
      .requireValue;
  if (current != query) {
    return const Stream.empty();
  }
  final reader = ref.watch(transactionHistoryReaderProvider);
  return watchWithRetry(() {
    return reader.watchByAddress(
      address,
      window: const TransactionHistoryWindowRequest.latest(),
    );
  });
}
