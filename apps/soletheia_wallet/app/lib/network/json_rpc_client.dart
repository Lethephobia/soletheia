import 'package:http/http.dart' as http;
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../json.dart';
import 'current_rpc_endpoint.dart';

part 'json_rpc_client.g.dart';

@riverpod
JsonRpcClient jsonRpcClient(Ref ref) {
  final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
  final client = http.Client();
  ref.onDispose(client.close);
  return JsonRpcClient(
    endpoint.value,
    deserializer: ref.watch(jsonDeserializerProvider),
    client: client,
  );
}
