import 'cluster.dart';
import 'rpc_endpoint.dart';

abstract interface class RpcEndpointVerifier {
  Future<void> verify(Cluster cluster, RpcEndpoint endpoint);
}
