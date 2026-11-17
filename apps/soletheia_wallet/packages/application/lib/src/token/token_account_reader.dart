import '../account/account_address.dart';
import 'token_account.dart';

abstract interface class TokenAccountReader {
  /// Watches the owner’s token accounts, including zero balances.
  Stream<List<TokenAccount>> watchByOwner(AccountAddress owner);
}
