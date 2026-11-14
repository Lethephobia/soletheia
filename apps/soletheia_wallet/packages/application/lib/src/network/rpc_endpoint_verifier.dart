import 'cluster.dart';

abstract interface class RpcEndpointVerifier {
  Future<void> verify(Cluster cluster, Uri endpoint);
}
