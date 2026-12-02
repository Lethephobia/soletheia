import 'package:application/account.dart';
import 'package:application/program.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/current_rpc_endpoint.dart';
import '../token/no_retry.dart';
import 'program_account_reader.dart';

part 'program_account.g.dart';

@Riverpod(retry: noRetry)
Stream<ProgramAccount?> programAccount(Ref ref, String programId) {
  final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
  final reader = ref.watch(programAccountReaderProvider(endpoint));
  return reader.watchByAddress(AccountAddress.fromBase58(programId));
}
