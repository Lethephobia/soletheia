import 'package:application/json.dart';
import 'package:application/network.dart';
import 'package:http/http.dart' as http;

import '../json_rpc_client.dart';
import 'get_genesis_hash.dart';

class JsonRpcEndpointVerifier implements RpcEndpointVerifier {
  const JsonRpcEndpointVerifier({required this.deserializer});

  final JsonDeserializer deserializer;

  @override
  Future<void> verify(Cluster cluster, RpcEndpoint endpoint) async {
    final client = http.Client();
    try {
      final rpc = JsonRpcClient(
        endpoint.value,
        client: client,
        deserializer: deserializer,
      );
      final response = await rpc.call(const GetGenesisHash());
      if (response.result != cluster.genesisHash) {
        throw const RpcClusterMismatch();
      }
    } on RpcEndpointException {
      rethrow;
    } on Exception {
      throw const RpcVerificationFailed();
    } finally {
      client.close();
    }
  }
}
