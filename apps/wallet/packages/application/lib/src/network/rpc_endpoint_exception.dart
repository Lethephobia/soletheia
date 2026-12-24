sealed class RpcEndpointException implements Exception {
  const RpcEndpointException();
}

final class RpcClusterMismatch extends RpcEndpointException {
  const RpcClusterMismatch();
}

final class RpcVerificationFailed extends RpcEndpointException {
  const RpcVerificationFailed();
}

final class InvalidRpcEndpoint extends RpcEndpointException {
  const InvalidRpcEndpoint();
}
