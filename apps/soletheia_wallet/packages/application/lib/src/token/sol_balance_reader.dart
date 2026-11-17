import '../account/account_address.dart';
import 'lamports.dart';

abstract interface class SolBalanceReader {
  /// Emits the current balances and refreshes them until the listener cancels.
  Stream<Lamports> watch(AccountAddress owner);
}
