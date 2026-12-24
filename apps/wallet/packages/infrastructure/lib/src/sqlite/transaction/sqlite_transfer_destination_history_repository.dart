import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/transaction.dart';
import 'package:uuid/uuid.dart';

import '../wallet_database.dart';

class SqliteTransferDestinationHistoryRepository
    implements TransferDestinationHistoryRepository {
  const SqliteTransferDestinationHistoryRepository(this._database);

  static const _maxEntries = 5;

  final WalletDatabase _database;

  @override
  Stream<List<AccountAddress>> watchRecent(
    Cluster cluster, {
    required AccountAddress source,
  }) async* {
    try {
      final query = _database.recentTransferDestinations(
        cluster.name,
        source.bytes,
      );
      yield* query.map((row) => AccountAddress(row.destination)).watch();
    } on Exception catch (error) {
      throw TransferDestinationHistoryReadFailed(error);
    }
  }

  @override
  Future<void> record(
    Cluster cluster, {
    required AccountAddress source,
    required AccountAddress destination,
  }) async {
    if (source == destination) return;
    try {
      await _database.transaction(() async {
        await _database.recordTransferDestination(
          const Uuid().v4obj().toBytes(),
          cluster.name,
          source.bytes,
          destination.bytes,
        );
        await _database.pruneTransferDestinations(
          cluster.name,
          source.bytes,
          _maxEntries,
        );
      });
    } on Exception catch (error) {
      throw TransferDestinationHistoryRecordFailed(error);
    }
  }

  @override
  Future<void> remove(
    Cluster cluster, {
    required AccountAddress source,
    required AccountAddress destination,
  }) async {
    try {
      await _database.removeTransferDestination(
        cluster.name,
        source.bytes,
        destination.bytes,
      );
    } on Exception catch (error) {
      throw TransferDestinationHistoryRemoveFailed(error);
    }
  }
}
