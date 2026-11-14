import 'cluster.dart';

abstract interface class NetworkRepository {
  Stream<Map<Cluster, Uri>> watchEndpoints();
  Future<void> saveEndpoint(Cluster cluster, Uri endpoint);
}
