import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';

part 'wallet_database.g.dart';

@DriftDatabase(
  include: {
    'wallet_account/wallet_accounts.drift',
    'network/rpc_endpoints.drift',
  },
)
class WalletDatabase extends _$WalletDatabase {
  WalletDatabase({Directory? directory})
    : super(
        LazyDatabase(() async {
          final root = directory ?? await getApplicationSupportDirectory();
          return NativeDatabase.createInBackground(
            File.fromUri(root.uri.resolve('soletheia.sqlite')),
          );
        }),
      );

  @override
  int get schemaVersion => 1;
}
