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

class _UnavailableStore extends TestClusterSelectionStore {
  int attempts = 0;

  @override
  Future<Cluster?> read() async {
    if (++attempts < 3) throw Exception('temporarily unavailable');
    return Cluster.devnet;
  }
}

void main() {
  testWidgets('recovers the selected cluster after two read failures', (
    tester,
  ) async {
    final store = _UnavailableStore();
    final container = await walletAccountTestContainer(clusterStore: store);
    final result = container.listen(clusterSwitchViewModelProvider, (_, _) {});
    await tester.pump();
    expect(store.attempts, 1);
    expect(result.read().canApply, isFalse);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    expect(store.attempts, 2);
    await tester.pump(const Duration(milliseconds: 1999));
    expect(store.attempts, 2);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pump();
    expect(store.attempts, 3);
    expect(result.read().selected, Cluster.devnet);
  });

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
