import 'dart:async';

import 'package:application/network.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soletheia/network.dart';
import 'package:soletheia/view/cluster_switch/cluster_switch_view_model.dart';

import '../../support/test_cluster_selection_store.dart';
import '../../support/wallet_account_test_container.dart';

class _DelayedStore extends TestClusterSelectionStore {
  final gate = Completer<void>();
  int writes = 0;

  @override
  Future<void> write(Cluster cluster) async {
    writes++;
    await gate.future;
    await super.write(cluster);
  }
}

void main() {
  test('keeps the draft local and applies it only once while saving', () async {
    final store = _DelayedStore();
    final container = await walletAccountTestContainer(clusterStore: store);
    final result = container.listen(clusterSwitchViewModelProvider, (_, _) {});
    await container.read(currentClusterProvider.future);
    await container.read(rpcEndpointsProvider.future);
    final model = container.read(clusterSwitchViewModelProvider.notifier);
    model.select(Cluster.devnet);
    expect(result.read().selected, Cluster.devnet);
    expect(store.cluster, isNull);

    final first = model.apply();
    expect(result.read().isSaving, isTrue);
    model.select(Cluster.testnet);
    expect(await model.apply(), isFalse);
    expect(result.read().selected, Cluster.devnet);

    store.gate.complete();
    expect(await first, isTrue);
    expect(store.writes, 1);
    expect(store.cluster, Cluster.devnet);
    expect(result.read().canApply, isFalse);
  });
}
