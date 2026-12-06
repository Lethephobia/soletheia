import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import '../wallet_account/wallet_account_network_query.dart';
import 'sol_balance_reader.dart';

part 'sol_balance.g.dart';

@Riverpod(retry: noRetry)
Stream<Lamports> solBalance(Ref ref, WalletAccountNetworkQuery query) {
  final reader = ref.watch(solBalanceReaderProvider(query.endpoint));
  return watchWithRetry(() => reader.watch(query.address));
}
