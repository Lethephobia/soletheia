import 'package:application/network.dart';

class TestClusterSelectionStore implements ClusterSelectionStore {
  Cluster? cluster;

  @override
  Future<Cluster?> read() async => cluster;

  @override
  Future<void> write(Cluster cluster) async {
    this.cluster = cluster;
  }
}
