import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/program.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';
import '../retry/no_retry.dart';
import 'program_idl_watch_batch.dart';

part 'program_idl.g.dart';

// A failed first read on a new network must never reuse the old network's IDL.
@Riverpod(retry: noRetry)
Stream<ProgramIdl?> programIdl(
  Ref ref,
  String programId, {
  required Cluster cluster,
  required RpcEndpoint endpoint,
}) {
  if (ref.watch(currentClusterProvider).requireValue != cluster ||
      ref.watch(currentRpcEndpointProvider).requireValue != endpoint) {
    return const Stream.empty();
  }
  return ref
      .watch(programIdlWatchBatchProvider)
      .watch(AccountAddress.fromBase58(programId));
}
