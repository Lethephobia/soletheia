import 'package:application/network.dart';

import '../wallet_database.dart' as db;

class SqliteNetworkRepository implements NetworkRepository {
  const SqliteNetworkRepository(this._database);

  final db.WalletDatabase _database;

  @override
  Stream<Map<Cluster, RpcEndpoint>> watchEndpoints() {
    return _database.select(_database.rpcEndpoints).watch().map((rows) {
      return {
        for (final cluster in Cluster.values) cluster: cluster.defaultEndpoint,
        for (final row in rows)
          Cluster.values.byName(row.cluster): RpcEndpoint(
            Uri.parse(row.endpoint),
          ),
      };
    });
  }

  @override
  Future<void> saveEndpoint(Cluster cluster, RpcEndpoint endpoint) async {
    await _database
        .into(_database.rpcEndpoints)
        .insertOnConflictUpdate(
          db.RpcEndpoint(
            cluster: cluster.name,
            endpoint: endpoint.value.toString(),
          ),
        );
  }
}
