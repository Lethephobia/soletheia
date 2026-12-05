import 'package:application/program.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../token/no_retry.dart';
import 'program_security_txt_reader.dart';

part 'program_security_txt.g.dart';

@Riverpod(retry: noRetry)
Future<ProgramSecurityTxt?> programSecurityTxt(
  Ref ref,
  DeployedProgramAccount program,
) {
  return ref.watch(programSecurityTxtReaderProvider).read(program);
}
