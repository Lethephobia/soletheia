import 'package:application/network.dart';
import 'package:http/http.dart' as http;
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'json_rpc_client.g.dart';

@riverpod
JsonRpcClient jsonRpcClient(Ref ref, RpcEndpoint endpoint) {
  final client = http.Client();
  ref.onDispose(client.close);
  return JsonRpcClient(endpoint.value, client: client);
}
