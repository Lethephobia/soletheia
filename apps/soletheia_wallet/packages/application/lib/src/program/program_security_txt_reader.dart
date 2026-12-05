import 'program_account.dart';
import 'program_security_txt.dart';

abstract interface class ProgramSecurityTxtReader {
  Future<ProgramSecurityTxt?> read(DeployedProgramAccount program);
}
