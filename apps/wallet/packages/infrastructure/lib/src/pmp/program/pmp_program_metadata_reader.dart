import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:http/http.dart' as http;

import '../../json_rpc/json_rpc_client.dart';
import '../../json_rpc/json_rpc_web_socket_client.dart';
import 'pmp_program_metadata_reader_config.dart';
import 'pmp_program_metadata_watch.dart';

class PmpProgramMetadataReader implements ProgramMetadataReader {
  const PmpProgramMetadataReader({
    required this.metadataAddressDeriver,
    required this.client,
    required this.webSocketClient,
    required this.httpClient,
    this.config = const PmpProgramMetadataReaderConfig(),
  });

  final MetadataAddressDeriver metadataAddressDeriver;
  final JsonRpcClient client;
  final JsonRpcWebSocketClient webSocketClient;
  final http.Client httpClient;
  final PmpProgramMetadataReaderConfig config;

  @override
  Stream<Map<AccountAddress, ProgramMetadata>> watchMany(
    Set<AccountAddress> programs,
  ) {
    if (programs.isEmpty) return Stream.value(const {});
    return PmpProgramMetadataWatch(
      metadataAddressDeriver,
      client,
      webSocketClient,
      httpClient,
      config,
      Set.unmodifiable(programs),
    ).stream;
  }
}
