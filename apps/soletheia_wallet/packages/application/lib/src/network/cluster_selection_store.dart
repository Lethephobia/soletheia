import 'cluster.dart';

abstract interface class ClusterSelectionStore {
  Future<Cluster?> read();
  Future<void> write(Cluster cluster);
}
