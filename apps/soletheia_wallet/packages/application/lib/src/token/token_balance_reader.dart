import '../account/account_address.dart';
import 'token_balances.dart';

abstract interface class TokenBalanceReader {
  /// Emits the current balances and refreshes them until the listener cancels.
  Stream<TokenBalances> watch(AccountAddress owner);
}
