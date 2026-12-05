import 'package:application/program.dart';
import 'package:infrastructure/json_rpc.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network.dart';

part 'program_security_txt_reader.g.dart';

@Riverpod(keepAlive: true)
ProgramSecurityTxtReader programSecurityTxtReader(Ref ref) {
  final endpoint = ref.watch(currentRpcEndpointProvider).requireValue;
  return JsonRpcProgramSecurityTxtReader(
    ref.watch(jsonRpcClientProvider(endpoint)),
  );
}
