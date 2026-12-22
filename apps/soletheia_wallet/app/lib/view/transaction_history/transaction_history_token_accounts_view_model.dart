import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../retry/no_retry.dart';
import '../../retry/watch_with_retry.dart';
import '../../token/token_account_reader.dart';
import '../../wallet_account.dart';

part 'transaction_history_token_accounts_view_model.g.dart';

@Riverpod(retry: noRetry)
Stream<List<TokenAccount>> transactionHistoryTokenAccountsViewModel(Ref ref) {
  final query = ref
      .watch(currentWalletAccountNetworkQueryProvider)
      .requireValue;
  if (query == null) return const Stream.empty();
  final reader = ref.watch(tokenAccountReaderProvider);
  return watchWithRetry(() => reader.watchByOwner(query.address));
}
