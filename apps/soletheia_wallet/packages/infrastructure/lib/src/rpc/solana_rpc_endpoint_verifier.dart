import 'dart:async';
import 'dart:convert';

import 'package:application/network.dart';
import 'package:http/http.dart' as http;

class SolanaRpcEndpointVerifier implements RpcEndpointVerifier {
  const SolanaRpcEndpointVerifier();

  static const _timeout = Duration(seconds: 10);

  @override
  Future<void> verify(Cluster cluster, Uri endpoint) async {
    final client = http.Client();
    try {
      final response = await client
          .post(
            endpoint,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'jsonrpc': '2.0',
              'id': 1,
              'method': 'getGenesisHash',
            }),
          )
          .timeout(_timeout);
      if (response.statusCode != 200) throw const RpcVerificationFailed();
      if (jsonDecode(response.body) case {
        'jsonrpc': '2.0',
        'id': 1,
        'result': final String hash,
      }) {
        if (hash != cluster.genesisHash) throw const RpcClusterMismatch();
      } else {
        throw const RpcVerificationFailed();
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
