import 'package:application/program.dart';
import 'package:http/http.dart' as http;
import 'package:infrastructure/pmp.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';

part 'program_metadata_reader.g.dart';

@riverpod
ProgramMetadataReader programMetadataReader(Ref ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return PmpProgramMetadataReader(
    client: ref.watch(jsonRpcClientProvider),
    webSocketClient: ref.watch(jsonRpcWebSocketClientProvider),
    httpClient: client,
  );
}
