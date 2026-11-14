import 'package:application/network.dart';

import '../wallet_database.dart';

class SqliteNetworkRepository implements NetworkRepository {
  const SqliteNetworkRepository(this._database);

  final WalletDatabase _database;

  @override
  Stream<Map<Cluster, Uri>> watchEndpoints() {
    return _database.select(_database.rpcEndpoints).watch().map((rows) {
      return {
        for (final cluster in Cluster.values) cluster: cluster.defaultEndpoint,
        for (final row in rows)
          Cluster.values.byName(row.cluster): Uri.parse(row.endpoint),
      };
    });
  }

  @override
  Future<void> saveEndpoint(Cluster cluster, Uri endpoint) async {
    await _database
        .into(_database.rpcEndpoints)
        .insertOnConflictUpdate(
          RpcEndpoint(cluster: cluster.name, endpoint: endpoint.toString()),
        );
  }
}
