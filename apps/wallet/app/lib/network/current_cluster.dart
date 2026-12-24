import 'package:application/network.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/retry_read.dart';
import 'cluster_selection_store.dart';

part 'current_cluster.g.dart';

@Riverpod(keepAlive: true, retry: retryRead)
class CurrentCluster extends _$CurrentCluster {
  @override
  Future<Cluster> build() async {
    return await ref.watch(clusterSelectionStoreProvider).read() ??
        Cluster.mainnet;
  }

  Future<void> select(Cluster cluster) async {
    await future;
    await ref.read(clusterSelectionStoreProvider).write(cluster);
    state = AsyncData(cluster);
  }
}
