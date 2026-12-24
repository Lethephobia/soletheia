import 'package:application/application.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import 'wallet_account_repository.dart';

part 'wallet_accounts.g.dart';

@Riverpod(keepAlive: true, retry: noRetry)
Stream<List<WalletAccount>> walletAccounts(Ref ref) {
  final repository = ref.watch(walletAccountRepositoryProvider);
  return watchWithRetry(repository.watchAll);
}
