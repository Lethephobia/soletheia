import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import '../wallet_account/current_wallet_account_network_query.dart';
import '../wallet_account/wallet_account_network_query.dart';
import 'transaction_confirmation_reader.dart';

part 'transaction_confirmation_by_signature.g.dart';

@Riverpod(retry: noRetry)
Stream<TransactionConfirmation?> transactionConfirmationBySignature(
  Ref ref,
  WalletAccountNetworkQuery query,
  TransactionSignature signature,
) {
  final current = ref
      .watch(currentWalletAccountNetworkQueryProvider)
      .requireValue;
  if (current != query) {
    return const Stream.empty();
  }
  final reader = ref.watch(transactionConfirmationReaderProvider);
  return watchWithRetry(() => reader.watchBySignature(signature));
}
