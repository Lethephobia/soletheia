import '../account/account_address.dart';
import 'token_holding.dart';

abstract interface class TokenHoldingReader {
  Stream<List<TokenHolding>> watchByOwner(AccountAddress owner);
}
