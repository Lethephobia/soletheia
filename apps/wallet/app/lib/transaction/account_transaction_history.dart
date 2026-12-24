import 'package:application/account.dart';
import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/retry_read.dart';
import 'transaction_history_reader.dart';

part 'account_transaction_history.g.dart';

@Riverpod(retry: retryRead)
Future<TransactionHistoryWindow> accountTransactionHistory(
  Ref ref,
  AccountAddress address,
) {
  return ref
      .watch(transactionHistoryReaderProvider)
      .fetchByAddress(
        address,
        window: const TransactionHistoryWindowRequest.latest(),
      );
}
