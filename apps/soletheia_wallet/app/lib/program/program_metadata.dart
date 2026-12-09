import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import 'program_metadata_watch_batch.dart';

part 'program_metadata.g.dart';

@Riverpod(retry: noRetry)
Stream<ProgramMetadata?> programMetadata(Ref ref, String programId) {
  return ref
      .watch(programMetadataWatchBatchProvider)
      .watch(AccountAddress.fromBase58(programId));
}
