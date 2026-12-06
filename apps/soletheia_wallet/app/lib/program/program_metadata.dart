import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/current_rpc_endpoint.dart';
import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import 'program_metadata_reader.dart';

part 'program_metadata.g.dart';

@Riverpod(retry: noRetry)
Stream<ProgramMetadata?> programMetadata(Ref ref, String programId) {
  final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
  final reader = ref.watch(programMetadataReaderProvider(endpoint));
  final address = AccountAddress.fromBase58(programId);
  return watchWithRetry(() => reader.watchMany({address}))
      .map((records) => records[address]);
}
