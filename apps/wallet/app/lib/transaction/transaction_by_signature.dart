import 'package:application/network.dart';
import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import '../wallet_account/current_wallet_account_network_query.dart';
import '../wallet_account/wallet_account_network_query.dart';
import 'transaction_reader.dart';

part 'transaction_by_signature.g.dart';

@Riverpod(retry: noRetry)
Stream<Transaction?> transactionBySignature(
  Ref ref,
  WalletAccountNetworkQuery query,
  TransactionSignature signature,
  // Reopen the detail only if a fork changes the execution slot.
  Slot? slot,
) {
  final current = ref
      .watch(currentWalletAccountNetworkQueryProvider)
      .requireValue;
  if (current != query) {
    return const Stream.empty();
  }
  final reader = ref.watch(transactionReaderProvider);
  return watchWithRetry(() => reader.watchBySignature(signature));
}
