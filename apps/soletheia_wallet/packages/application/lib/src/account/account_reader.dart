import 'account.dart';
import 'account_address.dart';

abstract interface class AccountReader {
  /// Emits null when the address has no account on the selected cluster.
  Stream<Account?> watchByAddress(AccountAddress address);
}
