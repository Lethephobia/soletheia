import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/retry_read.dart';
import '../wallet_account/current_wallet_account_network_query.dart';
import '../wallet_account/wallet_account_network_query.dart';
import 'transaction_reader.dart';

part 'transaction_by_signature.g.dart';

@Riverpod(retry: retryRead)
Future<Transaction?> transactionBySignature(
  Ref ref,
  WalletAccountNetworkQuery query,
  TransactionSignature signature,
) {
  final current = ref
      .watch(currentWalletAccountNetworkQueryProvider)
      .requireValue;
  if (current != query) {
    return Future.value(null);
  }
  return ref.watch(transactionReaderProvider).fetchBySignature(signature);
}
