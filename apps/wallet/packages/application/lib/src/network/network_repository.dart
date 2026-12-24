import 'cluster.dart';
import 'rpc_endpoint.dart';

abstract interface class NetworkRepository {
  Stream<Map<Cluster, RpcEndpoint>> watchEndpoints();
  Future<void> saveEndpoint(Cluster cluster, RpcEndpoint endpoint);
}
