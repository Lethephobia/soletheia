import 'package:application/token.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import '../wallet_account.dart';
import 'token_account_reader.dart';

part 'owned_token_accounts_view_model.g.dart';

@Riverpod(retry: noRetry)
Stream<List<TokenAccount>> ownedTokenAccountsViewModel(Ref ref) {
  final query = ref
      .watch(currentWalletAccountNetworkQueryProvider)
      .requireValue;
  if (query == null) return const Stream.empty();
  final reader = ref.watch(tokenAccountReaderProvider);
  return watchWithRetry(() => reader.watchByOwner(query.address));
}
