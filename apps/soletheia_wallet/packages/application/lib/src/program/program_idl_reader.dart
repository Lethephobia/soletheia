import '../account/account_address.dart';
import 'program_idl.dart';

abstract interface class ProgramIdlReader {
  /// Emits null when none of the supported sources publishes a readable IDL.
  Stream<ProgramIdl?> watch(AccountAddress program);

  Stream<Map<AccountAddress, ProgramIdl?>> watchMany(
    Set<AccountAddress> programs,
  );
}
