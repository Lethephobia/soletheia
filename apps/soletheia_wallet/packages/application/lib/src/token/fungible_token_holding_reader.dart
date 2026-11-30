import '../account/account_address.dart';
import 'fungible_token_holding.dart';

abstract interface class FungibleTokenHoldingReader {
  /// Includes zero-balance token accounts and omits recognized NFT mints.
  Stream<List<FungibleTokenHolding>> watchByOwner(AccountAddress owner);
}
