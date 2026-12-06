import 'package:application/account.dart';
import 'package:application/network.dart';
import 'package:application/program.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../retry/no_retry.dart';
import '../retry/watch_with_retry.dart';
import 'program_idl_reader.dart';

part 'program_idl.g.dart';

// A failed first read on a new network must never reuse the old network's IDL.
@Riverpod(retry: noRetry)
Stream<ProgramIdl?> programIdl(
  Ref ref,
  String programId, {
  required Cluster cluster,
  required RpcEndpoint endpoint,
}) {
  final reader = ref.watch(programIdlReaderProvider(endpoint));
  final address = AccountAddress.fromBase58(programId);
  return watchWithRetry(() => reader.watch(address));
}
