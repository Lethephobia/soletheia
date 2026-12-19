import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

part 'wallet_database.g.dart';

@DriftDatabase(
  include: {
    'wallet_account/wallet_accounts.drift',
    'network/rpc_endpoints.drift',
    'program/program_idl_search_history.drift',
    'transaction/transfer_destination_history.drift',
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
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(programIdlSearchHistory);
      } else if (from == 2) {
        await transaction(() async {
          await customStatement(
            'ALTER TABLE program_idl_search_history RENAME TO old_idl_history',
          );
          await migrator.createTable(programIdlSearchHistory);
          final rows = await customSelect(
            'SELECT * FROM old_idl_history ORDER BY id',
          ).get();
          for (final row in rows) {
            await recordIdlSearch(
              const Uuid().v4obj().toBytes(),
              row.read<String>('cluster'),
              row.read<Uint8List>('program'),
              row.read<String>('kind'),
              row.read<String>('value'),
            );
          }
          await customStatement('DROP TABLE old_idl_history');
        });
      }
      if (from < 4) {
        await migrator.createTable(transferDestinationHistory);
      }
    },
  );
}
