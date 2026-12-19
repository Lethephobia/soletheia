import 'package:application/transaction.dart';
import 'package:infrastructure/sqlite.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../sqlite.dart';

part 'transfer_destination_history_repository.g.dart';

@riverpod
TransferDestinationHistoryRepository transferDestinationHistoryRepository(
  Ref ref,
) {
  return SqliteTransferDestinationHistoryRepository(
    ref.watch(walletDatabaseProvider),
  );
}
