import 'package:application/account.dart';
import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import '../wallet_account/current_wallet_account_network_query.dart';
import '../wallet_account/wallet_account_network_query.dart';
import 'sol_balance_reader.dart';

part 'sol_balance.g.dart';

@Riverpod(retry: noRetry)
Stream<Lamports> solBalance(
  Ref ref,
  WalletAccountNetworkQuery query,
  AccountAddress owner,
) {
  final current = ref
      .watch(currentWalletAccountNetworkQueryProvider)
      .requireValue;
  if (current != query) {
    return const Stream.empty();
  }
  final reader = ref.watch(solBalanceReaderProvider);
  return watchWithRetry(() => reader.watch(owner));
}
