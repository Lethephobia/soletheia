import 'package:application/application.dart';
import 'package:infrastructure/sqlite.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../sqlite/wallet_database.dart';

part 'wallet_account_repository.g.dart';

@Riverpod(keepAlive: true)
WalletAccountRepository walletAccountRepository(Ref ref) {
  return SqliteWalletAccountRepository(ref.watch(walletDatabaseProvider));
}
