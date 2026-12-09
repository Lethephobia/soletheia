import 'package:application/network.dart';
import 'package:application/program.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../account/address_watch_batch.dart';
import 'program_idl_reader.dart';

part 'program_idl_watch_batch.g.dart';

@riverpod
AddressWatchBatch<ProgramIdl?> programIdlWatchBatch(
  Ref ref,
  Cluster cluster,
  RpcEndpoint endpoint,
) {
  return AddressWatchBatch(
    ref.watch(programIdlReaderProvider(endpoint)).watchMany,
  );
}
