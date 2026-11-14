import 'package:infrastructure/sqlite.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'wallet_database.g.dart';

@Riverpod(keepAlive: true)
WalletDatabase walletDatabase(Ref ref) {
  final database = WalletDatabase();
  ref.onDispose(database.close);
  return database;
}
