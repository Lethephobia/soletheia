import 'package:application/program.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../account/address_watch_batch.dart';
import '../network.dart';
import 'program_idl_reader.dart';

part 'program_idl_watch_batch.g.dart';

@riverpod
AddressWatchBatch<ProgramIdl?> programIdlWatchBatch(Ref ref) {
  ref.watch(currentClusterProvider).requireValue;
  ref.watch(currentRpcEndpointProvider).requireValue;
  return AddressWatchBatch(
    ref.watch(programIdlReaderProvider).watchMany,
  );
}
