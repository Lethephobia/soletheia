import '../account/account_address.dart';
import 'program_account.dart';

abstract interface class ProgramAccountReader {
  /// Emits null when the account does not exist on this cluster.
  Stream<ProgramAccount?> watchByAddress(AccountAddress address);
}
