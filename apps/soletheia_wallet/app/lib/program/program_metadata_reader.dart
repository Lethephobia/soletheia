import 'package:application/network.dart';
import 'package:application/program.dart';
import 'package:http/http.dart' as http;
import 'package:infrastructure/pmp.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';

part 'program_metadata_reader.g.dart';

@riverpod
ProgramMetadataReader programMetadataReader(Ref ref, RpcEndpoint endpoint) {
  final client = http.Client();
  ref.onDispose(client.close);
  return PmpProgramMetadataReader(
    client: ref.watch(jsonRpcClientProvider(endpoint)),
    webSocketClient: ref.watch(jsonRpcWebSocketClientProvider(endpoint)),
    httpClient: client,
  );
}
