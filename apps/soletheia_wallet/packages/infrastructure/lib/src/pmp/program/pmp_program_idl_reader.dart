import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:http/http.dart' as http;

import '../../json_rpc/json_rpc_client.dart';
import '../../json_rpc/json_rpc_web_socket_client.dart';
import 'pmp_program_idl_reader_config.dart';
import 'pmp_program_idl_watch.dart';

class PmpProgramIdlReader implements ProgramIdlReader {
  const PmpProgramIdlReader({
    required this.metadataAddressDeriver,
    required this.client,
    required this.webSocketClient,
    required this.httpClient,
    this.config = const PmpProgramIdlReaderConfig(),
  });

  final MetadataAddressDeriver metadataAddressDeriver;
  final JsonRpcClient client;
  final JsonRpcWebSocketClient webSocketClient;
  final http.Client httpClient;
  final PmpProgramIdlReaderConfig config;

  @override
  Stream<ProgramIdl?> watch(AccountAddress program) {
    return watchMany({program}).map((records) => records[program]);
  }

  @override
  Stream<Map<AccountAddress, ProgramIdl?>> watchMany(
    Set<AccountAddress> programs,
  ) {
    if (programs.isEmpty) return Stream.value(const {});
    return PmpProgramIdlWatch(
      metadataAddressDeriver,
      client,
      webSocketClient,
      httpClient,
      config,
      Set.unmodifiable(programs),
    ).stream;
  }
}
