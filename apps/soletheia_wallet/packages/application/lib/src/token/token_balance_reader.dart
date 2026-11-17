import '../account/account_address.dart';
import 'mint_balance.dart';

abstract interface class TokenBalanceReader {
  /// Emits the current balances and refreshes them until the listener cancels.
  Stream<List<MintBalance>> watch(AccountAddress owner);
}
