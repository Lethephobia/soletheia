import 'dart:io';

import 'package:application/network.dart';
import 'package:infrastructure/sqlite.dart';
import 'package:test/test.dart';

void main() {
  test('restores independent endpoint overrides', () async {
    final directory = await Directory.systemTemp.createTemp('network-settings');
    addTearDown(() => directory.delete(recursive: true));
    final database = WalletDatabase(directory: directory);
    final repository = SqliteNetworkRepository(database);
    final endpoint = RpcEndpoint(Uri.https('rpc.example', '/mainnet'));
    try {
      await repository.saveEndpoint(Cluster.mainnet, endpoint);
    } finally {
      await database.close();
    }

    final reopened = WalletDatabase(directory: directory);
    addTearDown(reopened.close);
    final settings = SqliteNetworkRepository(reopened);
    expect(await settings.watchEndpoints().first, {
      Cluster.mainnet: endpoint,
      Cluster.devnet: Cluster.devnet.defaultEndpoint,
      Cluster.testnet: Cluster.testnet.defaultEndpoint,
    });
  });
}
