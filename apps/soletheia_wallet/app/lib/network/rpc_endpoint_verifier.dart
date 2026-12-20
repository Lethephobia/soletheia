import 'package:application/network.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../json.dart';

part 'rpc_endpoint_verifier.g.dart';

@riverpod
RpcEndpointVerifier rpcEndpointVerifier(Ref ref) {
  return JsonRpcEndpointVerifier(
    deserializer: ref.watch(jsonDeserializerProvider),
  );
}
