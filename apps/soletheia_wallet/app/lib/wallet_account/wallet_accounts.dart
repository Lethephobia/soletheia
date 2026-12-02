import 'package:application/application.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'wallet_account_repository.dart';

part 'wallet_accounts.g.dart';

@Riverpod(keepAlive: true)
Stream<List<WalletAccount>> walletAccounts(Ref ref) {
  return ref.watch(walletAccountRepositoryProvider).watchAll();
}
