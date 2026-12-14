import 'package:application/program.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/current_rpc_endpoint.dart';
import '../retry/retry_read.dart';
import 'program_security_txt_reader.dart';

part 'program_security_txt.g.dart';

@Riverpod(retry: retryRead)
Future<ProgramSecurityTxt?> programSecurityTxt(
  Ref ref,
  DeployedProgramAccount program,
) {
  ref.watch(currentRpcEndpointProvider).requireValue;
  return ref.watch(programSecurityTxtReaderProvider).read(program);
}
