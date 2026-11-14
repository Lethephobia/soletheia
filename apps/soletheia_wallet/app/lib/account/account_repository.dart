import 'package:application/application.dart';
import 'package:infrastructure/sqlite.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../sqlite/wallet_database.dart';

part 'account_repository.g.dart';

@Riverpod(keepAlive: true)
AccountRepository accountRepository(Ref ref) {
  return SqliteAccountRepository(ref.watch(walletDatabaseProvider));
}
