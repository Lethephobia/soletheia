import 'package:application/transaction.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/retry_read.dart';
import '../wallet_account/wallet_account_network_query.dart';
import 'transaction_reader.dart';

part 'transaction_by_signature.g.dart';

@Riverpod(retry: retryRead)
Future<Transaction?> transactionBySignature(
  Ref ref,
  WalletAccountNetworkQuery query,
  TransactionSignature signature,
) {
  return ref
      .watch(transactionReaderProvider(query.endpoint))
      .fetchBySignature(signature);
}
