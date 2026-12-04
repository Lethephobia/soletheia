import 'package:application/network.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../token/no_retry.dart';
import 'cluster_progress_reader.dart';
import 'current_cluster.dart';
import 'current_rpc_endpoint.dart';

part 'cluster_progress.g.dart';

@Riverpod(retry: noRetry)
Stream<ClusterProgress> clusterProgress(Ref ref) {
  // Two clusters can be configured with the same endpoint.
  ref.watch(currentClusterProvider).requireValue;
  final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
  return ref.watch(clusterProgressReaderProvider(endpoint)).watch();
}
