import 'package:application/program.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../account/address_watch_batch.dart';
import '../network/current_cluster.dart';
import '../network/current_rpc_endpoint.dart';
import 'program_metadata_reader.dart';

part 'program_metadata_watch_batch.g.dart';

@riverpod
AddressWatchBatch<ProgramMetadata> programMetadataWatchBatch(Ref ref) {
  ref.watch(currentClusterProvider).requireValue;
  final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
  return AddressWatchBatch(
    ref.watch(programMetadataReaderProvider(endpoint)).watchMany,
  );
}
